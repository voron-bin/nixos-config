{
  imports = [
    ./quickshell/quickshell.nix
    ./git.nix
    ./btop/btop.nix
    ./hyprland
    ./fastfetch.nix
    ./kitty.nix
    ./nvim/nvim.nix
    # >>> CLAUDE REMOVED (2026-12-14): rofi, replaced by the Quickshell launcher (Boris's go) >>>
    # claude: was  ./rofi/rofi.nix   (the rofi/ folder was deleted in the same commit;
    # restore with: git checkout <that commit>~1 -- home-manager/modules/rofi)
    # <<< END CLAUDE REMOVED <<<
    ./starship.nix
    ./zsh.nix
    ./cursor.nix
    ./python.nix
    ./firefox/firefox.nix
    # >>> CLAUDE ADDED (2026-12-13): desktop-wide night/paper switch >>>
    ./voronezh-theme.nix
    # <<< END CLAUDE ADDED <<<
  ];
}
