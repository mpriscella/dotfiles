{...}: {
  # Codex is installed the upstream way, `npm install -g @openai/codex`,
  # not from nixpkgs, so it tracks releases as soon as they ship. Nix's npm
  # defaults its global prefix to the read-only Nix store, so point it at a
  # writable directory. Set via env var rather than ~/.npmrc so that file
  # stays writable for `npm login`.
  home.sessionVariables.NPM_CONFIG_PREFIX = "$HOME/.npm-global";
  home.sessionPath = ["$HOME/.npm-global/bin"];
}
