final: prev: {
  frei0r = prev.frei0r.overrideAttrs (old: {
    cmakeFlags = (old.cmakeFlags or []) ++ ["-DWITHOUT_OPENCV=ON"];
  });

  mpvScripts =
    prev.mpvScripts
    // {
      pause_indicator_lite = prev.callPackage ./customPkgs/mpvScripts/pause_indicator_lite.nix {inherit (prev.mpvScripts) buildLua;};
    };
  vesktop = prev.vesktop.override {pnpm_10_29_2 = prev.pnpm_10;};
}
