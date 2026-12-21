# Every feature module, for a full desktop. A minimal host imports only
# the modules it needs instead (see vmtest).
{
  state_version,
  ...
}:

{
  imports = [
    ./audio.nix
    ./backup.nix
    ./base.nix
    ./bluetooth.nix
    ./browsers.nix
    ./development.nix
    ./documents.nix
    ./input_method.nix
    ./mail.nix
    ./media.nix
    ./network_analysis.nix
    ./networking.nix
    ./nix.nix
    ./obs.nix
    ./passwords.nix
    ./screencast.nix
    ./secrets.nix
    ./ssh.nix
    ./swap.nix
    ./sway.nix
    ./sync.nix
    ./terminal.nix
    ./virtualisation.nix
  ];

  system.stateVersion = state_version;
}
