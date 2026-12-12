{...}: {
  disko.devices = {
    disk.incus = {
      type = "disk";
      device = "/dev/disk/by-id/nvme-eui.00000000000000008ce38e0300b15acd";

      content = {
        type = "gpt";

        partitions = {
          zfs = {
            size = "100%";

            content = {
              type = "zfs";
              pool = "tank";
            };
          };
        };
      };
    };

    zpool.tank = {
      type = "zpool";

      options = {
        ashift = "12";
        autotrim = "on";
      };

      rootFsOptions = {
        compression = "lz4";
        atime = "off";
        mountpoint = "none";
        xattr = "sa";
        acltype = "posixacl";
      };

      datasets = {
        incus = {
          type = "zfs_fs";
          options.mountpoint = "none";
        };
      };
    };
  };
}
