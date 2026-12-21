# Writing, reading and studying: office suite, LaTeX, PDF and ebooks.
{
  pkgs,
  username,
  ...
}:

{
  users.users.${username}.packages = with pkgs; [
    anki
    calibre
    libreoffice
    pandoc
    texliveFull
    typora
    xournalpp
    zathura
  ];
}
