{ ... }:

{
  flake.modules.nixos.work-gateway =
    { secrets, ... }:
    let
      interface = "wg-work";
      port = 51820;
      subnet = "10.99.0";
      # NOTE: WSL's NAT blocks inbound UDP, so this side dials the UDM
      udmEndpoint = "192.168.11.1:${toString port}";
      # NOTE: WSL's DNS tunnel, which resolves through the Windows work VPN
      upstreamDns = "10.255.255.254";
    in
    {
      boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

      networking.wireguard.interfaces.${interface} = {
        ips = [ "${subnet}.1/24" ];
        listenPort = port;
        privateKeyFile = "/var/lib/wireguard/${interface}.key";
        generatePrivateKeyFile = true;
        peers = [
          {
            # UDM
            publicKey = secrets.wireguardServerPeerPublicKey;
            allowedIPs = [ "${subnet}.2/32" ];
            endpoint = udmEndpoint;
            persistentKeepalive = 25;
          }
        ];
      };

      networking.firewall = {
        # NOTE: WSL kernel lacks nft fib, which rpfilter needs
        checkReversePath = false;
        interfaces.${interface} = {
          allowedUDPPorts = [ 53 ];
          allowedTCPPorts = [ 53 ];
        };
      };

      networking.nftables = {
        enable = true;
        tables.work-gateway = {
          family = "ip";
          content = ''
            chain postrouting {
              type nat hook postrouting priority srcnat;
              iifname "${interface}" oifname != "${interface}" masquerade
            }
          '';
        };
      };

      services.dnsmasq = {
        enable = true;
        resolveLocalQueries = false;
        settings = {
          interface = interface;
          except-interface = "lo";
          bind-dynamic = true;
          no-resolv = true;
          no-hosts = true;
          server = [ upstreamDns ];
        };
      };
    };
}
