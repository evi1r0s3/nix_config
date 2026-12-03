{
    description = "NixOS config";
    inputs = {
        # stable
        #nixpkgs-tsinghua.url = "git+https://mirrors.tuna.tsinghua.edu.cn/git/nixpkgs.git?ref=nixos-25.11&shallow=1";
        #nixpkgs-ustc.url = "git+https://mirrors.ustc.edu.cn/git/nixpkgs.git?ref=nixos-25.05&shallow=1";
        #nixpkgs-sjtu.url = "git+https://mirror.sjtu.edu.cn/git/nixpkgs.git?ref=nixos-25.05&shallow=1";
        nixpkgs.url = "github:Nixos/nixpkgs/nixos-26.05";
        # unstable
        #nixpkgs-unstable-tsinghua.url = "git+https://mirrors.tuna.tsinghua.edu.cn/git/nixpkgs.git?ref=nixos-unstable&shallow=1";
        #nixpkgs-unstable-ustc.url = "git+https://mirrors.ustc.edu.cn/git/nixpkgs.git?ref=nixos-unstable&shallow=1";
        #nixpkgs-unstable-sjtu.url = "git+https://mirror.sjtu.edu.cn/git/nixpkgs.git?ref=nixos-unstable&shallow=1";
        nixpkgs-unstable.url = "github:Nixos/nixpkgs/nixos-unstable";

        sops-nix = {
          url = "github:Mic92/sops-nix";
          inputs.nixpkgs.follows = "nixpkgs";
        };

        hm = {
          url = "github:nix-community/home-manager/release-26.05";
          inputs.nixpkgs.follows = "nixpkgs";
        };

        nur = {
          url = "github:nix-community/NUR";
          inputs.nixpkgs.follows = "nixpkgs-unstable";
        };
    };

    outputs = { self, nixpkgs, nixpkgs-unstable, ... }@inputs:
        let
            user-name = "evi1_f4iry";
            version = "26.05";
            arch-os = "x86_64-linux";
            # Centralized: nixpkgs.config list assignments do not merge across modules.
            insecure-pkgs = [
              "openssl-1.1.1w"
              "openclaw-2026.10.5"
              "docker-28.5.2"
              "segger-jlink-qt4-796s"
            ];
            nixpkgs-config = {
              allowUnfree = true;
              permittedInsecurePackages = insecure-pkgs;
            };
            # Single unstable evaluation, exposed as pkgs.unstable via overlay.
            pkgs-unstable = import nixpkgs-unstable {
              system = arch-os;
              config = nixpkgs-config;
            };
            nur-pkgs = import inputs.nur {
              pkgs = pkgs-unstable;
              nurpkgs = pkgs-unstable;
            };
        in {
            formatter.${arch-os} = nixpkgs.legacyPackages.${arch-os}.nixfmt;

            checks.${arch-os}.ZenNixOS =
              self.nixosConfigurations.ZenNixOS.config.system.build.toplevel;

            nixosConfigurations = {

            ZenNixOS = nixpkgs.lib.nixosSystem {
                    system = arch-os;
                    specialArgs = {
                        inherit nur-pkgs;
                        inherit user-name;
                        inherit version;
                        inherit inputs;
                    };

                    modules = [
                        {
                            nixpkgs.config = nixpkgs-config;
                            nixpkgs.overlays = [
                              (final: prev: {
                                unstable = pkgs-unstable;
                              })
                            ];
                        }

                        # sops
                        inputs.sops-nix.nixosModules.sops
                        # home-manager
                        inputs.hm.nixosModules.home-manager {
                            home-manager = {
                                useGlobalPkgs = true;
                                useUserPackages = true;
                                backupFileExtension = "backup";
                                extraSpecialArgs = {
                                        inherit nur-pkgs;
                                        inherit user-name;
                                        inherit version;
                                        inherit inputs;
                                };
                                users.${user-name} = {
                                    imports = [
                                        inputs.sops-nix.homeManagerModules.sops
                                        ./home-manager/users/${user-name}.nix
                                    ];
                                };
                            };
                        }

                        # others
                        # basic
                        ./modules/substituters.nix
                        ./hosts/Asus_ZenBook_UX8402ZE
                        ./modules/zen_kernel.nix
                        #./modules/lightdm.nix
                        #./modules/sddm.nix
                        # rules
                        ./modules/garbage_collect.nix
                        ./modules/security.nix
                        ./modules/sops.nix
                        #./modules/udev_rules.nix
                        # env
                        ./modules/zsh.nix
                        ./modules/sshd.nix
                        ./modules/fonts.nix
                        ./modules/fcitx5.nix
                        ./modules/basic_tools.nix
                        #./modules/plasma.nix
                        #./modules/dolphin.nix
                        ./modules/thunar.nix
                        ./modules/hyprland.nix
                        #./modules/tuigreet_hyprland.nix
                        # tools
                        #./modules/python.nix
                        ./modules/flatpak.nix
                        ./modules/docker.nix
                        ./modules/flipper_zero.nix
                        ./modules/offsec_SDR.nix
                        ./modules/offsec_tools.nix
                        ./modules/python.nix
                        ./modules/wireshark.nix
                        ./modules/singbox.nix
                        ./modules/netbird.nix
                        ./modules/cloudflare-warp.nix
                        ./modules/telegram.nix
                        ./modules/openclaw.nix
                        ./modules/claude-code.nix
                        #./modules/nur_basic_tools.nix
                        ./modules/wps-cn.nix
                        ./modules/wechat.nix
                        ./modules/wemeet.nix
                        ./modules/remnote.nix
                        ./modules/obsidian.nix
                        ./modules/vscode.nix
                        ./modules/cursor.nix
                        #./modules/siyuan.nix
                        #./modules/nextcloud-client.nix
                        #./modules/seafile_drive.nix
                        #./modules/opencloud.nix
                        #./modules/siyuan.nix
                        #./modules/trilium.nix
                        #./modules/emacs.nix
                        # costom tools
                    ];
            };
        };
    };
}
