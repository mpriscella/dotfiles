{
  config,
  pkgs,
  lib,
  ...
}: let
  identity = config.identity;
in {
  imports = [../modules/identity.nix];

  # On PATH as well as in the pager settings below, for piping into by hand.
  home.packages = [pkgs.delta];

  programs.git = {
    enable = true;

    settings = lib.mkMerge [
      {
        aliases = {
          chb = "checkout -b";
          dft = "difftool --tool difftastic";
        };

        difftool.difftastic.cmd = "${pkgs.difftastic}/bin/difft \"$LOCAL\" \"$REMOTE\"";
        difftool.prompt = false;

        user = {
          name = identity.name;
          email = identity.email;
        };

        init.defaultBranch = "main";
        pull.rebase = false;
        push.autoSetupRemote = true;
        core.editor = "nvim";

        # difftastic is the default diff view (matching jj); merges stay in vim.
        diff.tool = "difftastic";
        merge.tool = "vimdiff";

        core.pager = "${pkgs.delta}/bin/delta";
        interactive.diffFilter = "${pkgs.delta}/bin/delta --color-only";
        delta = {
          navigate = true;
        };
        merge.conflictstyle = "zdiff3";
      }

      # Key selection lives in modules/identity.nix.
      (lib.mkIf identity.signing.enable {
        user.signingkey = identity.signing.key;
        commit.gpgsign = true;
        tag.gpgsign = true;
        gpg.program = "${pkgs.gnupg}/bin/gpg";
      })
    ];

    ignores = [
      ".DS_Store"
      ".direnv/"
      ".norender-markdown"
      "*.log"
      ".env"
      ".env.local"
      "node_modules/"
      ".next/"
      "dist/"
      "build/"
    ];
  };
}
