package main

import "testing"

func TestFrameFilterAcrossReadBoundaries(t *testing.T) {
	const fileURL = "file:///project/tools/main.go"
	const dirURL = "file:///project/tools"
	wrap := func(label, target string) string {
		return oscLink + ";" + target + "\x1b\\" + label + oscLink + ";\x1b\\"
	}
	file := func(path string) string {
		if path == "tools/main.go" {
			return fileURL
		}
		return ""
	}
	dir := func(path string) string {
		if path == "tools/" {
			return dirURL
		}
		return ""
	}

	// One displayed path spans two runs of bytes because it changes color.
	const outside = "tools/main.go\r\n"
	const heading = "\x1b[1;1H• Edited tools/\x1b[36mmain.go\x1b[0m (+2 -1)"
	const directory = "\x1b[2;1H│ tools/ │"
	const relative = "\x1b[3;1HSee tools/main.go."
	existing := "\x1b[4;1H" + wrap("tools/main.go", "https://example.org")
	in := outside + beginFrame + heading + directory + relative + existing + endFrame + outside
	want := outside + beginFrame +
		"\x1b[1;1H• Edited " + wrap("tools/", fileURL) + "\x1b[36m" + wrap("main.go", fileURL) + "\x1b[0m (+2 -1)" +
		"\x1b[2;1H│ " + wrap("tools/", dirURL) + " │" +
		"\x1b[3;1HSee " + wrap("tools/main.go", fileURL) + "." +
		existing + endFrame + outside

	for split := 0; split <= len(in); split++ {
		f := frameFilter{rewrite: file, rewriteDir: dir}
		out := f.push([]byte(in[:split]))
		out = append(out, f.push([]byte(in[split:]))...)
		if string(out) != want || f.inFrame || len(f.pending) != 0 {
			t.Fatalf("split %d: got %q; want %q", split, out, want)
		}
	}
}
