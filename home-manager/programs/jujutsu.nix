{
  config,
  pkgs,
  lib,
  ...
}: let
  identity = config.identity;
in {
  imports = [../modules/identity.nix];

  programs.jujutsu = {
    enable = true;

    settings = lib.mkMerge [
      {
        git = {
          auto-track-bookmarks = "main";
          fetch-tags = true;
        };
        # `jj review [REVSET]` opens tuicr on a revset (default `@`, like
        # `jj diff`), e.g. `jj review 'trunk()..@'` for the whole stack.
        # Kept separate from `jj diff`: aliases can't shadow built-ins, and
        # an interactive diff-formatter would break piping and `jj log -p`.
        aliases.review = [
          "util"
          "exec"
          "--"
          "sh"
          "-c"
          ''exec ${pkgs.tuicr}/bin/tuicr -r "''${1:-@}"''
          "jj-review"
        ];
        template-aliases = {
          "format_timestamp(timestamp)" = "timestamp.ago()";
        };
        templates = {
          "git_push_bookmark" = ''"mpriscella/push-" ++ change_id.short()'';
        };
        user = {
          name = identity.name;
          email = identity.email;
        };
        ui = {
          default-command = "log";
          diff-formatter = ["${pkgs.difftastic}/bin/difft" "--color=always" "$left" "$right"];
          editor = "nvim";
          paginate = "never";
        };
      }

      # Key selection lives in modules/identity.nix.
      {
        signing =
          if identity.signing.enable
          then {
            behavior = "own";
            backend = "gpg";
            key = identity.signing.key;
            backends.gpg.program = "${pkgs.gnupg}/bin/gpg";
          }
          # Not jj's default ("keep"), which re-signs commits that were
          # already signed and would fail with no key to sign them with.
          else {behavior = "drop";};
      }
    ];
  };
}
