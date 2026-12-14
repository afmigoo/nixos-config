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
  # Also the provider for Vagrant; install it once per user with
  #   vagrant plugin install vagrant-libvirt
  virtualisation.libvirtd = {
    enable = true;
    qemu.vhostUserPackages = [ pkgs.virtiofsd ];
  };
  programs.virt-manager.enable = true;

  environment.systemPackages = with pkgs; [
    docker-compose
    vagrant
  ];

  allowedUnfree = [ "vagrant" ];
}
