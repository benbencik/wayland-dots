{
  config,
  pkgs,
  lib,
  ...
}:

let
  version = "2026.11.3";

  polkitPolicy = pkgs.writeText "com.nymvpn.vpnd.unix-access.policy" ''
    <?xml version="1.0" encoding="UTF-8"?>
    <policyconfig>
      <action id="com.nymvpn.vpnd.unix-access">
        <description>Connect via unix socket</description>
        <message>Authentication is required to connect to the daemon</message>

        <defaults>
          <allow_any>auth_admin</allow_any>
          <allow_inactive>auth_admin</allow_inactive>
          <allow_active>auth_self</allow_active>
        </defaults>
      </action>
    </policyconfig>
  '';

  nym-vpnd = pkgs.stdenv.mkDerivation {
    pname = "nym-vpnd";
    inherit version;

    src = pkgs.fetchurl {
      url = "https://github.com/nymtech/nym-vpn-client/releases/download/nym-vpn-v${version}/nym-vpn-core-v${version}_linux_x86_64.tar.gz";
      sha256 = "017g7sf4vhilg2m7pqf4i2017sgvgk962jhpjvgl8n6f3ikxkn9j";
    };

    nativeBuildInputs = [ pkgs.autoPatchelfHook ];
    buildInputs = [
      pkgs.libmnl
      pkgs.libnftnl
      pkgs.dbus
      pkgs.stdenv.cc.cc.lib
    ];

    sourceRoot = ".";

    installPhase = ''
      mkdir -p $out/bin
      install -m755 nym-vpn-core-v${version}_linux_x86_64/nym-vpnd $out/bin/nym-vpnd
      install -m755 nym-vpn-core-v${version}_linux_x86_64/nym-vpnc $out/bin/nym-vpnc
      install -m755 nym-vpn-core-v${version}_linux_x86_64/nym-socks5-proxy $out/bin/nym-socks5-proxy

      mkdir -p $out/share/polkit-1/actions
      cp ${polkitPolicy} $out/share/polkit-1/actions/com.nymvpn.vpnd.unix-access.policy
    '';
  };
in
{
  environment.systemPackages = [ nym-vpnd ];

  # Polkit configuration for passwordless CLI connections
  security.polkit.enable = true;
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "com.nymvpn.vpnd.unix-access" && subject.isInGroup("wheel")) {
        return polkit.Result.YES;
      }
    });
  '';

  # Switch NixOS to nftables so it doesn't fight NymVPN's kill-switch
  networking.nftables.enable = true;
  networking.firewall = {
    trustedInterfaces = [
      "tun0"
      "tun1"
      "nym0"
    ];
    allowedUDPPortRanges = [
      {
        from = 51820;
        to = 51830;
      }
    ];
    # Prevent WireGuard packets from being dropped by strict routing checks
    checkReversePath = false;
  };

  systemd.services.nym-vpnd = {
    description = "NymVPN daemon";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];

    # Only provide the exact network utilities the daemon actually uses
    path = with pkgs; [
      iproute2
      nftables
      openresolv
    ];

    serviceConfig = {
      ExecStart = "${nym-vpnd}/bin/nym-vpnd";
      Restart = "on-failure";

      # Hardening — daemon still runs as root (needs it for routes/tun/nftables)
      # but these limit what root access can touch.
      NoNewPrivileges = true;
      ProtectSystem = "strict"; # read-only /usr, /boot, /etc
      ProtectHome = true; # no access to /home
      PrivateTmp = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;
      RestrictSUIDSGID = true;
      LockPersonality = true;

      # It needs to write config/state and manage network — allow just that
      ReadWritePaths = [ "/etc/resolv.conf" ]; # only if it edits DNS directly
      StateDirectory = "nym-vpnd"; # gives /var/lib/nym-vpnd, adjust if daemon expects a specific path
    };
  };
}
