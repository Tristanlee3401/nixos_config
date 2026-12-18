# The terminal, and tools that preview images, PDFs and office files
# inside it.
{
  pkgs,
  username,
  ...
}:

{
  users.users.${username}.packages = with pkgs; [
    chafa
    foot
    libgsf
    poppler-utils
    ueberzugpp
    viu
    w3m
  ];
}
