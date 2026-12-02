final: prev: {
  # https://github.com/NixOS/nixpkgs/issues/587731
  # https://gitlab.gnome.org/GNOME/mutter/-/work_items/5204
  mutter = prev.mutter.overrideAttrs (prevAttrs: {
    patches =
      let
        patch = final.fetchpatch2 {
          url = "https://raw.githubusercontent.com/thunze/nixpkgs/655e0f0c230ff52f94ec345e6ff64f019d755d63/pkgs/by-name/mu/mutter/mutter-fix-cogl-segfault.patch";
          hash = "sha256-C+BRgpTf3IMZPBZVrSjFlQRwb70UtcwWqsfyEB15EAs=";
        };
      in
      (prevAttrs.patches or [ ]) ++ [ patch ];
  });
}
