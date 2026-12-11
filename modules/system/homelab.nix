{ config, ... }: {
    sops.secrets."wireguard/homelab-conf" = { };

    networking.wg-quick.interfaces.wg0 = {
        configFile = config.sops.secrets."wireguard/homelab-conf".path;
        autostart = false;
    };
}
