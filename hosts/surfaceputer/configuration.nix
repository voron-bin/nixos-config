{ pkgs, stateVersion, hostname, ... }:

{
	# import configurations and other nix files
	imports = [
		./hardware-configuration.nix
		./local-packages.nix
		../../modules
	];

	boot.initrd.kernelModules = [ "pinctrl_icelake" "surface_aggregator" "surface_aggregator_registry" "surface_aggregator_hub" "surface_hid_core" "surface_hid" "intel_lpss" "intel_lpss_pci" "8250_dw" ];

	boot.kernelParams = [ "reboot=pci" "mem_sleep_default=s2idle" ];

	services.xserver.videoDrivers = [ "nvidia" ];

	# import packages from the stated file
	environment.systemPackages = [ pkgs.home-manager pkgs.surface-control ];

	# grab the hostname from the file
	networking.hostName = hostname;

	system.stateVersion = stateVersion;

	nixpkgs.config.allowUnfree = true;

	hardware.nvidia.open = true;

	hardware.nvidia.prime.offload.enable = true;

	hardware.nvidia.prime.offload.enableOffloadCmd = true;
	
	# add before building
	hardware.nvidia.prime.intelBusId = "PCI:0:2:0";

	hardware.nvidia.prime.nvidiaBusId = "PCI:2:0:0";

	hardware.nvidia.powerManagement.enable = true;

	hardware.nvidia.powerManagement.finegrained = true;

	services.fwupd.enable = true;

	services.throttled.enable = false;

	# may not be needed

	#systemd.services.rapl-mmio-pl1 = {
	  
	#	description = "Set MMIO package power limit (PL1) based on AC state";
	#	serviceConfig.Type = "oneshot";
	#		script = ''
	#		f=/sys/class/powercap/intel-rapl-mmio:0/constraint_0_power_limit_uw
	#		if [ "$(cat /sys/class/power_supply/AC*/online 2>/dev/null | head -n1)" = "1" ]; then
	#			echo 25000000 > "$f"   # plugged in: 25 W
	#		else
	#			echo 15000000 > "$f"   # battery: 15 W
	#		fi

	#		'';
	#};

	#systemd.timers.rapl-mmio-pl1 = {
	#	wantedBy = [ "timers.target" ];
	#	timerConfig = {
	#	OnBootSec = "30s";
	#	OnUnitActiveSec = "1min";
	#	};
	#};	

	services.thermald.enable = false;

	services.upower.enable = true;

	services.tlp = {
		enable = true;
		pd.enable = true;
		settings = {
			CPU_SCALING_GOVERNOR_ON_AC = "performance";
			CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

			CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
			CPU_ENERGY_PERF_POLICY_ON_AC = "performance";

			CPU_MIN_PERF_ON_AC = 0;
			CPU_MAX_PERF_ON_AC = 100;

			CPU_MIN_PERF_ON_BAT = 0;
			CPU_MAX_PERF_ON_BAT = 50;

			# Optional helps save long term battery health
			# START_CHARGE_THRESH_BAT0 = 60; # 40 and below it starts to charge
			# STOP_CHARGE_THRESH_BAT0 = 80;  # 80 and above it stops charging
		};
	};

}
