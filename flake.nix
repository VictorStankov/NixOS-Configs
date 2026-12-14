{
  description = "A simple NixOS flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.05";

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    awsvpnclient = {
      url = "github:VictorStankov/aws_vpn_client_flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    notion-calendar = {
      url = "github:VictorStankov/notion_calendar_flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # Every .nix file under ./modules is a flake-parts module; paths containing
  # a `_` segment (e.g. _hardware-configuration.nix) are skipped by import-tree.
  outputs = inputs: inputs.flake-parts.lib.mkFlake {inherit inputs;} (inputs.import-tree ./modules);
}
