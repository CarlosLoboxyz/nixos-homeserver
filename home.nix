{ pkgs, ... }:
{
	home.stateVersion = "25.05";
	programs.plasma = {
		enable = true;
		powerdevil = {
			AC.autoSuspend.action = "nothing";
			AC.autoSuspend.idleTimeout = null;
			AC.dimDisplay.enable = false;
			AC.turnOffDisplay.idleTimeout = "never";
			AC.turnOffDisplay.idleTimeoutWhenLocked = null;
			AC.powerProfile = "performance";
		};
		workspace = {
			splashScreen.theme = "None";
		};
		kscreenlocker = {
			autoLock = false;
		};
	};
}
