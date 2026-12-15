{ pkgs, ... }:

# Containers and VMs.
{
  # Rootful Docker daemon, shared by all users. Members of the `docker`
  # group can control it, which is the same as having root.
  virtualisation.docker.enable = true;

  # Podman runs rootless, next to Docker. dockerCompat stays off:
  # it would install its own `docker` command and clash with Docker.
  virtualisation.podman.enable = true;

  # VMs: libvirt + QEMU, with virtiofs for shared folders.
  # Also the provider for Vagrant (its libvirt plugin is included).
  virtualisation.libvirtd = {
    enable = true;
    qemu.vhostUserPackages = [ pkgs.virtiofsd ];
  };
  programs.virt-manager.enable = true;

  # VirtualBox. Add `vboxusers` to a user's extraGroups for USB passthrough.
  virtualisation.virtualbox.host.enable = true;

  # KVM takes the CPU's virtualization only while one of its VMs runs, not
  # from boot, so VirtualBox can use it too. Only one of them can run VMs
  # at a time.
  boot.kernelParams = [ "kvm.enable_virt_at_load=0" ];

  environment.systemPackages = with pkgs; [
    docker-compose
    vagrant
  ];

  allowedUnfree = [ "vagrant" ];
}
