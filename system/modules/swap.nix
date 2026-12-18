# Swap file; hibernation (see toggle-idle.sh) also writes RAM into it.
{
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      #MiB. Must be at least the size of RAM for hibernation to fit.
      size = 15 * 1024;
    }
  ];
}
