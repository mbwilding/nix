{ inputs, ... }:

{
  flake.modules.nixos.secrets = {
    _module.args.secrets = inputs.self.lib.secrets;
  };
}
