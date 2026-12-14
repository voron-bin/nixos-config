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
      };
      extraConfig = builtins.readFile (pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/arkenfox/user.js/master/user.js";
        sha256 = "sha256-5KszxpFImRdc9wNeDlei1/CKyIfY+VfxGZ5+Sbvn4z4=";
      });
      userChrome = builtins.readFile ./userChrome.css;
    };
  };
}
