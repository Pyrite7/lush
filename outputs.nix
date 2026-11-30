{
  flake-parts,
  import-tree,
  ...
}@inputs:
flake-parts.lib.mkFlake { inherit inputs; } (
  { lib, ... }: {
    imports = [
      # TODO: filter also accepts files named just "mod.nix"
      (import-tree.new (it: it.filter (path: lib.hasSuffix ".mod.nix" path)) (it: it [ ./. ]))
    ];
  }
)
