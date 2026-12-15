{ pkgs, ... }:

{
  # Rootful: being in the `docker` group is the same as having root.
  virtualisation.docker.enable = true;

  # Rootless. dockerCompat stays off: its `docker` command would clash.
  virtualisation.podman.enable = true;

  # Also runs the VMs for Vagrant, which includes the libvirt plugin.
  virtualisation.libvirtd = {
    enable = true;
    qemu.vhostUserPackages = [ pkgs.virtiofsd ];
  };
  programs.virt-manager.enable = true;

  # USB passthrough needs the `vboxusers` group.
  virtualisation.virtualbox.host.enable = true;

  # Otherwise KVM holds the CPU's virtualization from boot and VirtualBox
  # can't start VMs.
  boot.kernelParams = [ "kvm.enable_virt_at_load=0" ];

  environment.systemPackages = with pkgs; [
    docker-compose
    vagrant
  ];

  allowedUnfree = [ "vagrant" ];
}
