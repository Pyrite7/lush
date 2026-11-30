{
  flake-parts,
  import-tree,
  ...
}@inputs:
flake-parts.lib.mkFlake { inherit inputs; } (
  { lib, ... }: {
    imports = [
      (import-tree.new (
        it: it.filter (path: lib.hasSuffix ".mod.nix" path || builtins.baseNameOf path == "mod.nix")
      ) (it: it [ ./. ]))
    ];
  }
)
