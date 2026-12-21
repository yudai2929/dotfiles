package main

import (
	"bytes"
	"regexp"
	"sort"
	"strconv"
	"strings"
	"unicode/utf8"

	"github.com/mattn/go-runewidth"
)

const (
	beginFrame = "\x1b[?2026h"
	endFrame   = "\x1b[?2026l"
	maxFrame   = 1 << 20
)

// Codex uses synchronized redraws. Buffer one complete frame so a PTY read
// can split anywhere without breaking either a heading or a control sequence.
type frameFilter struct {
	pending    []byte
	inFrame    bool
	rewrite    func(string) string
	rewriteDir func(string) string
}

func (f *frameFilter) push(chunk []byte) []byte {
	data := append(f.pending, chunk...)
	f.pending = nil
	var out []byte
	for len(data) > 0 {
		if f.inFrame {
			if i := bytes.Index(data, []byte(endFrame)); i >= 0 {
				if i <= maxFrame {
					out = append(out, linkDisplayedPaths(data[:i], f.rewrite, f.rewriteDir)...)
				} else {
					out = append(out, data[:i]...)
				}
				out = append(out, endFrame...)
				data = data[i+len(endFrame):]
				f.inFrame = false
				continue
			}
			if len(data) <= maxFrame {
				f.pending = append([]byte(nil), data...)
				break
			}
			f.inFrame = false
			return append(out, data...)
		}
		if i := bytes.Index(data, []byte(beginFrame)); i >= 0 {
			i += len(beginFrame)
			out, data = append(out, data[:i]...), data[i:]
			f.inFrame = true
			continue
		}
		for n := min(len(beginFrame)-1, len(data)); n > 0; n-- {
			if bytes.Equal(data[len(data)-n:], []byte(beginFrame[:n])) {
				f.pending = append([]byte(nil), data[len(data)-n:]...)
				return append(out, data[:len(data)-n]...)
			}
		}
		return append(out, data...)
	}
	return out
}

var terminalControl = regexp.MustCompile(`\x1b\[[0-?]*[ -/]*[@-~]|\x1b\][^\x07\x1b]*(?:\x07|\x1b\\)|\x1b[PX^_][^\x1b]*\x1b\\|[\x00-\x1f\x7f]`)
var diffHeading = regexp.MustCompile(`^ *(?:[•▸] +(?:Edited|Added) +|└ +)(.+?) +\(\+[0-9]+ -[0-9]+\)`)
var directoryLabel = regexp.MustCompile(`\(([^()]+/[^()]*)\)`)
var directoryPath = regexp.MustCompile(`(?:^|[[:space:]│|])((?:[[:alnum:]_.+~-]+/)+)(?:$|[[:space:]│|])`)
var relativePath = regexp.MustCompile(`(?:[[:alnum:]_.+-]+/)+[[:alnum:]_.+-]+`)

type cell struct {
	start, end int
	width      int
}

type insertion struct {
	start, end int
	url        string
}

func linkDisplayedPaths(frame []byte, rewrite, rewriteDir func(string) string) []byte {
	rows := map[int]map[int]cell{}
	row, col, pos := 0, 0, 0
	linked := false
	draw := func(end int) {
		for pos < end {
			r, n := utf8.DecodeRune(frame[pos:end])
			width := runewidth.RuneWidth(r)
			if width > 0 && col >= 0 && col < 4096 && row >= 0 && row < 4096 {
				if !linked {
					if rows[row] == nil {
						rows[row] = map[int]cell{}
					}
					rows[row][col] = cell{pos, pos + n, width}
				} else {
					delete(rows[row], col)
				}
			}
			col += width
			pos += n
		}
	}
	for _, loc := range terminalControl.FindAllIndex(frame, -1) {
		a, b := loc[0], loc[1]
		draw(a)
		seq := frame[a:b]
		switch {
		case bytes.HasPrefix(seq, []byte(oscLink)):
			linked = !bytes.HasPrefix(seq, []byte(oscLink+";\x1b\\")) &&
				!bytes.HasPrefix(seq, []byte(oscLink+";\a"))
		case bytes.HasPrefix(seq, []byte("\x1b[")):
			params := strings.Split(string(seq[2:len(seq)-1]), ";")
			count := func(n int) int {
				if n < len(params) {
					if value, err := strconv.Atoi(params[n]); err == nil && value > 0 && value <= 4096 {
						return value
					}
				}
				return 1
			}
			switch seq[len(seq)-1] {
			case 'H', 'f':
				row, col = count(0)-1, count(1)-1
			case 'G':
				col = count(0) - 1
			case 'C':
				col += count(0)
			case 'D':
				col -= count(0)
			case 'A':
				row -= count(0)
			case 'B':
				row += count(0)
			}
		case bytes.Equal(seq, []byte("\r")):
			col = 0
		case bytes.Equal(seq, []byte("\n")):
			row++
		}
		pos = b
	}
	draw(len(frame))

	var inserts []insertion
	for _, cells := range rows {
		last := 0
		for column := range cells {
			last = max(last, column+1)
		}
		var heading []byte
		var offsets []int
		for column := 0; column < last; {
			item, written := cells[column]
			if !written {
				heading, offsets = append(heading, ' '), append(offsets, -1)
				column++
				continue
			}
			for i := item.start; i < item.end; i++ {
				heading, offsets = append(heading, frame[i]), append(offsets, i)
			}
			column += item.width
		}
		linkRange := func(from, to int, link string) {
			if link != "" {
				// Each written run gets the same URL. Gaps occupied by
				// skipped cells stay untouched.
				var start, end int = -1, -1
				for _, offset := range offsets[from:to] {
					if offset != end && start >= 0 {
						inserts = append(inserts, insertion{start, end, link})
						start = -1
					}
					if offset >= 0 {
						if start < 0 {
							start = offset
						}
						end = offset + 1
					}
				}
				if start >= 0 {
					inserts = append(inserts, insertion{start, end, link})
				}
			}
		}
		if match := diffHeading.FindSubmatchIndex(heading); match != nil {
			linkRange(match[2], match[3], rewrite(string(heading[match[2]:match[3]])))
			continue
		}
		// Codex sometimes renders a directory link as a label followed by
		// a path in parentheses. Directory paths in table cells can also
		// appear as bare paths with a trailing slash.
		for _, match := range directoryLabel.FindAllSubmatchIndex(heading, -1) {
			linkRange(match[2], match[3], rewriteDir(string(heading[match[2]:match[3]])))
		}
		for _, match := range directoryPath.FindAllSubmatchIndex(heading, -1) {
			linkRange(match[2], match[3], rewriteDir(string(heading[match[2]:match[3]])))
		}
		for _, match := range relativePath.FindAllIndex(heading, -1) {
			from, to := match[0], match[1]
			// Do not rewrite a suffix of an absolute path, URL, or longer filename.
			if from > 0 && bytes.ContainsRune([]byte("/:%~@\\#"), rune(heading[from-1])) {
				continue
			}
			if to < len(heading) && bytes.ContainsRune([]byte("/_-.+%"), rune(heading[to])) {
				continue
			}
			path := string(heading[from:to])
			if link := rewrite(path); link != "" {
				linkRange(from, to, link)
			} else if trimmed := strings.TrimRight(path, "."); trimmed != path {
				linkRange(from, from+len(trimmed), rewrite(trimmed))
			}
		}
	}
	if len(inserts) == 0 {
		return frame
	}
	sort.Slice(inserts, func(i, j int) bool { return inserts[i].start < inserts[j].start })
	pos = 0
	out := make([]byte, 0, len(frame))
	for _, insert := range inserts {
		if insert.start < pos {
			continue
		}
		out = append(out, frame[pos:insert.start]...)
		out = append(out, oscLink+";"+insert.url+"\x1b\\"...)
		out = append(out, frame[insert.start:insert.end]...)
		out = append(out, oscLink+";\x1b\\"...)
		pos = insert.end
	}
	out = append(out, frame[pos:]...)
	return out
}
