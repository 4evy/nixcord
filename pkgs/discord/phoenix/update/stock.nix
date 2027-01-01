{
  writeShellApplication,
  cacert,
  coreutils,
  curl,
  diffutils,
  flock,
  jq,
}:
writeShellApplication {
  name = "discord-phoenix-update";
  runtimeInputs = [
    coreutils
    curl
    diffutils
    flock
    jq
  ];
  runtimeEnv = {
    PHOENIX_MANIFEST_FILTER = "${./update.jq}";
    SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";
  };
  text = builtins.readFile ./stock.sh;
}
