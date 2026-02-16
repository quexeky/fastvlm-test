{
  description = "A Python development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };
      in
      {
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            # Common Tools
            git
            nixfmt-rfc-style # For formatting Nix files

            # Project-Specific Packages
            python313
            # Tools for Python development
            mypy
            ruff
            uv
            stdenv.cc.cc.lib
            libgcc
            gcc
            poppler
            poppler-utils
            libGL
            glib
            cmake
            pkg-config
            sentencepiece
            protobuf
          ];
          shellHook = ''
            export CUDA_PATH=${pkgs.cudaPackages.cudatoolkit}
            export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath [ 
              pkgs.sentencepiece
              pkgs.glib
              pkgs.stdenv.cc.cc.lib 
              pkgs.cudaPackages.cuda_nvrtc 
              pkgs.cudaPackages.cuda_cudart 
              pkgs.cudaPackages.libcublas
              pkgs.libGL
            ]}:/run/opengl-driver/lib:/run/opengl-driver-32/lib:$LD_LIBRARY_PATH"
            export EXTRA_CCFLAGS="-I/usr/include"
            echo "Nix Python development environment loaded."
            if [ ! -d ".venv" ]; then
              echo "Creating virtual environment..."
              uv venv
            fi
            source .venv/bin/activate
          '';
        };
      }
    );
}
