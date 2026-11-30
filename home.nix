{ config, lib, pkgs, ... }:

let
  repo = "${config.home.homeDirectory}/ghq/github.com/tknkaa/dotfiles";

  linkPackages = [ "zsh" "git" "starship" "herdr" "nvim" "claude" "opencode" "fcitx5" "mimeapps" "bin" "worktrunk" ];

  linksOf = pkg:
    let root = ./. + "/${pkg}";
    in map
      (file:
        let rel = lib.removePrefix (toString root + "/") (toString file);
        in lib.nameValuePair rel { source = config.lib.file.mkOutOfStoreSymlink "${repo}/${pkg}/${rel}"; })
      (lib.filesystem.listFilesRecursive root);
in
{
  home = {
    username = "tknkaa";
    homeDirectory = "/home/tknkaa";
    stateVersion = "25.11";
    file = lib.listToAttrs (lib.concatMap linksOf linkPackages);
  };

  programs.home-manager.enable = true;
  home.enableNixpkgsReleaseCheck = false;
  news.display = "silent";

  targets.genericLinux.enable = true;
  fonts.fontconfig.enable = true;

  services.syncthing.enable = true;

  home.packages = with pkgs; [
    neovim
    tree-sitter
    starship
    zsh-autosuggestions
    zsh-syntax-highlighting

    bat
    eza
    fzf
    zoxide
    delta
    gh
    ghq
    ripgrep
    bottom
    httpie
    just
    wl-clipboard
    xclip
    unzip
    dnsutils
    direnv
    libnotify

    go
    gopls
    rustup
    uv
    nodejs_latest
    bun
    pnpm
    elan
    clang-tools
    typst

    awscli2
    azure-cli
    google-cloud-sdk
    tfenv
    postgresql
    sqlite
    k6
    xk6

    herdr
    worktrunk
    rtk
    hunk
    claude-code
    codex
    opencode
    shopify-cli
    marp-cli
    agent-browser
    (callPackage ./nix/npm-tools { })

    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
  ];
}
