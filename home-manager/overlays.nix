{ ... }:

{
  # Patched packages (each .patch is a plain diff against the nixpkgs source, applied after its own patches)
  nixpkgs.overlays = [
    (final: prev: {
      # sampler v1.1.0 (unmaintained) hardcodes 256-color grey/gradients; the patch makes it follow
      # the kitty theme (status bar in color8, sparklines use the config's `gradient`) and draws
      # sparklines from 0 with 1/8-cell tops, so an idle graph is empty.
      sampler = prev.sampler.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./sampler.patch ];
      });

      # TODO: remove this obsidian override once the nixos channel is updated past nixos/nixpkgs#594743.
      # Obsidian 1.15.1 crashes on startup under Electron 45 ("Cannot read properties of undefined
      # (reading 'origin')": onBeforeRequest gets no `frame`). Newer nixpkgs pins electron_43 itself
      # (nixos/nixpkgs#594743); drop this override once the nixos channel is updated past that.
      obsidian = prev.obsidian.override { electron = final.electron_43; };
    })
  ];
}
