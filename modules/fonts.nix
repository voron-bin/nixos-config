{ pkgs, ... }: {
fonts.packages = [
	pkgs.font-awesome          
	pkgs.terminus_font
	pkgs.terminus_font
	pkgs.nerd-fonts.jetbrains-mono  
	pkgs.ubuntu-sans
	pkgs.nerd-fonts.ubuntu
	pkgs.ultimate-oldschool-pc-font-pack
	# >>> CLAUDE ADDED (2026-12-13): Iosevka Etoile, the Voronezh serif >>>
	(pkgs.iosevka-bin.override { variant = "Etoile"; })
	# <<< END CLAUDE ADDED <<<
	];

# >>> CLAUDE ADDED (2026-12-13): Iosevka Etoile as the default face >>>
# Apps that set no font of their own (GTK/Qt dialogs, web pages without
# fonts, etc.) get Iosevka Etoile. Anything that names PxPlus IBM VGA 8x14
# directly (kitty, rofi, quickshell, hyprlock, mako) keeps the pixel font.
# Monospace and emoji defaults are left as they were.
fonts.fontconfig.defaultFonts = {
	serif     = [ "Iosevka Etoile" ];
	sansSerif = [ "Iosevka Etoile" ];
};
# <<< END CLAUDE ADDED <<<
}
