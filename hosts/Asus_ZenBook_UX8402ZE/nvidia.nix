# =============================================================================
# NVIDIA + Intel 双显卡（PRIME）配置
#
# 背景：
#   笔记本同时有 Intel 核显与 NVIDIA 独显。NixOS 上 PRIME 的 sync / offload
#   不能同时启用，因此用「默认配置 = sync」+「specialisation.offload = offload」
#   两套系统配置，运行时用 nvidia-prime-mode 在两套之间切换。
#
# 日常切换（不必每次 nixos-rebuild）：
#   1. nvidia-prime-mode menu|sync|offload
#      → 对已生成的 profile 执行 switch-to-configuration（切换系统配置）
#   2. 重启
#      → 内核/驱动按新 PRIME 模式加载后才真正生效
#
# 何时需要 rebuild：
#   - 第一次生成 offload specialisation
#   - 改了本文件或相关驱动选项之后
# =============================================================================
{ config, lib, pkgs, user-name, ... }:
let
  # lspci 查到的 PCI Bus ID（十进制形式 PCI:总线:设备:功能）
  # 换机器或改硬件后务必重新核对，否则 PRIME 会配错显卡。
  bus = {
    nvidiaBusId = "PCI:01:0:0";
    intelBusId = "PCI:00:02:0";
  };

  # ---------------------------------------------------------------------------
  # 特权切换助手（仅允许这两条路径，供 sudoers NOPASSWD 引用）
  # 路径挂在 /nix/var/nix/profiles/system 下，随当前系统 profile 更新，
  # 不把整段 switch 逻辑直接给用户脚本，缩小提权面。
  # ---------------------------------------------------------------------------
  primeSwitch = pkgs.writeShellApplication {
    name = "nvidia-prime-mode-switch";
    text = ''
      set -euo pipefail
      mode="''${1:-}"
      base="/nix/var/nix/profiles/system"
      case "$mode" in
        # 回到「基础系统」= 本文件默认的 PRIME sync
        sync)
          exec "$base/bin/switch-to-configuration" switch
          ;;
        # 进入名为 offload 的 specialisation
        offload)
          exec "$base/specialisation/offload/bin/switch-to-configuration" switch
          ;;
        *)
          echo "usage: nvidia-prime-mode-switch sync|offload" >&2
          exit 1
          ;;
      esac
    '';
  };

  # 用户侧命令：菜单 / 状态 / 通知；内部 sudo 调用上面的 primeSwitch
  # 脚本正文在 ashell/scripts（与栏上菜单同源），构建时把 @switch@ 换成助手路径
  primeMode = pkgs.writeShellApplication {
    name = "nvidia-prime-mode";
    runtimeInputs = with pkgs; [
      coreutils
      libnotify
      tofi
      systemd
      sudo
    ];
    text = lib.replaceStrings [ "@switch@" ] [ "${primeSwitch}/bin/nvidia-prime-mode-switch" ] (
      builtins.readFile ../../home-manager/hyprland/ashell/scripts/nvidia-prime-mode.sh
    );
  };
in
{
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # 部分游戏 / 旧应用需要 32 位 OpenGL
  };

  # ========== 默认（base）配置：PRIME sync「独显直通」==========
  # 合成与渲染主路径走 NVIDIA，独显基本常开：性能和外接屏更稳，耗电高。
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true; # Wayland / 现代显示栈需要
    # 休眠唤醒时尽量保全显存，减少花屏；与 PRIME 模式选择无关
    powerManagement.enable = true;
    # 细粒度关机 GPU 主要配合 offload；sync 下保持 false
    powerManagement.finegrained = false;
    # Turing 及更新架构可用开源内核模块；用户态驱动仍是专有
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    prime = bus // {
      sync.enable = true;
    };
  };

  boot.kernelParams = [
    "nvidia_drm.fbdev=1"
    "nvidia-drm.modeset=1"
  ];
  # sync 配置下尽早装入 nvidia，减少部分切换/启动黑屏问题
  # （曾尝试 module_blacklist=i915 应急，会导致无法正常进图形界面，故不用）
  boot.initrd.kernelModules = [ "nvidia" ];
  boot.extraModulePackages = [ config.boot.kernelPackages.nvidia_x11 ];

  # ========== specialisation：PRIME offload「核显为主」==========
  # 与 sync 互斥：这里强制关掉 sync，打开 offload。
  # 激活后默认用核显；需要独显时：nvidia-offload <命令>
  specialisation.offload.configuration = {
    system.nixos.tags = [ "nvidia-offload" ]; # 世代列表里更好辨认
    # offload 需要 modesetting（iGPU）+ nvidia；仅 nvidia 时 X/显示可能一直占着独显
    services.xserver.videoDrivers = lib.mkForce [
      "modesetting"
      "nvidia"
    ];
    hardware.nvidia = {
      # offload 下允许更积极的独显断电（仍偏实验性，但符合续航目标）
      powerManagement.finegrained = lib.mkForce true;
      prime = {
        sync.enable = lib.mkForce false;
        offload.enable = true;
        offload.enableOffloadCmd = true; # 提供 nvidia-offload 包装脚本
        inherit (bus) nvidiaBusId intelBusId;
      };
    };
    # 续航向：不要在 initrd 里强行拉起 nvidia
    boot.initrd.kernelModules = lib.mkForce [ ];
  };

  environment.systemPackages = [ primeMode ];

  # 仅对「切换助手」免密 sudo；菜单与通知仍以普通用户运行
  security.sudo.extraRules = [
    {
      users = [ user-name ];
      commands = [
        {
          command = "${primeSwitch}/bin/nvidia-prime-mode-switch";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
