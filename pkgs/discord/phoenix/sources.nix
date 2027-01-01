{
  lib,
  system,
  patchHost,
  sunbird,
  runtime,
  channel,
  source,
}:
let
  sources = lib.trivial.importJSON (if patchHost then ./patched-sources.json else ./sources.json);
  # An explicit host pin takes precedence over the runtime's compatibility pin
  pin = if source != null then source else sunbird.phoenixSource or null;
  selectedChannel =
    if pin != null then
      let
        match = builtins.match "https://[^/]+/distro/phoenix/([^/]+)/.*" pin.url;
      in
      if match == null then channel else builtins.head match
    else
      lib.trivial.defaultTo (if sources ? "${system}-canary" then "canary" else "development") channel;
  sourceSystems =
    release:
    lib.trivial.pipe sources [
      builtins.attrNames
      (builtins.filter (lib.strings.hasSuffix "-${release}"))
      (map (lib.strings.removeSuffix "-${release}"))
    ];
  hostPlatforms =
    if source != null then
      [ system ]
    else if sunbird != null && sunbird ? phoenixSource then
      sunbird.meta.platforms
    else if channel == null then
      lib.lists.unique (sourceSystems "canary" ++ sourceSystems "development")
    else
      sourceSystems channel;
  platforms = lib.lists.intersectLists hostPlatforms (runtime.meta.platforms or hostPlatforms);
in
{
  inherit selectedChannel platforms;
  source =
    if pin != null then
      pin
    else
      sources."${system}-${selectedChannel}"
        or (throw "Discord Phoenix ${selectedChannel} is unavailable on ${system}");
}
