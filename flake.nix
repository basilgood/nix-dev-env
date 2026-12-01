{
  description = "development environments";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs =
    {
      self,
      devshell,
      nixpkgs,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ devshell.overlays.default ];
      };

      caEnv = [
        {
          name = "SSL_CERT_FILE";
          eval = "$HOME/.local/share/mkcert/trust-bundle.pem";
        }
        {
          name = "CURL_CA_BUNDLE";
          eval = "$HOME/.local/share/mkcert/trust-bundle.pem";
        }
        {
          name = "GIT_SSL_CAINFO";
          eval = "$HOME/.local/share/mkcert/trust-bundle.pem";
        }
        {
          name = "NIX_SSL_CERT_FILE";
          eval = "$HOME/.local/share/mkcert/trust-bundle.pem";
        }
      ];
    in
    {
      devShells.${system} = {
        default = pkgs.devshell.mkShell {
          packages = with pkgs; [
            nixfmt
            nixd
            nil
          ];
          env = [
            {
              name = "DEVSHELL_NO_MOTD";
              value = 1;
            }
          ]
          ++ caEnv;
        };
        web = pkgs.devshell.mkShell {
          packages = with pkgs; [
            nodejs_26
            typescript-language-server
            typescript
            vscode-langservers-extracted
            yaml-language-server
            helm-ls
            vtsls
            jq
            yq-go
            actionlint
            actions-languageserver
            yamllint
            dockerfmt
            libxml2
            shfmt
            shellcheck
            azure-storage-azcopy
            python3
            mkcert
            nss.tools
            pnpm
          ];
          env = [
            {
              name = "DEVSHELL_NO_MOTD";
              value = 1;
            }
            {
              name = "PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS";
              value = 1;
            }
            {
              name = "PATH";
              eval = "$PATH:node_modules/.bin";
            }
          ]
          ++ caEnv;
        };
        nvim = pkgs.devshell.mkShell {
          packages = with pkgs; [
            lua-language-server
            lua54Packages.luacheck
            tree-sitter
            stylua
            gcc
            gnumake
          ];
          env = [
            {
              name = "DEVSHELL_NO_MOTD";
              value = 1;
            }
          ]
          ++ caEnv;
        };
        rust = pkgs.devshell.mkShell {
          name = "rust";
          imports = [ "${devshell}/extra/language/rust.nix" ];
          packages = with pkgs; [ rust-analyzer ];
          env = [
            {
              name = "RUST_BACKTRACE";
              value = "1";
            }
          ]
          ++ caEnv;
        };
      };
      packages.${system} = {
        flattenc = pkgs.writeShellApplication {
          name = "autofollowc";
          text = "exec nix run github:fzakaria/nix-auto-follow -- -c flake.lock \"$@\"";
        };
        flatteni = pkgs.writeShellApplication {
          name = "autofollowi";
          text = "exec nix run github:fzakaria/nix-auto-follow -- -i flake.lock \"$@\"";
        };
      };
      checks.${system} = {
        devshell-default = self.devShells.${system}.default;
        devshell-web = self.devShells.${system}.web;
        devshell-nvim = self.devShells.${system}.nvim;
        devshell-rust = self.devShells.${system}.rust;
      };
    };
}
