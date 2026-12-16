<div align="center">

# `~/.dotfiles`

[![macOS and Linux](./assets/platform-badge.svg)](#support)
[![Zsh](./assets/shell-badge.svg)](https://www.zsh.org/)
[![Neovim](./assets/editor-badge.svg)](https://neovim.io/)
[![Stow](./assets/stow-badge.svg)](https://www.gnu.org/software/stow/)

<img src="./assets/terminal-preview.jpg" alt="Ghostty terminal running fastfetch" width="100%">

</div>

## Features

> **Lean, extensible, portable, and feature-rich.**
>
> Keep the core experience of the terminal with improvements around the edge. No needing to rewrite muscle memory or learn new keymaps.

| Feature | Description |
| --- | --- |
| Theme | Github Dark Default. This config is optimised heavily for this theme. |
| Terminal | Ghostty. Any modern terminal should work. |
| Editor | Both a custom neovim distribution ([found here](./.config/nvim/)) and a vim config - because most the time vim is all you need. |
| Multiplexer | A minimal tmux setup. |
| CLI&nbsp;Tooling | Modern cli tooling without going overboard. |

## Quick Start

> [!IMPORTANT]
> This is a personal setup. If for you stumble across this and wish to use it please read the bootstrap script and fork the repo. If you wish to not use brew use the `--skip-brew` flag. You can find the package manifest in [`Brewfile`](./Brewfile)

> [!NOTE]
> On macOS, sign in to the App Store before running the bootstrap. The Brewfile installs App Store apps with `mas`, and those installs fail without a signed-in account.

### SSH

```bash
git clone git@github.com:sirbastio/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./scripts/bootstrap.sh --yes # accept the bootstrap confirmation
```

<details>
<summary><strong>HTTPS instead?</strong></summary>

```bash
git clone https://github.com/sirbastio/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./scripts/bootstrap.sh --yes
```

</details>

### Bootstrap Script


```text
start bootstrap
      │
      ├── report the host from `uname`
      ├── create XDG directories
      ├── run the official Homebrew installer
      ├── install everything in the Brewfile
      ├── select Xcode and accept its license, if it's installed (macOS)
      ├── install Zinit
      ├── install Node.js LTS with fnm, plus global npm packages
      ├── create ~/.ssh and other state folders, then link configs with GNU Stow
      ├── install TPM and configured tmux plugins
      ├── point Hammerspoon at ~/.config/hammerspoon (macOS)
      ├── restore AltTab settings (macOS)
      ├── build the bat theme cache (used by bat and delta)
      └── create Atuin's log directory and check the login shell
```

| Flag | Effect |
| --- | --- |
| `--yes` | Accept the bootstrap confirmation; Homebrew may still prompt |
| `--skip-brew` | Skip Homebrew installation and `brew bundle` |
| `--skip-zinit` | Skip the Zinit plugin manager |
| `--skip-node` | Skip installing Node.js LTS and global npm packages |
| `--skip-tpm` | Skip Tmux Plugin Manager and tmux plugins |
| `--skip-stow` | Skip linking dotfiles into `$HOME` |
| `--help` | Show all available options |

Atuin is configured in [`.config/atuin/config.toml`](./.config/atuin/config.toml) so Ctrl-R
searches all history, Up Arrow searches history from the current git repo, and failed
commands are not saved.

## Repository Map

```text
.
├── .config/    # application and tool configurations
├── scripts/
├── .zshenv     # shared Zsh environment and XDG paths
└── Brewfile    # Homebrew package manifest
```

## Support

The bootstrap does not detect Linux distributions or any  system package manager. It requires Bash and `curl`, then delegates host detection and prerequisite checks to the [official Homebrew installer](https://docs.brew.sh/Installation).

If Homebrew cannot install, read its error, install the reported system prerequisites manually, and rerun the bootstrap. Once Homebrew is available, Zsh and the rest of the user-facing toolchain are installed through the Brewfile.

### WSL2

Ubuntu on WSL2 works with the same bootstrap. A few things live on the Windows side:

- Clone into the Linux filesystem (`~/.dotfiles`), not under `/mnt/c`. Stow symlinks and git are slow or unreliable there.
- Install Homebrew's prerequisites first: `sudo apt install build-essential procps curl file git`.
- Use Windows Terminal. Install JetBrainsMono Nerd Font on Windows and select it in the Ubuntu profile; the Brewfile cask only installs it inside Linux, where Windows Terminal can't see it.
- Windows Terminal pastes on `Ctrl+V`, so Vim never receives it; use `Ctrl+Q` for visual-block mode instead.
- For the clipboard, install `win32yank.exe` on Windows (e.g. `scoop install win32yank`) for Neovim; tmux-yank uses `clip.exe`. Don't install `wl-clipboard`, as Neovim prefers it over win32yank.
- Optionally set `appendWindowsPath = false` under `[interop]` in `/etc/wsl.conf` to keep Windows binaries out of `PATH`, then symlink `win32yank.exe` and `clip.exe` into `~/.local/bin`.
- If Homebrew's Zsh ever breaks, WSL can't start your login shell. Recover with `wsl -e bash` from PowerShell.

### Remote development (SSH)

The same bootstrap sets up a server. Over SSH:

- tmux uses `Ctrl-b` as its prefix and puts the status bar at the bottom, so a remote session nested in a local one stays usable.
- `Ctrl-h/j/k/l` pass through `ssh` panes to the remote Neovim and tmux. Leave an `ssh` pane with the local prefix instead (`Ctrl-a` then an arrow).
- [`.ssh/config`](./.ssh/config) only holds shared settings (a keepalive so idle connections aren't dropped). Put host entries in `~/.ssh/config.d/`, which is never committed.
- Neovim on the server uses OSC 52, an escape code that lets it use your local terminal's clipboard over SSH:
  - `y` copies to your local clipboard in any terminal that supports OSC 52 copying, which is most modern ones.
  - `p` pastes your local clipboard only if the terminal also allows OSC 52 reads. Ghostty does, asking each time unless you set `clipboard-read = allow`, which lets anything running in the terminal read your clipboard.
  - In terminals without OSC 52 reads, such as Windows Terminal, `p` waits up to 10 seconds and pastes nothing outside tmux; inside tmux it falls back to tmux's buffer. Use the terminal's own paste shortcut instead.

## Good to know

- GNU Stow will not overwrite existing unmanaged dotfiles. Move or merge any conflicts before rerunning the bootstrap.
- Zinit downloads the configured Zsh plugins when a new shell starts for the first time.
- TPM installs the plugins declared in `tmux.conf`; inside tmux, use `Ctrl-a I` to install newly added plugins.
- Neovim installs its plugins on first launch.
- The bootstrap does not change your login shell automatically. If needed, it prints the exact `chsh` command for you to review and run.
