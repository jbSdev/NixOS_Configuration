{ self, inputs, ... }: {

	flake.nixosModules.nixSecurity = { config, pkgs, ... }: {

        imports = [ inputs.sops-nix.nixosModules.sops ];
	
		# SSH
		# services.openssh.enable = true;
		services.openssh = {
			enable = true;
            openFirewall = false;
		# 	ports = [ 12023 ];
		# 	settings = {
		# 		PasswordAuthentication = true;
		# 		AllowUsers = [ "jb" ];
		# 	};
		};
        networking.firewall.interfaces.virbr0.allowedTCPPorts = [ 22 ];

		# GPG
		services.pcscd.enable = true;
		programs.gnupg.agent = {
			enable = true;
			pinentryPackage = pkgs.pinentry-gnome3;
			enableSSHSupport = true;
		};

        sops = {
            defaultSopsFile = ../../../secrets.yaml;
            defaultSopsFormat = "yaml";
            age.keyFile = "/home/jb/.config/sops/age/keys.txt";

        };

        environment.systemPackages = with pkgs; [
            sops
            age
            cryptsetup
        ];

        security.pam.services.hyprlock = {};

	};

}
