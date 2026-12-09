{pkgs, ...}: let
  # One interpreter, named once, so composer, laravel and phpactor all follow
  # nixpkgs' default PHP together. Pinning a version here (e.g. php85) means
  # overriding the PHP apps to match, and mismatched apps break, because their
  # wrappers export PHP_INI_SCAN_DIR for their own interpreter and child `php`
  # processes inherit it. frankenphp isn't installed globally: it needs its
  # own embed+ZTS PHP build, so projects that use it add it to their flake.
  php = pkgs.php;
in {
  home.file = {
    # mago owns PHP diagnostics (see nvim lint.lua); phpactor's overlap
    # with it and false-positive on Laravel/Eloquent magic methods (e.g.
    # Model::firstOrCreate). This must be a config file rather than LSP
    # initializationOptions because phpactor outsources diagnostics to a
    # subprocess that only reads config files.
    ".config/phpactor/phpactor.json".text = ''
      {
        "language_server_worse_reflection.diagnostics.enable": false
      }
    '';
  };

  # laravel-cli, laravel-cloud-cli and laravel-lsp below are not from nixpkgs —
  # they come from github:mpriscella/nix-packages, applied as an overlay in
  # flake.nix.
  home.packages = [
    # Runtimes and tooling
    php
    php.packages.composer
    pkgs.laravel-cli # Standalone Rust CLI; replaces nixpkgs' Composer installer.
    pkgs.laravel-cloud-cli
    pkgs.blade-formatter

    # Xdebug DAP adapter under a stable name for nvim-dap (the store
    # path of the vscode extension changes on every update).
    (pkgs.writeShellScriptBin "php-debug-adapter" ''
      exec ${pkgs.nodejs_24}/bin/node ${pkgs.vscode-extensions.xdebug.php-debug}/share/vscode/extensions/xdebug.php-debug/out/phpDebug.js "$@"
    '')

    # Language servers
    pkgs.mago
    pkgs.phpactor
    pkgs.laravel-lsp
  ];
}
