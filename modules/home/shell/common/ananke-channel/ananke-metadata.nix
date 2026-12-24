{
  lib,
  root,
  homePrefix,
}:
let
  optionPath =
    loc: if lib.lists.hasPrefix homePrefix loc then lib.lists.removePrefix homePrefix loc else loc;

  relativeFile = lib.removePrefix "${toString root}/";
  defaultPriority = (lib.mkOptionDefault null).priority;

  describe =
    opt:
    let
      # An explicit false can equal the declared default. Compare priorities, not values.
      includesDefault = opt ? default && opt.highestPrio == defaultPriority;
      boolean = builtins.elem opt.type.name [
        "bool"
        "boolByOr"
      ];
    in
    if !opt.isDefined then
      { origin = "unset"; }
    else
      {
        priority = opt.highestPrio;
        files = lib.unique (map relativeFile opt.files);
        origin =
          if !includesDefault then
            "configured"
          else if builtins.length opt.files == 1 then
            "default"
          else
            "merged-default";
      }
      // lib.optionalAttrs (boolean && builtins.isBool opt.value) {
        current = opt.value;
      };

  # Named submodules (e.g. fonts) have their own evaluated option trees.
  # A documentation placeholder such as <name> has no single current value.
  entries =
    tree:
    lib.concatMap (
      opt:
      [ (lib.nameValuePair (lib.showOption (optionPath opt.loc)) (describe opt)) ]
      ++ lib.optionals (opt.type.name == "submodule" && opt.isDefined) (
        entries (removeAttrs (opt.valueMeta.configuration.options or { }) [ "_module" ])
      )
    ) (lib.collect lib.isOption tree);
in
{
  inherit optionPath relativeFile;
  index = trees: builtins.listToAttrs (entries trees);
}
