{
	description = "my configuration with flakes";

	inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
		copyparty.url = "github:9001/copyparty";
		home-manager = {
			url = "github:nix-community/home-manager/release-25.05";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		plasma-manager = {
			url = "github:nix-community/plasma-manager";
			inputs.nixpkgs.follows = "nixpkgs";
			inputs.home-manager.follows = "home-manager";
		};
	};

	outputs = { self, nixpkgs, copyparty, home-manager, plasma-manager }@inputs: 
	let
		username = "carlos";
		system = "x86_64-linux";
	in
	{
		nixosConfigurations.perkeo = nixpkgs.lib.nixosSystem {
			system = "x86_64-linux";
			modules = [
				./configuration.nix
				copyparty.nixosModules.default
				({ pkgs, ... }: {
					nixpkgs.overlays = [ copyparty.overlays.default ];
					environment.systemPackages = [ pkgs.copyparty ];
					services.copyparty.enable = true;
				})
				home-manager.nixosModules.home-manager
				{
					home-manager.useGlobalPkgs = true;
					home-manager.useUserPackages = true;
					home-manager.sharedModules = [ plasma-manager.homeManagerModules.plasma-manager ];
					home-manager.users."${username}" = import ./home.nix;
				}
			];
		};
	};
}
