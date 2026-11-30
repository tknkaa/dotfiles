# dotfiles

Fedora (GNOME / Wayland) setup: Ptyxis + herdr + Neovim + zsh.
CLI tools, fonts and config links are managed by [Home Manager](https://github.com/nix-community/home-manager)
(standalone, `flake.nix` / `home.nix`). dnf only installs what has to live in the system:
zsh (login shell), Ptyxis, Chrome, podman, fcitx5, and the C toolchain.

## Setup

```sh
ghq get tknkaa/dotfiles
cd ~/ghq/github.com/tknkaa/dotfiles
./install.sh   # dnf, Nix, home-manager switch, rust toolchain, npm leftovers, login shell
./gnome.sh     # Caps→Ctrl, cursor theme, keyboard layout, Ptyxis font + palette
```

After editing `home.nix`, run `./install.sh switch`.

## Layout

Each top-level directory (`zsh`, `git`, `nvim`, `claude`, ...) mirrors `$HOME`.
`home.nix` links every file in the directories listed in `linkPackages`
with `mkOutOfStoreSymlink`, so editing `~/.config/...` edits the repo directly
and new files need only `./install.sh switch`. The repo must live at
`~/ghq/github.com/tknkaa/dotfiles`.

npm tools missing from nixpkgs (`cf`, `difit`) are built from `nix/npm-tools/` (package.json + lockfile).
Still installed by `install.sh`: coolify-cli, k6-mqtt.

## Files kept out of the repo

- `~/.config/secrets.env` — API keys, sourced by `.zshrc`:
  ```sh
  export GEMINI_API_KEY="..."
  export GOOGLE_GENERATIVE_AI_API_KEY="$GEMINI_API_KEY"
  export KAGGLE_API_TOKEN="..."
  export CLOUDFLARE_ACCOUNT_ID="..."
  ```
- `~/.config/git/config.local` — git identity:
  ```ini
  [user]
  	name = ...
  	email = ...
  ```

## Docs

Tool-specific notes live in [`docs/`](docs/):

- [Claude Code](docs/claude-code.md) — how to insert a newline (`Ctrl+J`)
- [herdr](docs/herdr.md) — keybindings and commands
- [Neovim](docs/neovim.md) — LSP sources
- [fcitx5 + Mozc](docs/fcitx5.md) — Japanese input on GNOME/Wayland
