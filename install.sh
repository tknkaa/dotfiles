#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

DNF_PACKAGES=(
  ptyxis zsh stow
  gcc make openssl-devel libxcrypt-compat
  google-chrome-stable
  podman podman-docker podman-compose
  fcitx5 fcitx5-mozc fcitx5-autostart fcitx5-configtool
)

STOW_PACKAGES=(zsh git starship herdr nvim claude opencode fcitx5 mimeapps bin worktrunk)

COOLIFY_VERSION=v1.11.0
K6_MQTT_K6_VERSION=v1.8.2
XK6_MQTT_VERSION=v0.40.3

log() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }

install_dnf() {
  sudo dnf install -y fedora-workstation-repositories
  sudo dnf config-manager setopt google-chrome.enabled=1

  log "Installing dnf packages"
  sudo dnf install -y "${DNF_PACKAGES[@]}"
}

install_nix() {
  if [ ! -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
    log "Installing Nix"
    curl -fsSL https://install.determinate.systems/nix | sh -s -- install --prefer-upstream-nix --no-confirm
  fi
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
}

disable_dnf_syncthing() {
  [ -L "$HOME/.config/systemd/user/default.target.wants/syncthing.service" ] || return 0
  log "Disabling dnf syncthing unit (Home Manager manages it)"
  systemctl --user disable syncthing.service
}

home_manager_switch() {
  log "Applying Home Manager configuration"
  NIX_CONFIG="warn-dirty = false" nix run home-manager -- switch --flake "$DOTFILES#tknkaa" -b hm-backup
}

install_user_tools() {
  export PATH="$HOME/.nix-profile/bin:$PATH"

  if ! rustup toolchain list | grep -q stable; then
    log "Installing Rust stable toolchain"
    rustup toolchain install stable --component rust-analyzer,rust-src
    rustup default stable
  fi

  if [ ! -x "$HOME/go/bin/coolify" ]; then
    log "Installing coolify-cli"
    go install github.com/coollabsio/coolify-cli/coolify@"$COOLIFY_VERSION"
  fi

  if [ ! -x "$HOME/.local/bin/k6-mqtt" ]; then
    log "Building k6-mqtt (xk6)"
    mkdir -p "$HOME/.local/bin"
    xk6 build "$K6_MQTT_K6_VERSION" \
      --with github.com/pmalhaire/xk6-mqtt@"$XK6_MQTT_VERSION" \
      --output "$HOME/.local/bin/k6-mqtt"
  fi
}

set_login_shell() {
  local zsh_path=/usr/bin/zsh
  if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$zsh_path" ]; then
    log "Changing login shell to zsh (takes effect after re-login)"
    sudo usermod -s "$zsh_path" "$USER"
  fi
}

case "${1:-all}" in
  all)
    install_dnf
    install_nix
    disable_dnf_syncthing
    home_manager_switch
    install_user_tools
    set_login_shell
    log "Done. Log out and back in to start using zsh."
    ;;
  switch)
    install_nix
    disable_dnf_syncthing
    home_manager_switch
    ;;
  *)
    echo "usage: $0 [all|switch]" >&2
    exit 1
    ;;
esac
