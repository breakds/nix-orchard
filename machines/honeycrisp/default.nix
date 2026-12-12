{ config, pkgs, ... }:

# honeycrisp: Break's Mac Mini M4, freshly reset.

{
  nixpkgs.hostPlatform = "aarch64-darwin";

  networking.hostName = "honeycrisp";
  networking.computerName = "honeycrisp";

  system.primaryUser = "breakds";
  services.openssh.enable = true;
  users.users.breakds.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPQiX/uluuaDHRL6QN3t2b2WjhXiSntwKC41f47pQ1yd breakds@malenia"
  ];

  home-manager.users.${config.system.primaryUser} = { config, lib, ... }: {
    services.syncthing.settings.folders.workspace.path =
      lib.mkForce "${config.home.homeDirectory}/workspace";
  };

  environment.systemPackages = [ pkgs.localsend ];

  homebrew.casks = [ "orcaslicer" ];

  # Fresh installation; keep this value when updating inputs.
  system.stateVersion = 7;
}
