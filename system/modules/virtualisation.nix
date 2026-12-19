# Virtual machines through libvirt, managed with virt-manager or Boxes.
{
  pkgs,
  username,
  ...
}:

{
  virtualisation = {
    libvirtd.enable = true;
    # Lets USB devices be passed into a running VM.
    spiceUSBRedirection.enable = true;
  };

  programs.virt-manager.enable = true;

  users.users.${username} = {
    extraGroups = [
      "kvm"
      "libvirtd"
    ];
    packages = [ pkgs.gnome-boxes ];
  };
}
