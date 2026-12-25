{ user, ... }:

# nix-darwin: the system (root) level of the Mac. Everything that belongs to
# the user account (dotfiles, apps, user services, user defaults) stays in the
# home-manager profiles from the dotfiles repo, pulled in as a module (see
# flake.nix).
#
# Assumes the official multi-user Nix installer (nix-darwin manages the Nix
# daemon). With the Determinate Systems installer, set `nix.enable = false`.
{
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  # Set once at installation time; see `darwin-rebuild changelog` before bumping.
  system.stateVersion = 7;

  # User-scoped options (defaults, user launchd agents) apply to this user.
  system.primaryUser = user;
  users.users.${user}.home = "/Users/${user}";

  # ── Nix ────────────────────────────────────────────────────────────────────
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [ "@admin" ];
  };
  nix.optimise.automatic = true;
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 30d";
  };

  # ── home-manager ───────────────────────────────────────────────────────────
  home-manager = {
    useGlobalPkgs = true; # same nixpkgs (and allowUnfree) as the system
    useUserPackages = true;
    # A fresh macOS install can already have e.g. ~/.zshrc; move it aside
    # instead of failing the switch.
    backupFileExtension = "before-home-manager";
  };

  # ── Shell ──────────────────────────────────────────────────────────────────
  # Keep nix-darwin's /etc/zshrc/zshenv (they put the nix-darwin and per-user
  # profiles on PATH), but leave prompt and completion to grml (zsh/zsh.nix).
  programs.zsh = {
    enable = true;
    enableCompletion = false;
    promptInit = "";
  };

  # ── Security ───────────────────────────────────────────────────────────────
  # Touch ID for sudo; `reattach` makes it work inside tmux too.
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  # Built-in application firewall (Linux: ufw, default deny incoming).
  networking.applicationFirewall = {
    enable = true;
    enableStealthMode = true;
  };

  system.defaults.loginwindow.GuestEnabled = false;

  # ── Keyboard ───────────────────────────────────────────────────────────────
  # Karabiner-Elements needs a system extension + root daemons, so it is
  # installed here; its config lives in the dotfiles (karabiner/).
  services.karabiner-elements.enable = true;

  # ── Power ──────────────────────────────────────────────────────────────────
  # hypridle: display off after 10 minutes.
  power.sleep.display = 10;
}
