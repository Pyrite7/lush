{
  inputs,
  self,
  ...
}:
{
  imports = [ inputs.wrappers.flakeModules.wrappers ];

  flake.wrappers.lush =
    {
      config,
      wlib,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [ wlib.modules.default ];

      options.lush = {
        lushPackage = lib.mkOption {
          type = lib.types.package;
          description = "The lush package to use";
          default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
          defaultText = "The default lush package for your system";
        };

        lushConfig = lib.mkOption {
          type = lib.types.nullOr lib.types.lines;
          description = "lush config (TEMPORARY)";
          default = null;
        };
      };

      config = {
        package = config.lush.lushPackage;
        env.LUSH_CONFIG = lib.mkIf (config.lush.lushConfig != null) (
          pkgs.writeText "config.lua" config.lush.lushConfig
        );
      };
    };

}
