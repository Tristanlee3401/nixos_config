# Sound through PipeWire, with Pulseaudio and ALSA clients routed into it.
{
  username,
  ...
}:

{
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa = {
      enable = true;
    };
  };

  # Lets PipeWire run at realtime priority, so audio does not crackle.
  security.rtkit.enable = true;

  users.users.${username}.extraGroups = [ "audio" ];
}
