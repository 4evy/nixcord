def matches($pattern): type == "string" and test($pattern);

# The targets and CPU aliases accepted by catalog.nix
def desktop_platform:
  IN("desktop", "linux", "linux-x86", "linux-x86_64", "linux-arm", "linux-arm64",
     "linux-aarch64", "macos", "macos-arm", "macos-arm64", "macos-aarch64");

def desktop:
  .name as $name
  | if .description != null and (.description | type != "string")
    then error("Invalid description for \($name)") end
  # Only an omitted platform is unrestricted, not an empty target list
  | (.platform | arrays // [values] | map(
      if type != "string" then error("Invalid platform for \($name)") end
      | select(desktop_platform)
    )) as $platforms
  | select(.platform == null or ($platforms | length > 0))
  | {format: (.format // "js"), description: (.description // ""), $platforms};

def site_name: matches("\\A[A-Za-z0-9_-]{1,64}\\z");

def site_plugins:
  if type == "array" then
    map(
      select(.name | site_name)
      | select(.format | IN(null, "js", "wasm"))
      | {name, value: desktop}
    )
    | length as $count
    | from_entries
    | if length != $count then error("Duplicate site plugin name") end
  elif type == "object" and .version == $version and .hash == $hash then
    # Reuse only archive entries when the registry or runtime changes
    .plugins | objects // error("Invalid cached plugin catalog")
    | with_entries(
        select(.value | has("registry") | not)
        | if (.key | site_name) and (.value.format | IN("js", "wasm"))
            and (.value.description | type == "string")
            and (.value.platforms | type == "array" and all(desktop_platform))
          then . else error("Invalid cached plugin: \(.key)") end
      )
  else error("Invalid plugin index") end
  | if . == {} then error("Empty site catalog") end;

def minimum: type == "string" and length > 0;

# The publisher only accepts numeric major.minor.patch with bounded components
def validate_release:
  if .format == "wasm" and (.name | matches("\\A[a-z][a-z0-9-]{0,63}\\z"))
    and (.sha256 | matches("\\A[0-9a-f]{64}\\z"))
    and (.version | matches("\\A(0|[1-9][0-9]{0,8})(\\.(0|[1-9][0-9]{0,8})){2}\\z"))
    and .version != "0.0.0"
    and (.["min-sunbird"] | . == null or minimum)
  then . else error("Invalid Sunbird registry release: \(.name)@\(.version)") end;

def latest_compatible:
  # max_by breaks ties by input order, but a release URL must be unique
  .[0].name as $name
  | length as $count
  | INDEX(.version)
  | if length != $count then error("Duplicate registry version for \($name)") end
  | map(
      select(.["min-sunbird"] == null or .["min-sunbird"] <= $runtime)
      | desktop + {registry: {version, hash: ("sha256:" + .sha256)}}
    )
  | max_by(.registry.version | split(".") | map(tonumber));

def registry_plugins:
  if .schema != 1 or (.plugins | type != "array" or length == 0)
    or (.["min-sunbird"] | minimum | not)
  then error("Invalid Sunbird registry") end
  | if .["min-sunbird"] > $runtime then error("Registry requires a newer Sunbird runtime") end
  | .plugins | map(validate_release) | group_by(.name)
  | INDEX(.[0].name)
  | map_values(latest_compatible);

if length != 1 or ($registry | length != 1) then error("Expected one index per source") end
| (.[0] | site_plugins) as $site
| ($registry[0] | registry_plugins) as $external
# An empty max_by masks the archive copy until after the merge
| ($site + $external | map_values(values)) as $plugins
| if $plugins == {} then error("Empty plugin catalog") end
| {$version, $hash, $registryRev, $plugins}
