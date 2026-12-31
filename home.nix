{ config, lib, pkgs, ... }:

let
  repo = "${config.home.homeDirectory}/ghq/github.com/tknkaa/dotfiles";
  bun = pkgs.bun.overrideAttrs (_: rec {
    version = "1.5.0";
    src = pkgs.fetchurl {
      url = "https://github.com/oven-sh/bun/releases/download/bun-v${version}/bun-linux-x64.zip";
      hash = "sha256-qIJw1DASw90L9B8Zd691OFHDg7F5yImuHbqCLENTO44=";
    };
  });
  link = path: config.lib.file.mkOutOfStoreSymlink "${repo}/${path}";

  linkFiles = target: dir:
    let root = ./. + "/${dir}";
    in lib.listToAttrs (map
      (file:
        let rel = lib.removePrefix (toString root + "/") (toString file);
        in lib.nameValuePair "${target}/${rel}" { source = link "${dir}/${rel}"; })
      (lib.filesystem.listFilesRecursive root));
in
{
  home = {
    username = "tknkaa";
    homeDirectory = "/home/tknkaa";
    stateVersion = "25.11";
    # shopify-cli otherwise downloads cloudflared into its read-only /nix/store path.
    sessionVariables.SHOPIFY_CLI_CLOUDFLARED_PATH = "${pkgs.cloudflared}/bin/cloudflared";
    file = {
      ".zshrc".source = link "config/zsh/zshrc";
      ".local/bin/wt-setup-worktree.sh".source = link "bin/wt-setup-worktree.sh";
    } // linkFiles ".claude" "config/claude";
  };

  xdg.configFile = {
    "git/config".source = link "config/git/config";
    "starship.toml".source = link "config/starship/starship.toml";
    "direnv/direnv.toml".source = link "config/direnv/direnv.toml";
    "nix/nix.conf".source = link "config/nix/nix.conf";
    "herdr/config.toml".source = link "config/herdr/config.toml";
    "nvim/init.lua".source = link "config/nvim/init.lua";
    "worktrunk/config.toml".source = link "config/worktrunk/config.toml";
    "mimeapps.list".source = link "config/mimeapps/mimeapps.list";
    "fcitx5/config".source = link "config/fcitx5/config";
    "fcitx5/profile".source = link "config/fcitx5/profile";
    "environment.d/fcitx5.conf".source = link "config/fcitx5/environment.conf";
  } // linkFiles "opencode" "config/opencode";

  programs.home-manager.enable = true;
  home.enableNixpkgsReleaseCheck = false;
  news.display = "silent";

  targets.genericLinux.enable = true;
  fonts.fontconfig.enable = true;

  services.syncthing.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.rex = {
    enable = true;
    sshGuard = false;
  };

  home.packages = with pkgs; [
    cloudflare-warp
    gogcli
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
    libnotify

    go
    gopls
    phpactor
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
    cloudflared
    marp-cli
    # The claude-code wrapper puts nix alsa-lib in LD_LIBRARY_PATH; Chrome inherits it, loads nix glibc, and crashes, so unset it
    (writeShellScriptBin "agent-browser" ''
      exec env -u LD_LIBRARY_PATH ${agent-browser}/bin/agent-browser "$@"
    '')
    (callPackage ./nix/npm-tools { })

    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
  ];
}
