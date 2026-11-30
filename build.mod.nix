{ inputs, ... }:
{
  systems = [ "x86_64-linux" ];
  perSystem =
    { pkgs, lib, ... }:
    let
      craneLib = inputs.crane.mkLib pkgs;

      unfilteredRoot = ./.;
      src = lib.fileset.toSource {
        root = unfilteredRoot;
        fileset = lib.fileset.unions [
          (craneLib.fileset.commonCargoSources unfilteredRoot)
          (lib.fileset.fileFilter (file: file.hasExt "lua") unfilteredRoot)
        ];
      };

      luaEnv = (pkgs.luajit.withPackages (ps: [ ps.luaposix ]));
      luaPath = pkgs.luajit.pkgs.getLuaPath luaEnv;
      luaCPath = pkgs.luajit.pkgs.getLuaCPath luaEnv;

      depsBuildArgs = {
        inherit src;
        strictDeps = true;
        buildInputs = [ luaEnv ];
        nativeBuildInputs = [ pkgs.pkg-config ];
        # Common arguments can be set here to avoid repeating them later
        # Note: changes here will rebuild all dependency crates
      };
      cargoArtifacts = craneLib.buildDepsOnly depsBuildArgs;
      buildArgs = depsBuildArgs // {
        inherit cargoArtifacts;
        LUA_PATH = luaPath;
        LUA_CPATH = luaCPath;
        # Additional environment variables or build phases/hooks can be set
        # here *without* rebuilding all dependency crates
        # MY_CUSTOM_VAR = "some value";
      };
      lushPackage = craneLib.buildPackage buildArgs;
    in
    {
      packages.default = lushPackage;

      checks = {
        inherit lushPackage;

        clippy = craneLib.cargoClippy buildArgs;

        nextest = craneLib.cargoNextest (
          buildArgs // { cargoNextestPartitionsExtraArgs = "--no-tests=pass"; }
        );
      };
    };
}
