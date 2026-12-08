# Minimal profile for GitHub Codespaces / generic dev containers.
#
# Used instead of home.nix (not alongside it) — see `homeModule` in
# mkHomeConfiguration. Both build on modules/core.nix: the editor and a shell
# that feels like home. What this profile leaves out is anything that depends
# on this machine being *mine*:
#
#   - No sops/age: the decryption key never leaves the laptop, so any module
#     that reads a secret is out (sops.nix, mcp.nix, and the fish snippet that
#     exports GITHUB_MCP_TOKEN, guarded in programs/fish.nix).
#   - No GPG: there's no signing key in an ephemeral container, so signing is
#     turned off below (identity.signing, read by git.nix and jujutsu.nix).
#   - No cloud/infra tooling (aws, k9s, kubectl, gcloud), no PHP/Laravel or
#     Rust toolchain, no media tools. Add ./modules/php.nix (or rust.nix) to
#     the imports if a Codespace ever needs it.
#   - No nh.nix: NH_FLAKE would point at a checkout path that doesn't exist
#     here.
{
  pkgs,
  lib,
  ...
}: {
  imports = [./modules/core.nix];

  nixpkgs.config.allowUnfree = true;

  identity.signing.enable = false;

  home.packages = [
    # nvim-treesitter compiles parsers at runtime and needs a C compiler. The
    # Codespaces universal image ships one, but a slimmer devcontainer base
    # (node, python-only) may not.
    pkgs.gcc
  ];

  # Install-time cost cuts. Both are local builds the binary cache can't
  # serve: fish's generator runs a Python man-page parser once per package
  # (~35 derivations, plus a whole python3 just to run it), and the HM manual
  # evaluates every option to render home-configuration.nix(5).
  programs.fish.generateCompletions = lib.mkForce false;
  manual.manpages.enable = false;
}
