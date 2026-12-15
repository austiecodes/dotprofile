# dotprofile

Shell, editor, and coding agent settings.

## Layout

Paths mirror `$HOME`.

| Path | Note |
| --- | --- |
| `.vimrc`, `.vim/` | Vim with vim-plug, coc.nvim, file search, Git diffs, and a terminal |
| `.config/nvim/` | Neovim with LazyVim and CodeDiff (`Space g v`) |
| `.claude/` | Claude Code settings, status line script, agents |
| `.codex/` | Codex personal settings and hooks |
| `.pi/agent/settings.json` | Pi user settings |
| `.agents/AGENTS.md` | Shared agent instructions. Link `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md` to it |

Merge the agent settings into the matching local files to preserve machine-specific settings.

## Vim

The configuration uses Homebrew's `/opt/homebrew/opt/fzf` path and `rg` for text search.
Run `:PlugInstall` in Vim to install the plugins.

Press `Space` to see the shortcuts. Use `Space e` for the file tree, `Space Space` to find files, and `Space /` to search text.
Use `Space gd` to compare the current file with `HEAD`. Press `Ctrl+/` to show or hide the terminal.
