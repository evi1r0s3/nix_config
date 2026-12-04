{ pkgs, config, ... }:
let
  # ashell / CLI：连接、断开、重启、强制重连、查看对等节点
  netbirdCtl = pkgs.writeShellApplication {
    name = "netbird-ctl";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.jq
      pkgs.tofi
      pkgs.libnotify
      pkgs.systemd
      pkgs.unstable.netbird
    ];
    text = builtins.readFile ../home-manager/hyprland/ashell/scripts/netbird-ctl.sh;
  };
in
{
  sops.secrets = {
    "netbird/peer_key" = { };
  };

  sops.templates."netbird-peer-key" = {
    content = ''${config.sops.placeholder."netbird/peer_key"}'';
  };

  environment.systemPackages = [ netbirdCtl ];

  services.netbird = {
    enable = true;
    package = pkgs.unstable.netbird;
  };

  systemd.services.netbird-autoconnect = {
    description = "Automatic connection to Netbird";
    after = [ "network-pre.target" "netbird.service" ];
    wants = [ "network-pre.target" "netbird.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig.Type = "oneshot";
    script = with pkgs.unstable; ''
      # wait for netbird to settle
      sleep 2

      # check if we are already authenticated to netbird
      set +e
      ${netbird}/bin/netbird status | grep -e LoginFailed
      if [ $? -gt 0 ]; then # if so, then do nothing
        exit 0
      fi
      set -e

      # otherwise authenticate with netbird
      ${netbird}/bin/netbird up -k "$(cat ${config.sops.templates."netbird-peer-key".path})"
    '';
  };
}
