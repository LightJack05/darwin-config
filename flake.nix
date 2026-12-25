{
    description = "nix-darwin system configuration for my Macs";

    inputs = {
        # User-level config: the macOS home-manager profiles.
        # TODO: switch to the main branch once the macOS profiles are merged.
        dotfiles.url = "github:LightJack05/dotfiles/macos-desktop";

        # Same nixpkgs and home-manager as the dotfiles, so system and user
        # level are always built from one package set.
        nixpkgs.follows = "dotfiles/nixpkgs";
        home-manager.follows = "dotfiles/home-manager";

        # nix-darwin's branch must match the nixpkgs release (master <->
        # nixpkgs-unstable); `nix flake update` keeps both on the latest.
        nix-darwin = {
            url = "github:nix-darwin/nix-darwin/master";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };

    outputs =
        {
            dotfiles,
            home-manager,
            nix-darwin,
            ...
        }:
        let
            system = "aarch64-darwin";

            # The user whose account the home-manager profile is applied to,
            # taken from the environment (needs --impure). darwin-rebuild runs
            # under sudo, so that is SUDO_USER.
            user =
                let
                    sudoUser = builtins.getEnv "SUDO_USER";
                in
                if sudoUser != "" then sudoUser else builtins.getEnv "USER";

            mkDarwinConfig =
                homeProfile:
                nix-darwin.lib.darwinSystem {
                    specialArgs = { inherit user; };
                    modules = [
                        ./configuration.nix
                        home-manager.darwinModules.home-manager
                        { home-manager.users.${user} = homeProfile; }
                    ];
                };
        in
        {
            # Stock macOS window manager, Linux-style keyboard, apps.
            darwinConfigurations.macos = mkDarwinConfig dotfiles.homeModules.macos;
            # Plus AeroSpace, SketchyBar, Raycast and Shottr.
            darwinConfigurations.macos-desktop = mkDarwinConfig dotfiles.homeModules.macos-desktop;

            # `nix run .#darwin-rebuild` (used by apply.sh), pinned by flake.lock.
            packages.${system}.darwin-rebuild = nix-darwin.packages.${system}.darwin-rebuild;
        };
}
