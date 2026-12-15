# dotprofile

Shell, editor, and coding agent settings.

## Layout

Paths mirror `$HOME`.

| Path | Note |
| --- | --- |
| `.vimrc`, `.vim/` | Vim with vim-plug, coc.nvim, file search, Git diffs, and terminal groups |
| `.config/nvim/` | Neovim with LazyVim and CodeDiff (`Space g v`) |
| `.claude/` | Claude Code settings, status line script, agents |
| `.codex/` | Codex personal settings and hooks |
| `.pi/agent/settings.json` | Pi user settings |
| `.agents/AGENTS.md` | Shared agent instructions. Link `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md` to it |

Merge the agent settings into the matching local files to preserve machine-specific settings.

## Neovim

LazyVim uses Catppuccin Mocha with a black editor background and dark gray panels.
Press `Space u C` to preview themes. To change the default, edit `.config/nvim/lua/plugins/colorscheme.lua`.

In Neovim 0.13, save your files and run `:restart` to reload the configuration and restore the window layout.

## Vim

The configuration uses Homebrew's `/opt/homebrew/opt/fzf` path and `rg` for text search.
Run `:PlugInstall` in Vim to install the plugins.

Press `Space` to see the shortcuts. Use `Space e` for the file tree, `Space Space` to find files, and `Space /` to search text.
Use `Space gd` to compare the current file with `HEAD`.

### Vim terminals

Install both `.vimrc` and `.vim/autoload/dotprofile.vim`. Each tab has its own terminal group.
The first terminal opens in a 12-row panel at the bottom of the tab.

| Keys | Action |
| --- | --- |
| `Ctrl+/` | Hide or restore the group in the current tab. The shells keep running. |
| `Space ft` | Open or select a terminal in the Git root. Outside Git, use the working directory. |
| `Space fT` | Open or select a terminal in Vim's working directory. |
| `Space tv` | Start a new shell to the right of the last active terminal. |
| `Space th` | Start a new shell below the last active terminal. |
| `Space tt` | List running terminals across tabs. Use the arrow keys and Enter to select one. |

Use the Space shortcuts in Normal mode. From a shell, press `Ctrl+w k` to return to the editor
or `Ctrl+w N` to enter Terminal-Normal mode. Type `exit` in a shell to close that terminal.
