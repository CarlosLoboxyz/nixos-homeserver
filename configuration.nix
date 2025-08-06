{ config, pkgs, ... }:

{
	imports = [ 
		# Include the results of the hardware scan.
		./hardware-configuration.nix
	];


  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [
  	"drm.edid_firmware=HDMI-A-1:edid/daewoo-monitor.bin"
	"video=HDMI-A-1:e"
  ];
  hardware.firmware = [
  	(
		pkgs.runCommandNoCC "daewoo-monitor.bin" { compressFirmware = false; } ''
			mkdir -p $out/lib/firmware/edid
			cp ${./daewoo-monitor.bin} $out/lib/firmware/edid/daewoo-monitor.bin
		''
	)
  ];

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "perkeo"; # Define your hostname.

  # Enable networking
  networking.networkmanager.enable = true;

  hardware.graphics = {
  	enable = true;
  };

  services.xserver.videoDrivers = ["nvidia"];

  # run vms
  programs.virt-manager.enable = true;
  virtualisation.libvirtd = {
  	enable = true;
	qemu = {
		package = pkgs.qemu_kvm;
		runAsRoot = true;
		ovmf = {
			enable = true;
			packages = [(pkgs.OVMF.override {
				secureBoot = true;
				tpmSupport = true;
			}).fd];
		};
	};
  };
  # run vms on a browser
  services.networking.websockify = {
  	enable = true;
	sslCert = "/https-cert.pem";
	sslKey = "/https-key.pem";
	portMap = {
		"5959" = 5900;
	};
  };

  services.nginx = {
  	enable = true;
	virtualHosts."mydomain.tld" = {
		forceSSL = true;
		root = "/var/www/";
		locations."/spice/" = {
			index = "index.html index.htm";
		};
		locations."/websockify/" = {
			proxyWebsockets = true;
			proxyPass = "https://127.0.0.1:5959";
			extraConfig = ''
				proxy_read_timeout 61s;
				proxy_buffering off;
			'';
		};
		sslCertificate = "/https-cert.pem";
		sslCertificateKey = "/https-key.pem";
		listen = [ { addr = "*"; port = 45000; ssl = true; } ];
	};
  };

  hardware.nvidia = {
	modesetting.enable = true;
	powerManagement.enable = true;
	powerManagement.finegrained = false;
	open = false;
	nvidiaSettings = true;
	package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Set your time zone.
  time.timeZone = "America/Caracas";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_VE.UTF-8";
    LC_IDENTIFICATION = "es_VE.UTF-8";
    LC_MEASUREMENT = "es_VE.UTF-8";
    LC_MONETARY = "es_VE.UTF-8";
    LC_NAME = "es_VE.UTF-8";
    LC_NUMERIC = "es_VE.UTF-8";
    LC_PAPER = "es_VE.UTF-8";
    LC_TELEPHONE = "es_VE.UTF-8";
    LC_TIME = "es_VE.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  hardware.i2c.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.carlos = {
    isNormalUser = true;
    description = "carlos";
    extraGroups = [ "networkmanager" "wheel" "i2c" "copyparty" ];
    packages = with pkgs; [];
  };

  # Enable automatic login for the user.
  services.getty.autologinUser = "carlos";

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
	environment = {
		variables = {
			EDITOR = "nvim";
			VISUAL = "nvim";
		};
  };

  services.hardware.openrgb.enable = true;

  programs.neovim = {
  	enable = true;
	defaultEditor = true;
	viAlias = true;
	vimAlias = true;
	configure = {
		customRC = ''
			set number
			colorscheme vim
		'';
	};
  };

  environment.systemPackages = with pkgs; [
	  usbutils
	  i2c-tools
	  openrgb
	  git
	  wget
	  htop
	  tmux
	  zip
	  unzip
	  unrar
	  read-edid
	  nvtopPackages.nvidia
	  libva-utils
	  picard # musicbrainz (music-tag editor)
  ];

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Docker
  virtualisation.docker.enable = true;
  virtualisation.docker.enableOnBoot = true;

  services = {
	  desktopManager.plasma6.enable = true;
	  displayManager.sddm.enable = true;
	  displayManager.autoLogin = {
	  	enable = true;
		user = "carlos";
	  };
	  displayManager.sddm.wayland.enable = true;
  };

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
  	plasma-browser-integration
  ];

  # Tailscale
  services.tailscale.enable = true;

  # Cgit
	#  services.cgit = {
	#  	enable = true;
	# subDirectory = "/srv/git";
	#  };

  # Gaming Streaming
  services.sunshine = {
  	enable = true;
	autoStart = true;
	capSysAdmin = true;
	openFirewall = true;
  };

  # Navidrome
  services.navidrome = {
  	enable = true;
	user = "carlos";
	openFirewall = true;
	settings = {
		Address = "0.0.0.0";
		MusicFolder = "/srv/copyparty/music";
		Scanner.PurgeMissing = "always";
	};
  };

  # Steam
  programs.steam = {
  	enable = true;
  };

  programs.firefox.enable = true;

  # Copyparty
  services.copyparty.package = pkgs.copyparty.override { withFTPS = true; };
  services.copyparty = {
  	enable = true;
	settings = {
		i = "0.0.0.0";
		p = [ 3210 3211 3923 ];
		no-reload = true;
		ignored-flag = false;
		ftp = 3921;
		ftps = 3990;
		ftp-pr = "12000-13000";
	};
	accounts = {
		yohanna = {
			passwordFile = "/home/carlos/copyparty/yohanna_password";
		};
		carlos = {
			passwordFile = "/home/carlos/copyparty/carlos_password";
		};
	};
	volumes = {
		"/" = {
			path = "/srv/copyparty";
			access = {
				A = [ "carlos" ];
				r = [ "yohanna" ];
			};
			flags = {
				fk = 4;
				scan = 60;
				e2d = true;
				d2t = true;
				chmod_d = 770;
				chmod_f = 770;
				nohash ="\.iso$";
			};
		};
	};
	openFilesLimit = 8192;
  };

  networking.firewall = {
  	enable = true;
	allowedTCPPortRanges = [
		{ 
			from = 12000;
			to = 13000;
		}
	];
	allowedTCPPorts = [ 
		3921 
		3923 
		3945 
		3990 
		12000 
		4533
		config.services.copyparty.settings.ftp
		config.services.copyparty.settings.ftps
	];
	allowedUDPPorts = [ 69 1900 3969 5353 ];

  };

  # Automatic garbage collection
  nix.gc = {
  	automatic = true;
		dates = "weekly"; options = "--delete-older-than 7d";
  };

  nix.optimise.automatic = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?

}
