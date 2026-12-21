package main

import (
	"bytes"
	"crypto/rand"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/url"
	"os"
	"os/exec"
	"os/signal"
	"path/filepath"
	"regexp"
	"strings"
	"syscall"

	"github.com/creack/pty"
	"golang.org/x/term"
)

const linkScheme = "rex-codex-nvim"
const oscLink = "\x1b]8;"
const maxLink = 16 << 10

var sessionName = regexp.MustCompile(`^rexcl-[0-9]+$`)
var ticketName = regexp.MustCompile(`^[A-Z2-7]{26}$`)

type ticket struct {
	Block      string
	CWD        string
	Path       string
	Rex        string
	RexServer  string
	Editor     string
	SearchPath string
}

func runCodex(args []string) error {
	block := os.Getenv("REX_BLOCK")
	if !blockID.MatchString(block) || !strings.EqualFold(os.Getenv("TERM_PROGRAM"), "rex") {
		return errors.New("start codex-rex directly in a local Rex terminal")
	}
	server := os.Getenv("REX_SERVER")
	if server != "" && !strings.HasPrefix(server, "unix://") && !filepath.IsAbs(server) {
		return errors.New("codex-rex requires a local Rex server")
	}
	cwd, err := os.Getwd()
	if err != nil {
		return err
	}
	dir, err := os.MkdirTemp("/tmp", "rexcl-")
	if err != nil {
		return err
	}
	defer os.RemoveAll(dir)

	rex, err := resolveProgram("rex")
	if err != nil {
		return err
	}
	editorName := os.Getenv("REX_CODEX_EDITOR")
	if editorName == "" {
		editorName = "neorex"
	}
	editor, err := resolveProgram(editorName)
	if err != nil {
		return err
	}
	program := "codex"
	if version := os.Getenv("REX_CODEX_VERSION"); version != "" {
		program = "mise"
		args = append([]string{"exec", "codex@" + version, "--", "codex"}, args...)
	}
	program, err = resolveProgram(program)
	if err != nil {
		return err
	}
	cmd := exec.Command(program, args...)
	in := int(os.Stdin.Fd())
	state, err := term.MakeRaw(in)
	if err != nil {
		return err
	}
	defer term.Restore(in, state)
	winSize, err := pty.GetsizeFull(os.Stdin)
	if err != nil {
		return err
	}
	pt, err := pty.StartWithSize(cmd, winSize)
	if err != nil {
		return err
	}
	defer pt.Close()
	resize := make(chan os.Signal, 1)
	defer signal.Stop(resize)
	signal.Notify(resize, syscall.SIGWINCH)
	done := make(chan struct{})
	defer close(done)
	go func() {
		for {
			select {
			case <-resize:
				_ = pty.InheritSize(os.Stdin, pt)
			case <-done:
				return
			}
		}
	}()
	go func() { _, _ = io.Copy(pt, os.Stdin) }()

	minted := make(map[string]string)
	mint := func(path string) string {
		if link, found := minted[path]; found {
			return link
		}
		if len(minted) >= 4096 {
			return ""
		}
		resolved, err := filepath.EvalSymlinks(path)
		if err != nil {
			return ""
		}
		info, err := os.Stat(resolved)
		if err != nil || (!info.Mode().IsRegular() && !info.IsDir()) {
			return ""
		}
		id := rand.Text()
		data, err := json.Marshal(ticket{
			Block: block, CWD: cwd, Path: resolved, Rex: rex, RexServer: server,
			Editor: editor, SearchPath: os.Getenv("PATH"),
		})
		if err != nil || os.WriteFile(filepath.Join(dir, id), data, 0600) != nil {
			return ""
		}
		link := linkScheme + "://open/" + filepath.Base(dir) + "/" + id
		minted[path] = link
		return link
	}
	filter := &linkFilter{rewrite: func(uri string) string {
		target, err := url.Parse(uri)
		if err == nil && target.Scheme == "file" && (target.Host == "" || target.Host == "localhost") &&
			target.User == nil && target.RawQuery == "" && filepath.IsAbs(target.Path) {
			if link := mint(target.Path); link != "" {
				return link
			}
		}
		return uri
	}}
	rewriteWorkspacePath := func(path string, directoryOnly bool) string {
		if filepath.IsAbs(path) {
			return ""
		}
		path, err := filepath.Localize(strings.TrimSuffix(path, "/"))
		if err != nil {
			return ""
		}
		resolved, err := filepath.EvalSymlinks(filepath.Join(cwd, path))
		if err != nil {
			return ""
		}
		root, err := filepath.EvalSymlinks(cwd)
		if err != nil {
			return ""
		}
		rel, err := filepath.Rel(root, resolved)
		if err != nil || !filepath.IsLocal(rel) {
			return ""
		}
		if directoryOnly {
			if info, err := os.Stat(resolved); err != nil || !info.IsDir() {
				return ""
			}
		}
		return mint(resolved)
	}
	frame := &frameFilter{
		rewrite:    func(path string) string { return rewriteWorkspacePath(path, false) },
		rewriteDir: func(path string) string { return rewriteWorkspacePath(path, true) },
	}
	buf := make([]byte, 32<<10)
	for {
		n, readErr := pt.Read(buf)
		if n > 0 {
			if _, err := os.Stdout.Write(frame.push(filter.push(buf[:n]))); err != nil {
				_ = cmd.Process.Kill()
				_ = cmd.Wait()
				return err
			}
		}
		if readErr != nil {
			break
		}
	}
	_, _ = os.Stdout.Write(append(frame.pending, filter.pending...))
	return cmd.Wait()
}

func resolveProgram(name string) (string, error) {
	path, err := exec.LookPath(name)
	if err != nil {
		return "", fmt.Errorf("find executable %q: %w", name, err)
	}
	return filepath.Abs(path)
}

// linkFilter buffers only an incomplete OSC 8 sequence. Every other terminal byte passes through.
type linkFilter struct {
	pending []byte
	rewrite func(string) string
}

func (f *linkFilter) push(chunk []byte) []byte {
	data := append(f.pending, chunk...)
	out := make([]byte, 0, len(data))
	f.pending = nil
	for len(data) > 0 {
		i := bytes.IndexByte(data, 0x1b)
		if i < 0 {
			return append(out, data...)
		}
		out, data = append(out, data[:i]...), data[i:]
		if len(data) < len(oscLink) && bytes.HasPrefix([]byte(oscLink), data) {
			f.pending = append([]byte(nil), data...)
			break
		}
		if !bytes.HasPrefix(data, []byte(oscLink)) {
			out, data = append(out, data[0]), data[1:]
			continue
		}
		end := bytes.IndexAny(data[len(oscLink):], "\a\x1b")
		if end < 0 {
			if len(data) > maxLink {
				return append(out, data...)
			}
			f.pending = append([]byte(nil), data...)
			break
		}
		end += len(oscLink)
		stop := end + 1
		if data[end] == 0x1b {
			if stop == len(data) {
				f.pending = append([]byte(nil), data...)
				break
			}
			if data[stop] != '\\' {
				out, data = append(out, data[:end]...), data[end:]
				continue
			}
			stop++
		}
		sep := bytes.IndexByte(data[len(oscLink):end], ';')
		if sep >= 0 && end <= maxLink {
			start := len(oscLink) + sep + 1
			out = append(out, data[:start]...)
			out = append(out, f.rewrite(string(data[start:end]))...)
			out = append(out, data[end:stop]...)
		} else {
			out = append(out, data[:stop]...)
		}
		data = data[stop:]
	}
	return out
}

func readTicket(raw string) (ticket, error) {
	u, err := url.Parse(raw)
	if err != nil || u.Scheme != linkScheme || u.Host != "open" || u.User != nil ||
		u.RawQuery != "" || u.Fragment != "" {
		return ticket{}, errors.New("invalid Rex Codex link")
	}
	parts := strings.Split(strings.TrimPrefix(u.Path, "/"), "/")
	if len(parts) != 2 || !sessionName.MatchString(parts[0]) || !ticketName.MatchString(parts[1]) {
		return ticket{}, errors.New("invalid Rex Codex link")
	}
	dir := filepath.Join("/tmp", parts[0])
	info, err := os.Lstat(dir)
	if err != nil {
		return ticket{}, errors.New("this Codex session has ended")
	}
	if s, ok := info.Sys().(*syscall.Stat_t); !ok || int(s.Uid) != os.Getuid() || !info.IsDir() || info.Mode().Perm() != 0700 {
		return ticket{}, errors.New("invalid Codex link directory")
	}
	path := filepath.Join(dir, parts[1])
	info, err = os.Lstat(path)
	if err != nil || !info.Mode().IsRegular() || info.Mode().Perm() != 0600 || info.Size() > 32<<10 {
		return ticket{}, errors.New("invalid Codex link ticket")
	}
	data, err := os.ReadFile(path)
	if err != nil {
		return ticket{}, err
	}
	var t ticket
	if err := json.Unmarshal(data, &t); err != nil {
		return ticket{}, fmt.Errorf("invalid ticket: %w", err)
	}
	return t, nil
}
