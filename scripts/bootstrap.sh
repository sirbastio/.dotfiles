#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
BREWFILE="$DOTFILES_DIR/Brewfile"

usage() {
  cat <<'USAGE'
Usage: scripts/bootstrap.sh [options]

Bootstrap this dotfiles repo on a new machine.

Options:
  --skip-brew       Do not install Homebrew or run brew bundle.
  --skip-zinit      Do not install the Zinit plugin manager.
  --skip-node       Do not install a Node.js LTS version with fnm.
  --skip-tpm        Do not install Tmux Plugin Manager or tmux plugins.
  --skip-stow       Do not create symlinks with stow.
  --yes             Answer yes to bootstrap prompts.
  -h, --help        Show this help message.

The official Homebrew installer decides whether the host is supported and
reports any system prerequisites that must be installed manually.
USAGE
}

log() {
  printf '\033[1;34m==>\033[0m %s\n' "$*"
}

warn() {
  printf '\033[1;33mWARN:\033[0m %s\n' "$*" >&2
}

die() {
  printf '\033[1;31mERROR:\033[0m %s\n' "$*" >&2
  exit 1
}

confirm() {
  local prompt="$1"

  if [[ "$ASSUME_YES" == "1" ]]; then
    return 0
  fi

  read -r -p "$prompt [y/N] " reply
  [[ "$reply" =~ ^[Yy]$|^[Yy][Ee][Ss]$ ]]
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

detect_environment() {
  printf '%s (%s)' "$(uname -s)" "$(uname -m)"
}

load_homebrew() {
  local brew_paths=(
    /opt/homebrew/bin/brew
    /usr/local/bin/brew
    /home/linuxbrew/.linuxbrew/bin/brew
  )
  local brew_path

  if command_exists brew; then
    return 0
  fi

  for brew_path in "${brew_paths[@]}"; do
    if [[ -x "$brew_path" ]]; then
      eval "$("$brew_path" shellenv)"
      return 0
    fi
  done
}

install_homebrew() {
  if command_exists brew; then
    return 0
  fi

  command_exists curl || die "curl is required to download Homebrew. Install curl manually, then rerun this bootstrap."

  if ! confirm "Homebrew is not installed. Install it now?"; then
    die "Homebrew is required unless you run with --skip-brew."
  fi

  log "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  if [[ "$(uname -s)" == "Linux" ]]; then
    warn "Review the Homebrew installer output above for required system packages (for example, build-essential or bubblewrap)."
    warn "Install any requested packages with your distribution's package manager before continuing."

    if ! confirm "Have you installed any system packages requested by Homebrew?"; then
      die "Install Homebrew's requested system packages, then rerun the bootstrap."
    fi
  fi

  load_homebrew
  command_exists brew || die "Homebrew installed, but brew is still not on PATH. Restart your shell and rerun this script."
}

ensure_xdg_dirs() {
  log "Creating XDG directories"
  mkdir -p \
    "$HOME/.cache" \
    "$HOME/.cache/zsh" \
    "$HOME/.config" \
    "$HOME/.local/bin" \
    "$HOME/.local/share" \
    "$HOME/.local/state" \
    "$HOME/.local/state/zsh"
}

install_brew_bundle() {
  [[ -f "$BREWFILE" ]] || die "Brewfile not found at $BREWFILE"

  install_homebrew

  # On a rerun, Xcode may already be installed with its license unaccepted,
  # and Homebrew refuses to run until it is.
  configure_xcode

  log "Installing Brewfile dependencies"
  if ! brew bundle --file="$BREWFILE"; then
    # On a first run, mas installs Xcode partway through the bundle.
    warn "brew bundle failed. Setting up Xcode in case it caused this, then retrying once."
    configure_xcode
    brew bundle --file="$BREWFILE"
  fi

  configure_xcode
}

configure_xcode() {
  local xcode_dir="/Applications/Xcode.app/Contents/Developer"
  local needs_select=0
  local needs_first_launch=0

  if [[ "$(uname -s)" != "Darwin" || ! -d "$xcode_dir" ]]; then
    return 0
  fi

  # Xcode from the App Store leaves the Command Line Tools as the active
  # developer directory, so cocoapods, axe and simctl can't find Xcode.
  if [[ "$(xcode-select -p 2>/dev/null)" != "$xcode_dir" ]]; then
    needs_select=1
  fi

  # Until the license is accepted, Homebrew and the Xcode tools refuse to run.
  if ! DEVELOPER_DIR="$xcode_dir" xcodebuild -license check >/dev/null 2>&1 ||
    ! DEVELOPER_DIR="$xcode_dir" xcodebuild -checkFirstLaunchStatus >/dev/null 2>&1; then
    needs_first_launch=1
  fi

  if [[ "$needs_select" == "0" && "$needs_first_launch" == "0" ]]; then
    return 0
  fi

  if ! confirm "Select Xcode, accept its license and install its first-launch components? This needs sudo."; then
    warn "Skipping Xcode setup. To do it later, run:"
    warn "  sudo xcode-select --switch $xcode_dir"
    warn "  sudo xcodebuild -runFirstLaunch"
    return 0
  fi

  if [[ "$needs_select" == "1" ]]; then
    log "Selecting Xcode as the active developer directory"
    sudo xcode-select --switch "$xcode_dir"
  fi

  if [[ "$needs_first_launch" == "1" ]]; then
    # -runFirstLaunch accepts the license and installs Xcode's system packages.
    log "Accepting the Xcode license and installing its first-launch components"
    sudo xcodebuild -runFirstLaunch
  fi
}

install_zinit() {
  local xdg_data_home
  local zinit_home

  command_exists git || die "git is required to install Zinit."

  xdg_data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
  zinit_home="$xdg_data_home/zinit/zinit.git"

  if [[ -d "$zinit_home/.git" ]]; then
    log "Zinit already installed"
    return 0
  fi

  log "Installing Zinit"
  mkdir -p "$(dirname "$zinit_home")"
  git clone https://github.com/zdharma-continuum/zinit.git "$zinit_home"
}

install_node() {
  if ! command_exists fnm; then
    warn "fnm is not installed yet; skipping Node.js installation."
    return 0
  fi

  if grep -q "default" <<<"$(fnm list)"; then
    log "Node.js already installed with fnm"
  else
    # Mason needs npm to install the JS/TS language servers, prettier and cspell.
    log "Installing Node.js LTS with fnm"
    fnm install --lts
    fnm default lts-latest
  fi

  install_npm_globals
}

# Each fnm Node version keeps its own globals, so rerun this after switching
# the default version.
NPM_GLOBALS=(typescript typescript-language-server)

install_npm_globals() {
  local missing=()
  local pkg

  for pkg in "${NPM_GLOBALS[@]}"; do
    if ! fnm exec --using=default npm ls -g --depth=0 "$pkg" >/dev/null 2>&1; then
      missing+=("$pkg")
    fi
  done

  if [[ ${#missing[@]} -eq 0 ]]; then
    log "Global npm packages already installed"
    return 0
  fi

  log "Installing global npm packages: ${missing[*]}"
  fnm exec --using=default npm install -g "${missing[@]}"
}

install_tpm() {
  local tmux_conf
  local tpm_home

  command_exists git || die "git is required to install Tmux Plugin Manager."

  tmux_conf="${XDG_CONFIG_HOME:-$HOME/.config}/tmux/tmux.conf"
  tpm_home="$HOME/.tmux/plugins/tpm"

  if [[ -d "$tpm_home/.git" ]]; then
    log "Tmux Plugin Manager already installed"
  else
    log "Installing Tmux Plugin Manager"
    mkdir -p "$(dirname "$tpm_home")"
    git clone https://github.com/tmux-plugins/tpm.git "$tpm_home"
  fi

  if ! command_exists tmux; then
    warn "tmux is not installed yet; skipping tmux plugin installation."
    return 0
  fi

  if [[ ! -f "$tmux_conf" ]]; then
    warn "tmux config is not linked at $tmux_conf; skipping tmux plugin installation."
    return 0
  fi

  log "Installing tmux plugins"
  "$tpm_home/bin/install_plugins"
}

stow_dotfiles() {
  command_exists stow || die "stow is not installed. Run without --skip-brew first, or install stow manually."

  # Without a real ~/.ssh, stow would link the whole directory into the repo
  # and new keys would be written inside the working tree.
  log "Creating ~/.ssh"
  mkdir -p -m 700 "$HOME/.ssh" "$HOME/.ssh/config.d"

  # Same for ~/.claude: Claude Code keeps sessions and credentials there.
  log "Creating ~/.claude"
  mkdir -p "$HOME/.claude"

  # And for ~/.codex, ~/.agents/skills, ~/.gemini, and ~/.pi: Codex, Gemini/Antigravity,
  # and Pi keep credentials and state there, and other tools install their own skills
  # into ~/.agents/skills next to the ones linked from this repo.
  log "Creating ~/.codex, ~/.agents/skills, ~/.gemini/config, ~/.gemini/antigravity-cli, and ~/.pi/agent"
  mkdir -p "$HOME/.codex/rules" "$HOME/.agents/skills" "$HOME/.gemini/config" "$HOME/.gemini/antigravity-cli" "$HOME/.pi/agent"

  # And for ~/.vim: Vim keeps undo history in ~/.vim/undo.
  log "Creating ~/.vim"
  mkdir -p "$HOME/.vim"

  log "Linking dotfiles with stow"
  # --restow also prunes links to files that have been removed from the repo
  stow --dir="$DOTFILES_DIR" --target="$HOME" --restow .
}

configure_hammerspoon() {
  if [[ "$(uname -s)" != "Darwin" ]]; then
    return 0
  fi

  # Hammerspoon reads ~/.hammerspoon unless told otherwise; this is a macOS
  # preference rather than a file, so stow can't link it.
  log "Pointing Hammerspoon at ~/.config/hammerspoon"
  defaults write org.hammerspoon.Hammerspoon MJConfigFile "~/.config/hammerspoon/init.lua"
}

configure_alt_tab() {
  if [[ "$(uname -s)" != "Darwin" ]]; then
    return 0
  fi

  # AltTab keeps its settings in macOS preferences, so stow can't link them.
  # alt-tab.plist holds only the settings, not AltTab's own ids and window sizes.
  log "Restoring AltTab settings"
  defaults import com.lwouis.alt-tab-macos "$DOTFILES_DIR/scripts/alt-tab.plist"
  if pgrep -x AltTab >/dev/null; then
    warn "AltTab is running. Quit and reopen it to use the restored settings."
  fi
}

build_bat_cache() {
  if ! command_exists bat; then
    warn "bat is not installed yet; skipping the bat theme cache."
    return 0
  fi

  # bat and delta only see the custom themes in ~/.config/bat/themes after this
  log "Building bat theme cache"
  bat cache --build >/dev/null
}

configure_atuin() {
  if ! command_exists atuin; then
    warn "atuin is not installed yet; skipping Atuin configuration."
    return 0
  fi

  # Settings live in .config/atuin/config.toml; this only creates its log directory.
  log "Creating Atuin log directory"
  mkdir -p "$HOME/.local/share/atuin/logs"

  if [[ -d "$HOME/.atuin" ]]; then
    warn "Leaving existing ~/.atuin in place. Remove it after confirming your Atuin data is migrated."
  fi
}

check_zsh_shell() {
  local brew_path
  local brew_prefix
  local zsh_path
  local current_shell

  if ! command_exists zsh; then
    warn "zsh is not installed, not executable, or not on PATH. The dotfiles were linked, but zsh config will not be used yet."

    if command_exists brew; then
      brew_path="$(command -v brew)"
      brew_prefix="$(brew --prefix 2>/dev/null || true)"

      warn "For a missing or broken Homebrew zsh installation, try:"
      warn "  eval \"\$($brew_path shellenv)\""
      warn "  brew install zsh"
      warn "  brew link --overwrite zsh"

      if [[ -n "$brew_prefix" ]]; then
        warn "  $brew_prefix/bin/zsh --version"
      else
        warn "  zsh --version"
      fi

      warn "If Homebrew says zsh is already installed but verification still fails, try:"
      warn "  brew reinstall zsh"
      warn "  brew link --overwrite zsh"
      warn "Do not add zsh to /etc/shells until the version command succeeds."
    fi

    return 0
  fi

  zsh_path="$(command -v zsh)"
  current_shell="${SHELL:-unknown}"

  if [[ "$current_shell" == "$zsh_path" || "$current_shell" == */zsh ]]; then
    return 0
  fi

  warn "Your login shell is $current_shell, not zsh."
  warn "To switch after reviewing the path, run: chsh -s $zsh_path"
  warn "If chsh reports an invalid shell, verify and register it first:"
  warn "  $zsh_path --version"
  warn "  grep -Fxq '$zsh_path' /etc/shells || printf '%s\\n' '$zsh_path' | sudo tee -a /etc/shells"
  warn "  chsh -s $zsh_path"
}

SKIP_BREW=0
SKIP_ZINIT=0
SKIP_NODE=0
SKIP_TPM=0
SKIP_STOW=0
ASSUME_YES=0

main() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --skip-brew)
        SKIP_BREW=1
        ;;
      --skip-zinit)
        SKIP_ZINIT=1
        ;;
      --skip-node)
        SKIP_NODE=1
        ;;
      --skip-tpm)
        SKIP_TPM=1
        ;;
      --skip-stow)
        SKIP_STOW=1
        ;;
      --yes)
        ASSUME_YES=1
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        usage
        die "Unknown option: $1"
        ;;
    esac
    shift
  done

  load_homebrew

  log "Bootstrapping dotfiles from $DOTFILES_DIR"
  log "Detected environment: $(detect_environment)"
  ensure_xdg_dirs

  if [[ "$SKIP_BREW" == "0" ]]; then
    install_brew_bundle
  else
    warn "Skipping Homebrew setup."
  fi

  if [[ "$SKIP_ZINIT" == "0" ]]; then
    install_zinit
  else
    warn "Skipping Zinit setup."
  fi

  if [[ "$SKIP_NODE" == "0" ]]; then
    install_node
  else
    warn "Skipping Node.js setup."
  fi

  if [[ "$SKIP_STOW" == "0" ]]; then
    stow_dotfiles
  else
    warn "Skipping stow."
  fi

  if [[ "$SKIP_TPM" == "0" ]]; then
    install_tpm
  else
    warn "Skipping Tmux Plugin Manager setup."
  fi

  configure_hammerspoon
  configure_alt_tab
  build_bat_cache
  configure_atuin
  check_zsh_shell

  log "Done. Open a new terminal session to load the zsh environment."
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
