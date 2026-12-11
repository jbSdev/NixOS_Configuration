{ config, inputs, ... }:
{

    imports = [ inputs.sops-nix.homeManagerModules.sops ];

    sops.secrets."git/email" = { };
    sops.secrets."git/name" = { };
    
    programs.git = {
        enable = true;
        includes = [
            #{ path = "/run/user/1000/git-identity"; }
            { path = "${config.home.homeDirectory}/.config/git/identity"; }
        ];
        settings = {
            init.defaultBranch = "main";
            url."ssh://git@github.com/".pushInsteadOf = "https://github.com/";
            core.sshCommand = "ssh";
        };
    };

    programs.ssh = {
        enable = true;
        settings = {
            "github.com" = {
                hostname = "github.com";
                user = "git";
                identityFile = "/home/jb/.ssh/immurok-github.pub";
                identitiesOnly = true;
            };
        };
    };

    home.activation.writeGitIdentity = config.lib.dag.entryAfter [ "writeBoundary" ] ''
        mkdir -p "$HOME/.config/git"
        name_file="${config.sops.secrets."git/name".path}"
        email_file="${config.sops.secrets."git/email".path}"

        if [ -f "$name_file" ] && [ -f "$email_file" ]; then
            printf "[user]\n\tname = %s\n\temail = %s\n" \
                "$(cat $name_file)" \
                "$(cat $email_file)" \
                > "$HOME/.config/git/identity"
        fi
	'';

    programs.lazygit = {
        enable = true;
        enableZshIntegration = true;
    };

}
