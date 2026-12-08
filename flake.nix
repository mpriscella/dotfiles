{
  description = "Personal dotfiles with Home Manager and nix-darwin";

  inputs = {
    nixpkgs = {
      url = "https://flakehub.com/f/DeterminateSystems/nixpkgs-weekly/0.1";
    };

    nixpkgs-unstable = {
      url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Packages not in nixpkgs (laravel-lsp, laravel-cloud-cli), kept in their
    # own flake so other repos can consume them without inheriting everything
    # above. Applied below as an overlay.
    nix-packages = {
      url = "github:mpriscella/nix-packages";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    nixpkgs-unstable,
    nix-darwin,
    home-manager,
    sops-nix,
    nix-packages,
  } @ inputs: let
    systems = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];

    forAllSystems = nixpkgs.lib.genAttrs systems;

    # Packages taken from nixpkgs-unstable instead of the pinned nixpkgs. This
    # overlay is the only place that decides a package's channel: modules
    # always write `pkgs.<name>` and never import an input themselves. Each
    # entry says why it's here and when to drop it.
    unstableOverlay = final: prev: let
      # One evaluation of nixpkgs-unstable per package set, with the base
      # set's allowUnfree (codex is unfree).
      unstable = import nixpkgs-unstable {
        system = prev.stdenv.hostPlatform.system;
        config.allowUnfree = prev.config.allowUnfree or false;
      };
    in {
      # Broken in the pinned nixpkgs: the Rust *-sys crates there now link
      # system libraries (oniguruma, libgit2, zstd) the package doesn't
      # declare, so the build panics. Drop once the pinned nixpkgs builds it.
      inherit (unstable) tuicr;

      # The editor tracks unstable on purpose (the config uses new Neovim
      # APIs as they land). Permanent.
      inherit (unstable) neovim;

      # nixpkgs trails upstream releases by weeks. Linux only: on macOS codex
      # is a Homebrew cask (nix-darwin/base.nix). Permanent.
      inherit (unstable) codex;
    };

    overlays = [nix-packages.overlays.default unstableOverlay];

    mkDarwinUser = {username}: {
      environment.shells = ["/run/current-system/sw/bin/fish"];
      # knownUsers (with a matching uid) is required for nix-darwin to actually
      # enforce the shell via dscl — without it the shell setting is decorative.
      users.knownUsers = [username];
      users.users.${username} = {
        name = username;
        home = "/Users/${username}";
        shell = "/run/current-system/sw/bin/fish";
        uid = 501;
      };
      system.primaryUser = username;
    };

    # Shared user identity configuration
    userConfig = {
      name = "Mike Priscella";
      email = "mpriscella@gmail.com";
    };

    mkHomeConfiguration = {
      system ? "aarch64-darwin",
      username,
      gpgSigningKey ? null,
      isDarwinModule ? false,
      homeDirectory ? null,
      # Top-level profile module. home.nix is the full workstation; the
      # codespaces profile swaps in a much smaller one (see
      # home-manager/codespaces.nix). They are alternatives, never combined.
      homeModule ? ./home-manager/home.nix,
      modules ? [],
      extraSpecialArgs ? {},
    }: let
      calculatedHomeDirectory =
        if homeDirectory != null
        then homeDirectory
        else if nixpkgs.lib.hasInfix "darwin" system
        then "/Users/${username}"
        else "/home/${username}";

      baseModules =
        [
          # Only set system metadata when not used as nix-darwin module
          (nixpkgs.lib.optionalAttrs (!isDarwinModule) {
            home.username = username;
            home.homeDirectory = calculatedHomeDirectory;
            home.stateVersion = "25.05";
          })
          sops-nix.homeManagerModules.sops
          homeModule
        ]
        ++ modules;

      baseExtraSpecialArgs =
        {
          inherit gpgSigningKey;
          inherit userConfig;
        }
        // extraSpecialArgs;
    in
      if isDarwinModule
      then
        # When used as nix-darwin module, return module configuration directly
        {
          imports = baseModules;
          _module.args = baseExtraSpecialArgs;
        }
      else
        # When used standalone, wrap in homeManagerConfiguration
        home-manager.lib.homeManagerConfiguration {
          # Imported explicitly rather than taken from legacyPackages, because
          # overlays can only be applied at import time. allowUnfree belongs
          # here, not in a profile's `nixpkgs.config`: home-manager ignores
          # that option whenever a `pkgs` is handed to it like this. (On macOS
          # nix-darwin/base.nix sets it, and useGlobalPkgs passes it on.)
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
            inherit overlays;
          };
          modules = baseModules;
          extraSpecialArgs = baseExtraSpecialArgs;
        };

    mkDarwinConfiguration = {
      system ? "aarch64-darwin",
      username,
      gpgSigningKey ? null,
      # Host-specific nix-darwin modules, layered on top of base.nix.
      extraModules ? [],
    }:
      nix-darwin.lib.darwinSystem {
        inherit system;
        modules =
          extraModules
          ++ [
            # Set here rather than in base.nix because darwinSystem is called
            # without specialArgs, so the modules themselves cannot see `inputs`.
            # home-manager.useGlobalPkgs below means Home Manager inherits it.
            {nixpkgs.overlays = overlays;}
            ./nix-darwin/base.nix
            ./nix-darwin/karabiner.nix
            (mkDarwinUser {
              inherit username;
            })
            home-manager.darwinModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.${username} = nixpkgs.lib.mkMerge [
                (mkHomeConfiguration {
                  inherit system username gpgSigningKey;
                  isDarwinModule = true;
                  modules = [./home-manager/darwin.nix];
                })
                {
                  home.stateVersion = "25.05";
                }
              ];
            }
          ];
      };
  in {
    darwinConfigurations = {
      "macbook-pro-m5" = mkDarwinConfiguration {
        username = "mpriscella";
      };

      # Personal laptop, used as an unattended agent worker.
      "macbook-pro-m3" = mkDarwinConfiguration {
        username = "mpriscella";
        extraModules = [./nix-darwin/agent-worker.nix];
      };
    };

    homeConfigurations = {
      "linux-arm" = mkHomeConfiguration {
        system = "aarch64-linux";
        username = "mpriscella";
      };
      "linux" = mkHomeConfiguration {
        system = "x86_64-linux";
        username = "mpriscella";
      };

      # Codespaces / dev containers: neovim plus a familiar shell, nothing
      # that needs a secret or a signing key. install.sh selects these
      # automatically when $CODESPACES is set. The username must match the
      # container's user — `codespace` in the GitHub-provided images; add
      # another entry here for a devcontainer that runs as `vscode` or `node`.
      "codespaces" = mkHomeConfiguration {
        system = "x86_64-linux";
        username = "codespace";
        homeModule = ./home-manager/codespaces.nix;
      };
      "codespaces-arm" = mkHomeConfiguration {
        system = "aarch64-linux";
        username = "codespace";
        homeModule = ./home-manager/codespaces.nix;
      };
    };

    # Bootstrap a machine that already has Nix:
    #   nix run github:mpriscella/dotfiles#install [-- --build-only <config>]
    # This is install.sh minus its Nix-install step (the script detects Nix is
    # present and skips it). A truly bare machine still needs ./install.sh or
    # the curl | bash bootstrap, since `nix run` can't run before Nix exists.
    # Run from the flake ref there is no local checkout, so the script clones
    # the repo to its default DOTFILES_DIR before applying.
    apps = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      install = {
        type = "app";
        program = nixpkgs.lib.getExe (pkgs.writeShellApplication {
          name = "dotfiles-install";
          runtimeInputs = [pkgs.git pkgs.curl];
          text = builtins.readFile ./install.sh;
        });
      };
    });

    devShells = forAllSystems (system: {
      default = nixpkgs.legacyPackages.${system}.mkShell {
        buildInputs =
          [
            home-manager.packages.${system}.default
            (nixpkgs.legacyPackages.${system}.writeShellScriptBin "nvim-dev" ''
              # Isolate XDG_CONFIG_HOME in a temp dir holding only a symlink to
              # the repo's nvim config. Pointing it at config/ directly lets
              # child processes (fish, via :! and friends) scribble their own
              # config files into the repo, and a relative XDG_CONFIG_HOME
              # breaks if the working directory changes inside nvim.
              tmp=$(mktemp -d)
              trap 'rm -rf "$tmp"' EXIT
              ln -s "$PWD/config/nvim" "$tmp/nvim"
              XDG_CONFIG_HOME="$tmp" nvim "$@"
            '')
          ]
          ++ nixpkgs.lib.optionals (nixpkgs.lib.hasInfix "darwin" system) [
            nix-darwin.packages.${system}.darwin-rebuild
          ];

        shellHook = ''
          cat <<EOF
              ____        __  _____ __
             / __ \____  / /_/ __(_) /__  _____
            / / / / __ \/ __/ /_/ / / _ \/ ___/
           / /_/ / /_/ / /_/ __/ / /  __(__  )
          /_____/\____/\__/_/ /_/_/\___/____/
          EOF

          echo ""
          echo "Nix Darwin commands:"
          echo "  sudo darwin-rebuild build --flake .#<hostname>   # Build system config"
          echo "  sudo darwin-rebuild switch --flake .#<hostname>  # Apply system config"
          echo "  sudo darwin-rebuild switch --rollback            # Rollback to previous config"
          echo "  nvim-dev [files]                                 # Neovim with isolated config"
          echo ""
          echo "Available Nix Darwin configurations:"
          echo "  macbook-pro-m5, macbook-pro-m3"
          echo ""
          echo ""
          echo "Home Manager commands:"
          echo "  home-manager build --flake .#<hostname>          # Build home-manager config"
          echo "  home-manager switch --flake .#<hostname>         # Apply home-manager config"
          echo "  home-manager switch --rollback                   # Rollback to previous config"
          echo ""
          echo "Available Home Manager configurations:"
          echo "  linux, linux-arm, codespaces, codespaces-arm"
          echo ""
          echo ""
          echo "Nix commands:"
          echo "  nix flake check                                  # Validate and test flake"
          echo "  nix flake update                                 # Update dependencies"
          echo "  nix fmt flake.nix home-manager nix-darwin        # Format code"
          echo ""
          echo ""
          echo "Nix Helper (nh) commands:"
          echo "  nh darwin switch -H <hostname>                   # Apply system config (shows package diff)"
          echo "  nh home switch -c <configuration>                # Apply home-manager config (shows package diff)"
          echo "  nh clean all                                     # Clean Nix store"
          echo "  nh search <query> [--limit n]                    # Search packages"
        '';
      };
    });

    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);

    checks = forAllSystems (
      system: let
        pkgs = nixpkgs.legacyPackages.${system};

        # Runs checks/nvim-languages.lua with a Home Manager profile's bin/ on
        # PATH: every binary the Neovim language manifest
        # (config/nvim/lua/custom/languages.lua) declares must resolve there,
        # and every formatted filetype must have a treesitter parser. The
        # profile's own neovim runs it, so nothing else enters the PATH.
        nvimLanguagesCheck = homePath:
          pkgs.runCommand "nvim-languages" {} ''
            HOME=$TMPDIR PATH=${homePath}/bin \
              nvim --headless --clean -l ${./checks/nvim-languages.lua} ${./config/nvim}
            touch $out
          '';

        linuxHome = mkHomeConfiguration {
          system = system;
          username = "mpriscella";
        };

        macosChecks = nixpkgs.lib.optionalAttrs (nixpkgs.lib.hasInfix "darwin" system) (
          nixpkgs.lib.mapAttrs (_: cfg: cfg.system) self.darwinConfigurations
          // {
            # Every darwin host shares one Home Manager profile; check one.
            nvim-languages = let
              cfg = self.darwinConfigurations."macbook-pro-m5".config;
            in
              nvimLanguagesCheck cfg.home-manager.users.${cfg.system.primaryUser}.home.path;
          }
        );
        linuxChecks = nixpkgs.lib.optionalAttrs (nixpkgs.lib.hasInfix "linux" system) {
          linux = linuxHome.activationPackage;
          nvim-languages = nvimLanguagesCheck linuxHome.config.home.path;
          codespaces =
            (mkHomeConfiguration {
              system = system;
              username = "codespace";
              homeModule = ./home-manager/codespaces.nix;
            }).activationPackage;
        };
      in
        macosChecks // linuxChecks
    );
  };
}
