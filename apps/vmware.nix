{ config, pkgs, ... }:

# VMware Workstation. The module builds vmmon/vmnet for the running kernel,
# sets up /etc/vmware and the vmware-networks / USB arbitrator services.
{
  virtualisation.vmware.host.enable = true;
}
