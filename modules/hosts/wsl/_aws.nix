{ config, ... }:

{
  home.file = {
    ".aws/sso".source = config.lib.file.mkOutOfStoreSymlink "/mnt/c/Users/mbwilding/.aws/sso";
    ".aws/cli".source = config.lib.file.mkOutOfStoreSymlink "/mnt/c/Users/mbwilding/.aws/cli";
  };
}
