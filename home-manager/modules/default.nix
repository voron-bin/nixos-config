{
  imports = [
    ./quickshell/quickshell.nix
    ./git.nix
    ./btop/btop.nix
    ./hyprland
    ./fastfetch.nix
    ./kitty.nix
    ./nvim/nvim.nix
    ./rofi/rofi.nix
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
