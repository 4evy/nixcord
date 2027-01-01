def desktop:
  ([(.platform // [])] | flatten | map(select(
    test("\\A(desktop|linux(-(x86(_64)?|arm(64)?|aarch64))?|macos(-(arm(64)?|aarch64))?)\\z")
  ))) as $platforms
  | select(.platform == null or ($platforms | length > 0))
  | {format: (.format // "js"), description: (.description // ""), platforms: $platforms};

def site_plugins:
  if type == "array" then
    map(
      select(.name | test("\\A[A-Za-z0-9_-]{1,64}\\z"))
      | select(.format == null or .format == "js" or .format == "wasm")
      | {key: .name, value: desktop}
    )
    | if length != (unique_by(.key) | length) then error("Duplicate plugin name") end
    | from_entries
  elif .version == $version and .hash == $hash then
    # Reuse the archive entries when only the registry or runtime has changed
    .plugins | with_entries(select(.value.registry == null))
  else error("Invalid plugin index") end
  | if . == {} then error("Empty site catalog") end;

def latest_compatible:
  map(
    select(.["min-sunbird"] == null or .["min-sunbird"] <= $runtime)
    | desktop + {registry: {version, hash: ("sha256:" + .sha256)}}
  )
  | max_by(.registry.version | split(".") | map(tonumber));

def registry_plugins:
  if .schema != 1 or (.plugins | type != "array" or length == 0)
    or (.["min-sunbird"] | type != "string" or length == 0)
  then error("Invalid Sunbird registry") end
  | if .["min-sunbird"] > $runtime then error("Registry requires a newer Sunbird runtime") end
  # The registry publisher requires numeric major.minor.patch versions
  | .plugins
  | map(
      if .format != "wasm" or (.name | test("\\A[a-z][a-z0-9-]{0,63}\\z") | not)
        or (.sha256 | test("\\A[0-9a-f]{64}\\z") | not)
        or (.version | test("\\A(0|[1-9][0-9]{0,8})(\\.(0|[1-9][0-9]{0,8})){2}\\z") | not)
        or .version == "0.0.0"
        or (.["min-sunbird"] != null and (.["min-sunbird"] | type != "string"))
      then error("Invalid Sunbird registry release for \(.name)") end
    )
  | group_by(.name)
  # A null release masks any incompatible copy in the site archive
  | map({key: .[0].name, value: latest_compatible})
  | from_entries;

if length != 1 or ($registry | length != 1) then error("Expected one index per source") end
| (.[0] | site_plugins) as $site
| ($registry[0] | registry_plugins) as $external
| ($site + $external | with_entries(select(.value != null))) as $plugins
| {version: $version, hash: $hash, registryRev: $registryRev, plugins: $plugins}
| if .plugins == {} then error("Empty plugin catalog") end
