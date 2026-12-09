# Who commits, and whether to sign. Read by programs/git.nix and
# programs/jujutsu.nix, which import this module themselves, so a profile only
# sets options here instead of overriding each VCS's settings.
{
  config,
  lib,
  userConfig,
  gpgSigningKey,
  ...
}: let
  cfg = config.identity;
in {
  options.identity = {
    name = lib.mkOption {
      type = lib.types.str;
      default = userConfig.name;
      description = "Author name for git and jj.";
    };

    email = lib.mkOption {
      type = lib.types.str;
      default = userConfig.email;
      description = "Author email for git and jj.";
    };

    signing = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Sign commits and tags with GPG. Turn off where there's no key, such
          as an ephemeral container (codespaces.nix).
        '';
      };

      key = lib.mkOption {
        type = lib.types.str;
        # Prefer an explicit per-host key ID when provided; otherwise sign
        # with the key GPG resolves from the committer email. This decouples
        # signing from any hardcoded fingerprint, so a key generated at
        # install time (see install.sh) is picked up without a rebuild.
        default =
          if gpgSigningKey != null && gpgSigningKey != ""
          then gpgSigningKey
          else cfg.email;
        defaultText = lib.literalMD "the host's `gpgSigningKey`, else `identity.email`";
        description = "GPG key ID, or an email GPG resolves to a key.";
      };
    };
  };
}
