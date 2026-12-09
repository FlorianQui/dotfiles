{
  hostname,
  domain,
  ...
}: {
  networking = {
    hostName = hostname;
    domain = domain;
    # No knownNetworkServices: with networking.dns and networking.search unset,
    # nix-darwin would clear the DNS servers and search domains of every
    # listed service on each switch.

    # macOS firewall: blocks unsolicited incoming connections to apps
    # (macOS asks once per app). Outgoing traffic is unaffected.
    applicationFirewall.enable = true;
  };
}
