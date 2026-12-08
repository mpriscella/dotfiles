# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with
code in this repository.

## Overview

Cross-platform dotfiles managed with Nix flakes, nix-darwin (macOS), and Home
Manager (Linux). Provides reproducible system and user-level configuration with
host-specific overrides.

## Common Commands

```bash
# Enter development shell (required for darwin-rebuild, home-manager)
nix develop

# Apply configuration (nh shows a package diff; preferred)
nh darwin switch -H <hostname>                 # macOS
nh home switch -c <config>                     # Linux

# Apply configuration (without nh)
darwin-rebuild switch --flake .#<hostname>     # macOS
home-manager switch --flake .#<config>         # Linux

# Validate and test
nix flake check

# Format code (avoid recursive due to nvim cache dirs)
nix fmt flake.nix home-manager nix-darwin

# Update dependencies
nix flake update

# Neovim with isolated config
nvim-dev [files]
```

## Available Configurations

**macOS (nix-darwin):** `macbook-pro-m5`, `macbook-pro-m3` (agent worker; host overrides in `nix-darwin/agent-worker.nix`)

**Linux (home-manager):** `linux`, `linux-arm`

**Codespaces / dev containers (home-manager):** `codespaces`, `codespaces-arm`

Hosts are defined once, in the `darwinHosts` and `homeHosts` tables in
`flake.nix`. The configurations, the checks and the devShell banner are
derived from them. When you add or rename a host, also update this list and
the README table: the `hosts-documented` check fails otherwise.

## Architecture

- **flake.nix** - Entry point: inputs, the host tables, and the
  `mkDarwinConfiguration` / `mkHomeConfiguration` helpers. Both helpers build
  on `homeProfile`, the Home Manager module list shared by darwin and
  standalone hosts.
- **home-manager/home.nix** - The full workstation profile: `modules/core.nix`
  plus everything else (cloud tooling, sops, GPG, PHP, Rust, ...)
- **home-manager/codespaces.nix** - Minimal alternative to `home.nix` (not
  combined with it): just `modules/core.nix`, with signing off. No sops, GPG,
  or cloud tooling. Selected via the `homeModule` argument to
  `mkHomeConfiguration`.
- **home-manager/modules/core.nix** - What both profiles share: Neovim, fish,
  starship, git, jj, and common settings. Program modules bring their own
  runtime packages (fish.nix brings `bat`, git.nix brings `delta`), so a
  profile never adds a package on another module's behalf.
- **home-manager/modules/identity.nix** - `identity.{name,email,signing}`
  options, imported and read by git.nix and jujutsu.nix. Set
  `identity.signing.enable = false` rather than overriding either VCS.
- **home-manager/modules/neovim.nix** - Neovim, its language servers, and
  `~/.config/nvim`, shared by both profiles. The nvim and ghostty configs are
  linked in from the Nix store, so edits under `config/` need a rebuild to
  take effect; use `nvim-dev` (from `nix develop`) to iterate against the
  working tree instead.
- **home-manager/programs/*.nix** - Modular program configurations (git, fish,
  claude-code, etc.)
- **nix-darwin/base.nix** - macOS system-level config (keyboard, homebrew, GUI
  apps). Includes Home Manager as a module.
- **config/nvim/** - Neovim IDE configuration (Lua-based with LSP, Telescope,
  Treesitter)
- **config/nvim/lua/custom/languages.lua** - The language manifest: parsers,
  LSP servers, formatters, linters, and DAP adapters per language, plus the
  binary each tool runs. treesitter/lsp/autoformat/lint/dap read from it.
  The `nvim-languages` flake check (`checks/nvim-languages.lua`) fails if a
  declared binary isn't on the Home Manager profile's PATH or a formatted
  filetype has no parser. Quick loop:
  `nvim --headless --clean -l checks/nvim-languages.lua config/nvim`
- **config/rex/** - Rex terminal config (`init.lua`, custom actions) and
  `scripts/watch.lua`, the event watcher a launchd agent runs. Both read session
  layout snapshots through `scripts/layouts.lua`. Wired up, with
  the `rex-status` helper, in `home-manager/programs/rex.nix`. Check a change
  with `rex config check config/rex/init.lua` before rebuilding.
- Claude Code skills and agents are NOT here: they live in the private
  [mpriscella/ai-toolbox](https://github.com/mpriscella/ai-toolbox) plugin
  marketplace (`toolbox` plugin).
- **secrets/** - Encrypted secrets using sops-nix with age encryption

Packages that aren't in nixpkgs live in
[mpriscella/nix-packages](https://github.com/mpriscella/nix-packages), not in
this repo. Its `overlays.default` is applied in both config paths in
`flake.nix`, so they resolve as ordinary attributes (e.g. `pkgs.laravel-lsp`).
Add a new custom package there rather than reintroducing a local `pkgs/`
directory.

Packages taken from nixpkgs-unstable (neovim, codex, ...) go through
`unstableOverlay` in `flake.nix`, with a comment saying why and when to drop
it. Modules always write `pkgs.<name>`. They never import a flake input
themselves, and modules get no `inputs` or `system` argument. For platform
checks, use `pkgs.stdenv.hostPlatform.isDarwin`.

## Key Conventions

- All macOS configuration goes through nix-darwin, not standalone Home Manager
- Home Manager is included as a nix-darwin module for unified macOS config
- Per-host GPG signing keys are passed via `gpgSigningKey` parameter
- Secrets are edited with `sops secrets/secrets.yaml` (never commit unencrypted)
- Neovim config is Lua-based, not VimScript
- Follow Conventional Commits for PR titles (feat:, fix:, chore:, docs:)

## Adding a Language to Neovim

1. Add an entry to `config/nvim/lua/custom/languages.lua` (and any new tool to
   its `tools` table; per-server settings go in `lsp.lua`)
2. Add the binaries' packages: `modules/neovim.nix` for editor-only tools, or
   a language module like `modules/php.nix` / `modules/rust.nix` for a full
   toolchain
3. Run the language check (above), then `nix flake check`

## Adding New Program Configuration

1. Create `home-manager/programs/<program>.nix`
2. Import it in `home-manager/home.nix`, or in `home-manager/modules/core.nix`
   if the Codespaces profile needs it too
3. Test with `nix flake check`
4. Apply with `darwin-rebuild switch` or `home-manager switch`
