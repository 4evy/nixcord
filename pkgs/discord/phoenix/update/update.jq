# Version components become literal directory names in the distro URL
def component: type == "number" and (tostring | test("\\A[0-9]+\\z"));

def invalid($reason): error("\($key): \($reason)");

if length != 1 or (.[0] | type != "object") then invalid("expected one manifest") end
| .[0]
| if .required_modules != [] then
    invalid("standalone host cannot supply required_modules=\(.required_modules)")
  end
| .full
| if type != "object" then invalid("missing full distro") end
| if (.host_version | type == "array" and length >= 2 and all(component) | not)
  then invalid("invalid host_version=\(.host_version)") end
| if (.package_sha256 | type == "string" and test("\\A[0-9a-f]{64}\\z") | not)
  then invalid("invalid package_sha256") end
| (.host_version | join(".")) as $version
| "\($path)/\($version)/full.distro" as $file
# Both Discord CDN aliases serve the same distro; pin the channel-specific URL
| ($key | split("-") | last) as $channel
| "https://\($channel).dl2.discordapp.net/\($file)" as $url
| if (.url | IN($url, "https://dl.discordapp.net/\($file)") | not)
  then invalid("unexpected download URL for \($version)") end
| {($key): {$version, $url, hash: ("sha256:" + .package_sha256)}}
