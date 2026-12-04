# Initialise Homebrew environment variables for both macOS and Linux
if [[ -x "/opt/homebrew/bin/brew" ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x "/usr/local/bin/brew" ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
elif [[ -x "/home/linuxbrew/.linuxbrew/bin/brew" ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

typeset -U PATH                 # avoid duplicates in the path
PATH="$HOME/.local/bin:$PATH"   # ensure user commands take preference

# Rex CLI: Rex only adds this to PATH inside its own terminals; `Current` follows app updates
rex_bin="$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS"
[[ -x "$rex_bin/rex" ]] && PATH="$PATH:$rex_bin"
unset rex_bin
