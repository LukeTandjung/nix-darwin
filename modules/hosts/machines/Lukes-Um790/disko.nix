{ ... }:
{
  modules.nixos.Lukes-Um790-disko = { ... }: {
    disko.devices.disk.main = {
      device = "/dev/disk/by-id/nvme-CT2000P310SSD8_253652B34D6D";
      type = "disk";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            type = "EF00";
            size = "512M";
            uuid = "ba578553-d4eb-4c5c-91db-35f95967ea6e";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [
                "fmask=0022"
                "dmask=0022"
              ];
            };
          };
          root = {
            size = "100%";
            uuid = "5ee3a56a-5620-4390-89ad-5a73ca5eedd8";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          };
        };
      };
    };
  };
}
