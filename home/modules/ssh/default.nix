{ config, lib, ... }:
{
  sops.secrets = {
    "ssh/github-johron" = {
      path = "${config.home.homeDirectory}/.ssh/keys/github-johron";
      mode = "0600";
    };
    "ssh/codeberg-johron" = {
      path = "${config.home.homeDirectory}/.ssh/keys/codeberg-johron";
      mode = "0600";
    };
    "ssh/ntnu-github-johanhr" = {
      path = "${config.home.homeDirectory}/.ssh/keys/ntnu-github-johanhr";
      mode = "0600";
    };
    "ssh/forgejo-johron" = {
      path = "${config.home.homeDirectory}/.ssh/keys/forgejo-johron";
      mode = "0600";
    };

    "ssh/moholt-janitor" = {
      path = "${config.home.homeDirectory}/.ssh/keys/moholt-janitor";
      mode = "0600";
    };

    "moholt/public_ip" = { };
  };

  sops.templates."ssh-moholt-pub" = {
    mode = "0600";
    content = ''
      Host moholt-pub ${config.sops.placeholder."moholt/public_ip"}
        HostName ${config.sops.placeholder."moholt/public_ip"}
        User janitor
        Port 5959
        IdentityFile ${config.sops.secrets."ssh/moholt-janitor".path}
        IdentitiesOnly yes
    '';
  };

  programs.ssh = {
    enable = true;

    includes = [
      config.sops.templates."ssh-moholt-pub".path
    ];

    enableDefaultConfig = false;

    settings = {
      "*" = {
        IdentitiesOnly = "yes";
      };

      "github.com" = {
        HostName = "github.com";
        User = "johron";
        IdentityFile = config.sops.secrets."ssh/github-johron".path;
        IdentitiesOnly = true;
      };

      "codeberg.org" = {
        Hostname = "codeberg.org";
        User = "git";
        IdentityFile = config.sops.secrets."ssh/codeberg-johron".path;
        IdentitiesOnly = true;
      };

      "git.ntnu.no" = {
        Hostname = "git.ntnu.no";
        User = "git";
        IdentityFile = config.sops.secrets."ssh/ntnu-github-johanhr".path;
        IdentitiesOnly = true;
      };

      "git.johron.no" = {
        HostName = "git.johron.no";
        User = "git";
        Port = 2244;
        IdentityFile = config.sops.secrets."ssh/forgejo-johron".path;
        IdentitiesOnly = true;
      };

      "moholt" = {
        HostName = "192.168.0.150";
        User = "janitor";
        Port = 22;
        IdentityFile = config.sops.secrets."ssh/moholt-janitor".path;
        IdentitiesOnly = true;
      };
    };
  };

  home.activation.ensureSshDirectories = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "${config.home.homeDirectory}/.ssh/keys"
    chmod 700 "${config.home.homeDirectory}/.ssh"
    chmod 700 "${config.home.homeDirectory}/.ssh/keys"
  '';

  home.file = {
    ".ssh/keys/github-johron.pub".text = ''
      ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN+qZbeUx9eFm/ZAeABAJP276dN1yRw4uLZIkSB4sNfa johanhrong@icloud.com
    '';
    ".ssh/keys/codeberg-johron.pub".text = ''
      ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICtrY2ArMsPo0PUj35EbnF4S28kOfYr5+3MRtDULFeCJ johron@straume
    '';
    ".ssh/keys/ntnu-github-johanhr.pub".text = ''
      ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPebyNcvVBwSauBHyLlrC43jBIfrdzzxGkmj5p1h1NAb johanhr@stud.ntnu.no
    '';
    ".ssh/keys/forgejo-johron.pub".text = ''
      ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICC3ti/G1y+Zh2uVKkSEJrYgxsQWyLUSZDEyf71bG8ps johanhrong@icloud.com
    '';
    ".ssh/keys/moholt-janitor.pub".text = ''
      ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIAeqt18TNlmeqMAPP+Pkb5EGpU9D1RBcyV71/NNI3HQ johron@ideapad
    '';
  };
}
