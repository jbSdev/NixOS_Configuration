{ ... }: {
    flake.nixosModules.HomeLab = { config, ... }: {
        sops.secrets."wireguard/homelab-conf" = { };

        networking.wg-quick.interfaces.wg0 = {
            configFile = config.sops.secrets."wireguard/homelab-conf".path;
            autostart = false;
        };

        # wg-quick owns wg0; stop NetworkManager from creating/grabbing it
        networking.networkmanager.unmanaged = [ "wg0" ];
    };
}
