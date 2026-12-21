# Minimal host for testing bootstrap.sh in a VM.
{
  state_version,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/base.nix
    ../../modules/networking.nix
    ../../modules/nix.nix
    ../../modules/secrets.nix
    ../../modules/ssh.nix
  ];

  networking.hostName = "vmtest";
  system.stateVersion = state_version;
}
