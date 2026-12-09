{pkgs, ...}: {
  # Global stable Rust for one-off crates and `cargo install`. Rust projects
  # bring their own toolchain (and rust-analyzer, matched to it) through a
  # per-project flake and direnv, which puts it ahead of these on PATH. The
  # editor side lives in config/nvim/lua/custom/languages.lua.
  home.packages = [
    pkgs.cargo
    pkgs.clippy
    pkgs.rustc
    pkgs.rustfmt
  ];

  # Binaries built with `cargo install`.
  home.sessionPath = ["$HOME/.cargo/bin"];
}
