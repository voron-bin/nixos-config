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
	# >>> CLAUDE ADDED (2026-12-13): Iosevka (mono) for the monospace default >>>
	pkgs.iosevka-bin
	# <<< END CLAUDE ADDED <<<
	];

# >>> CLAUDE ADDED (2026-12-13): Iosevka Etoile as the default face >>>
# Apps that set no font of their own (GTK/Qt dialogs, web pages without
# fonts, etc.) get Iosevka Etoile. Anything that names PxPlus IBM VGA 8x14
# directly (kitty, quickshell, hyprlock, Firefox chrome) keeps the pixel font.   (claude 2026-12-14: rofi/mako gone)
# Emoji defaults are left as they were.
# (claude 2026-12-13, Boris: Iosevka everywhere outside direct UI) monospace
# now defaults to Iosevka too; it was left at the system default before.
fonts.fontconfig.defaultFonts = {
	serif     = [ "Iosevka Etoile" ];
	sansSerif = [ "Iosevka Etoile" ];
	monospace = [ "Iosevka" ];
};
# <<< END CLAUDE ADDED <<<
}
