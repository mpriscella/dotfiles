{
  config,
  pkgs,
  lib,
  inputs,
  system,
  isDarwinModule ? false,
  ...
}: {
  imports = [
    # Modules. core.nix (shared with codespaces.nix) brings the editor, fish,
    # git, jj, and the rest of the shell setup.
    ./modules/core.nix
    ./modules/php.nix
    ./modules/rust.nix

    # Programs
    ./programs/act.nix
    ./programs/atuin.nix
    ./programs/aws.nix
    ./programs/claude-code.nix
    ./programs/gpg.nix
    ./programs/k9s.nix
    ./programs/mcp.nix
    ./programs/nh.nix
    ./programs/rex.nix
    ./programs/sops.nix
    ./programs/tmux.nix
    ./programs/yazi.nix
    ./programs/yt-dlp.nix
  ];

  config = lib.mkMerge [
    # Only set nixpkgs config when not using nix-darwin (standalone Home
    # Manager).
    (lib.mkIf (!isDarwinModule) {
      nixpkgs.config.allowUnfree = true;

      # On macOS codex is a Homebrew cask (nix-darwin/base.nix) so it can
      # track upstream releases, which nixpkgs trails by weeks.
      home.packages = [
        (import inputs.nixpkgs-unstable {
          inherit system;
          config.allowUnfree = true;
        }).codex
      ];
    })

    {
      home.file = {
        ".ackrc".text = ''
          --pager=less -R
          --ignore-case
        '';
        # From the store, not a symlink to the checkout — see the note in
        # ./modules/neovim.nix. Applying this flake on a host with no clone (or
        # a clone at an unexpected path) would otherwise leave a dangling
        # symlink here and silently fall back to stock Ghostty defaults.
        ".config/ghostty".source = ../config/ghostty;
      };

      home.packages = [
        pkgs.ack
        pkgs.age
        pkgs.asciinema
        pkgs.asciinema-agg
        pkgs.cmake
        pkgs.devcontainer
        pkgs.difftastic
        pkgs.dive
        pkgs.duf
        pkgs.dust
        pkgs.exercism
        pkgs.go
        pkgs.google-cloud-sdk
        pkgs.gping
        pkgs.hyperfine
        pkgs.imagemagick
        pkgs.jjui
        pkgs.just
        pkgs.kind
        pkgs.kubectl
        pkgs.kubernetes-helm
        # Provides lldb-dap, the DAP adapter nvim-dap uses for Zig and Rust.
        pkgs.lldb
        pkgs.lua51Packages.lua
        pkgs.luajitPackages.luarocks
        pkgs.mermaid-cli
        pkgs.ngrok
        pkgs.nodejs_26
        pkgs.pnpm
        pkgs.sops
        pkgs.terraform
        pkgs.tuicr
        pkgs.typescript
        pkgs.uv
        pkgs.yarn
        pkgs.zig
      ];

      # `nix flake init -t templates#<name>` instead of spelling out the
      # full github: URL. Templates live in mpriscella/nix-templates.
      nix.registry.templates.to = {
        type = "github";
        owner = "mpriscella";
        repo = "nix-templates";
      };
    }
  ];
}
