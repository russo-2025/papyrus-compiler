{
  description = "A flake to build papyrus-compiler package for nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = inputs:
    let
      tag = "2026.03.15";
    in
    {
      packages = builtins.mapAttrs (system: pkgs: {
        default = pkgs.stdenv.mkDerivation {
          pname = "papyrus-compiler";
          version = tag;

          src = pkgs.fetchFromGitHub {
            owner = "russo-2025";
            repo = "papyrus-compiler";
            rev = tag;
            hash = "sha256-117aL+ng8ZLWdoSCzyh53MYaSgU3IoX3iC0/oak5H94=";
            fetchSubmodules = true;
          };

          nativeBuildInputs = with pkgs; [ vlang git ];

          buildPhase = ''
            export HOME=$TMP
            echo "Patching sys_info.v with commit hash @VMODHASH"
            sed -i "s/@VMODHASH/\"${inputs.self.rev or "unknown"}\"/" modules/papyrus/util/sys_info.v
            v -prod -g -gc none -o "bin/papyrus-compiler" compiler.v
          '';

          installPhase = ''
            mkdir -p $out/bin/
            cp ./bin/papyrus-compiler $out/bin/
          '';
        };
      }) inputs.nixpkgs.legacyPackages;
    };
}

# TODO: This message bellow should ideally be in some .md file that instructs users on how to install papyrus-compiler.  

/*
Bellow we can see an approximate example of how one would install papyrus-compiler in NixOS with flakes. Please note that this is only a reference and not a fully functioning flake.

{
  description = "Example papyrus-compiler flake.nix";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.11";
    papyrus-compiler.url = "github:russo-2025/papyrus-compiler";
  };

  outputs = { nixpkgs, papyrus-compiler, ... } @ inputs:
    let
      system = "x86_64-linux";

      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in {
      nixosConfigurations."UserName" = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs system; };
        modules = [
          #configuation.nix start
          ({ config, pkgs, inputs, ... }: {
            environment.systemPackages = with pkgs; [
              papyrus-compiler.packages.${system}.default
            ];
          };)
          #configuation.nix end
}
*/

