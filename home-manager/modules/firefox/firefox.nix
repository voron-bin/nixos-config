{ inputs, pkgs, ... }: {
  programs.firefox = {
    enable = true;
    profiles.default = {
      isDefault = true;
      extensions.packages = with inputs.firefox-addons.packages.${pkgs.system}; [
        ublock-origin
        floccus
        proton-pass
	kagi-privacy-pass
      ];
      settings = {
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;	
	# >>> CLAUDE CHANGED (2026-12-13): follow the desktop night/paper switch >>>
	# "System theme — auto" lets userChrome.css see the desktop's dark/light
	# preference; compact density is kept with the two uidensity prefs.
	# Content override 2 = websites follow the browser too (0 forced them dark).
	# claude: was  "extensions.activeThemeID" = "firefox-compact-dark@mozilla.org";
	# claude: was  "layout.css.prefers-color-scheme.content-override" = 0;
	"extensions.activeThemeID" = "default-theme@mozilla.org";
	"browser.compactmode.show" = true;
	"browser.uidensity" = 1;
	"layout.css.prefers-color-scheme.content-override" = 2;
	# <<< END CLAUDE CHANGED <<<
	# >>> CLAUDE ADDED (2026-12-14): read light/dark from the desktop portal >>>
	# Outside Flatpak/Snap, Firefox only looks at the GTK theme for light/dark by
	# default, so it never saw the night/paper switch. 1 = always use the portal's
	# color-scheme (the same setting kitty follows).
	"widget.use-xdg-desktop-portal.settings" = 1;
	# <<< END CLAUDE ADDED <<<
      };
      extraConfig = builtins.readFile (pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/arkenfox/user.js/master/user.js";
        sha256 = "sha256-5KszxpFImRdc9wNeDlei1/CKyIfY+VfxGZ5+Sbvn4z4=";
      });
      userChrome = builtins.readFile ./userChrome.css;
    };
  };
}
