package main

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"
)

var blockID = regexp.MustCompile(`^block:[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$`)

const folderBrowser = `lua vim.api.nvim_create_autocmd("VimEnter", {once = true, callback = function() ` +
	`vim.schedule(function() if _G.Snacks and Snacks.picker then Snacks.picker.explorer({cwd = vim.uv.cwd()}) ` +
	`elseif vim.fn.exists(":Explore") == 2 then vim.cmd.Explore() end end) end})`

func main() {
	var err error
	if len(os.Args) == 3 && os.Args[1] == "--open-link" {
		var t ticket
		t, err = readTicket(os.Args[2])
		if err == nil {
			err = openFile(t)
		}
	} else {
		err = runCodex(os.Args[1:])
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, "codex-rex:", err)
		if exit, ok := err.(*exec.ExitError); ok && exit.ExitCode() > 0 {
			os.Exit(exit.ExitCode())
		}
		os.Exit(1)
	}
}

func openFile(t ticket) error {
	if !blockID.MatchString(t.Block) || !filepath.IsAbs(t.Path) || !filepath.IsAbs(t.CWD) ||
		!filepath.IsAbs(t.Rex) || !filepath.IsAbs(t.Editor) {
		return fmt.Errorf("invalid file or pane in Codex link")
	}
	path, err := filepath.EvalSymlinks(t.Path)
	if err != nil {
		return err
	}
	info, err := os.Stat(path)
	if err != nil {
		return err
	}
	cwd := t.CWD
	switch {
	case info.IsDir():
		cwd = path
	case !info.Mode().IsRegular():
		return fmt.Errorf("target is not a regular file or directory")
	}
	args := []string{"--autostart=false", "split", "-s", t.Block, "-b", t.Block, "-c", cwd,
		"--shell=none", "--label", filepath.Base(t.Editor), "--env", "PATH=" + t.SearchPath, "--",
		t.Editor, "--cmd", "set nomodeline noexrc"}
	if info.IsDir() {
		args = append(args, "--cmd", folderBrowser)
	} else {
		args = append(args, "--", path)
	}
	cmd := exec.Command(t.Rex, args...)
	cmd.Env = append(os.Environ(), "REX_SERVER="+t.RexServer)
	if out, err := cmd.CombinedOutput(); err != nil {
		return fmt.Errorf("Rex split: %w: %s", err, strings.TrimSpace(string(out)))
	}
	return nil
}
