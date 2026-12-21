# Codex CLI links in Rex

On macOS, install from this directory with `sh install.sh` using Go 1.24+
and the Swift command line tools. The dotfiles root also offers
`mise run install:rex-file-handler`. The installer defaults to
`~/.local/bin` and `~/Applications`. Set `BINDIR` or `APPDIR` to override.

Start a new Codex session or resume one from a local Rex pane. The launcher
finds `rex`, `codex`, and `neorex` on that pane's PATH. To use another
Neovim executable, set `REX_CODEX_EDITOR` to its name or absolute path.

```sh
~/.local/bin/codex-rex
~/.local/bin/codex-rex resume
```

Codex 0.179.0 omits terminal links for paths under hidden directories such
as `.config`. To use the official preview with those links in this pane,
without changing the global mise version:

```sh
REX_CODEX_VERSION=0.180.0-alpha.8 ~/.local/bin/codex-rex resume
```

Command-click a file or folder link emitted by Codex or a path in an expanded
diff heading. Rex may ask whether to open it
in **Rex Codex Link**; select **Open**. NeoRex opens beside the originating
Codex pane. When opening a folder, the new pane starts in that folder.
Diff headings are resolved against the directory from which
you started the launcher. The file must exist inside that directory.
Existing directories inside the workspace can also be opened from Codex's
`label (path/to/directory)` display or a bare path ending in `/`.
Bare relative paths such as `tools/codex-rex/main.go` are linked when the
file exists inside the workspace.
Diff counts such as `(+2 -2)` remain plain text.
Start a new launcher after updating.

The Swift receiver registers only `rex-codex-nvim`; there are no document
types in its app bundle. The Go launcher forwards terminal I/O to the stock
Codex CLI, rewrites local file destinations in OSC 8, and recognizes file
paths in Codex's diff headings. Opaque link
IDs look up file and pane details in the launcher's private temporary
directory. It removes those records at exit.

To remove the integration, close the launcher sessions, then move
`~/Applications/Rex Codex Link.app` to the Trash and remove
`~/.local/bin/codex-rex`.
