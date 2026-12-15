# dotprofile

Shell, editor, and coding agent settings.

## Layout

Paths mirror `$HOME`.

| Path | Note |
| --- | --- |
| `.vimrc`, `.vim/` | Vim with vim-plug and coc.nvim |
| `.config/nvim/` | Neovim with LazyVim and CodeDiff (`Space g v`) |
| `.claude/` | Claude Code settings, status line script, agents |
| `.codex/` | Codex personal settings and hooks |
| `.pi/agent/settings.json` | Pi user settings |
| `.agents/AGENTS.md` | Shared agent instructions. Link `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md` to it |

Merge the agent settings into the matching local files to preserve machine-specific settings.
