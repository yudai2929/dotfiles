package main

import (
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestLinkFilterAcrossReadBoundaries(t *testing.T) {
	const oldURL = "file:///project/main.go"
	const newURL = "rex-codex-nvim://open/rexcl-123/ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	const start = oscLink + "id=source;"
	const tail = "main.go" + oscLink + ";\x1b\\"
	const external = oscLink + ";https://example.org/docs\a"

	for _, terminator := range []string{"\a", "\x1b\\"} {
		in := "\x1b[2J" + start + oldURL + terminator + tail + external
		want := "\x1b[2J" + start + newURL + terminator + tail + external

		for split := 0; split <= len(in); split++ {
			f := linkFilter{rewrite: func(raw string) string {
				if raw == oldURL {
					return newURL
				}
				return raw
			}}
			out := f.push([]byte(in[:split]))
			out = append(out, f.push([]byte(in[split:]))...)
			if string(out) != want || len(f.pending) != 0 {
				t.Fatalf("terminator %q, split %d: got %q; want %q", terminator, split, out, want)
			}
		}
	}
}

func TestReadTicket(t *testing.T) {
	dir, err := os.MkdirTemp("/tmp", "rexcl-")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = os.RemoveAll(dir) })

	const name = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	raw := linkScheme + "://open/" + filepath.Base(dir) + "/" + name
	path := filepath.Join(dir, name)
	want := ticket{
		Block:      "block:12345678-1234-1234-1234-123456789abc",
		CWD:        "/project",
		Path:       "/project/main.go",
		Rex:        "/bin/rex",
		RexServer:  "local",
		Editor:     "/bin/neorex",
		SearchPath: "/bin",
	}
	data, err := json.Marshal(want)
	if err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(path, data, 0600); err != nil {
		t.Fatal(err)
	}

	got, err := readTicket(raw)
	if err != nil || got != want {
		t.Fatalf("readTicket() = (%+v, %v); want %+v", got, err, want)
	}

	for _, invalid := range []struct {
		name string
		link string
	}{
		{"wrong scheme", strings.Replace(raw, linkScheme, "https", 1)},
		{"missing ticket", linkScheme + "://open/" + filepath.Base(dir) + "/ZYXWVUTSRQPONMLKJIHGFEDCBA"},
	} {
		t.Run(invalid.name, func(t *testing.T) {
			if _, err := readTicket(invalid.link); err == nil {
				t.Fatal("readTicket() accepted an invalid link")
			}
		})
	}

	if err := os.WriteFile(path, []byte("not JSON"), 0600); err != nil {
		t.Fatal(err)
	}
	if _, err := readTicket(raw); err == nil {
		t.Fatal("readTicket() accepted an unreadable ticket payload")
	}
}
