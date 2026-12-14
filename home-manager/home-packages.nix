 { pkgs, ... }: {
	nixpkgs.config.allowUnfree = true;

	home.packages = with pkgs; [
		# sort packages in categories to make it easy to find
		# here are all the packages that should be shared across systems
		# ============================================================
		# SYSTEM KERNEL & FIRMWARE (Handled by boot.kernelPackages)
		# ============================================================
		linux-firmware        # Essential for hardware support
		# Note: 'linux' is handled via boot.kernelPackages = pkgs.linuxPackages_zen;
		# Note: 'linux-headers' are auto-generated when installing the kernel

		# ============================================================
		# GRAPHICS & DISPLAY (HYPRLAND ECOSYSTEM)
		# ============================================================
		hyprland
		hyprlock
		hyprpicker
		hyprpolkitagent       # Required for Polkit dialogs in Hyprland
		hyprshot
		kitty
		starship
		zsh
		awww
		satty

		# ============================================================
		# BROWSERS & WEB APPLICATIONS
		# ============================================================
		freetube
		ungoogled-chromium	# for things that need chrome
		protonmail-desktop

		# ============================================================
		# OFFICE & PRODUCTIVITY
		# ============================================================
		libreoffice
		inkscape
		librecad
		nextcloud-client
		discord

		# ============================================================
		# MEDIA & AUDIO/VIDEO
		# ============================================================
		vlc
		spotify               # Use 'spotify' from nixpkgs (unstable) or flatpak
		pipewire
		wireplumber
		alsa-utils            # Low-level ALSA tools
		feishin
		# steam			# for best functionality, steam should be added per-device in the local-packages.nix file

		# ============================================================
		# TERMINAL & CLI TOOLS
		# ============================================================
		btop                  # System monitor
		fastfetch
		ranger
		man-db                # Manual pages
		# CLAUDE REMOVED (2026-12-14): ashell is gone. claude: was  inotify-tools         # For ashell triggers
		rsync
		stress
		git                   # Version control
		# python3               # Comes packaged with jupyter	
		tmux
		#	bsdgames		# terminal games

		# ============================================================
		# NETWORKING & SECURITY
		# ============================================================
		networkmanager
		fwupd
		nmap

		# ============================================================
		# HARDWARE SUPPORT
		# ============================================================
		android-tools         # ADB/Fastboot
		brightnessctl
		rocmPackages.rocm-smi          # AMD GPU monitoring
		smartmontools
		
		# ============================================================
		# PRINTING
		# ============================================================
		cups
		cups-pdf-to-pdf
		gutenprint
		
		# ============================================================
		# FILE MANAGEMENT & UTILITIES
		# ============================================================
		gvfs                  # Includes gphoto2, mtp, smb backends
		# nautilus
		p7zip                 # Nix package name for 7zip
		unzip
		zip
		ntfs3g
		exfatprogs

		# ============================================================
		# SESSION & UI
		# ============================================================
		greetd
		tuigreet              # The package name is usually part of greetd-tuigreet
			
		# ============================================================
		# PDF & DOCUMENTS
		# ============================================================
		zathura
		zathuraPkgs.zathura_pdf_mupdf

		# ============================================================
		# MISC / DEVELOPMENT
		# ============================================================
		texliveFull		# Full TeX Live suite (replaces multiple texlive-* packages)
		# java21-openjfx        # Java with FX
		# jdk17                 # Eclipse Temurin JDK 17
		# jdk21                 # OpenJDK 21
		# tk                    # Tcl/Tk
		# unrar                 # RAR extraction
		# wget                  # Standard download tool
		# curl                  # HTTP tool
		# pipx
		pandoc
		
	];
}
