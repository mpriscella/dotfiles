# What every profile shares: the editor, the shell, version control, and the
# settings any machine of mine wants. Imported by both home.nix (the full
# workstation) and codespaces.nix (dev containers).
#
# Program modules bring their own runtime packages (fish.nix brings bat for
# its `cat` alias, git.nix brings delta for its pager, neovim.nix brings what
# its plugins shell out to), so a profile never has to know about them.
{pkgs, ...}: {
  imports = [
    ./neovim.nix

    ../programs/direnv.nix
    ../programs/eza.nix
    ../programs/fish.nix
    ../programs/gh.nix
    ../programs/git.nix
    ../programs/jujutsu.nix
    ../programs/starship.nix
    ../programs/zoxide.nix
  ];

  home.file.".config/nix/nix.conf".text = ''
    # On macOS nix-darwin also sets experimental-features system-wide; this
    # covers standalone home-manager on Linux and in containers (upstream Nix
    # doesn't enable flakes by default).
    experimental-features = nix-command flakes
    warn-dirty = false
  '';

  home.packages = [
    pkgs.fzf
    pkgs.jq
    pkgs.yq
  ];

  home.sessionVariables = {
    PAGER = "less";
    LESS = "-R";
  };

  programs.man.enable = true;
  programs.home-manager.enable = true;
}
