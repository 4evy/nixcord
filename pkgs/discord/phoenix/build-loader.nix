{
  lib,
  rustPlatform,
  stdenv,
  pkg-config,
  fixDarwinDylibNames,
  rcodesign,
}:
lib.customisation.extendMkDerivation {
  constructDrv = rustPlatform.buildRustPackage;
  excludeDrvArgNames = [
    "loaderCrate"
    "library"
  ];
  extendDrvArgs =
    finalAttrs:
    {
      loaderCrate,
      library,
      cargoArtifacts ? null,
      passthru ? { },
      nativeBuildInputs ? [ ],
      env ? { },
      preBuild ? "",
      postFixup ? "",
      ...
    }:
    let
      inherit (stdenv.hostPlatform) isDarwin;
      inherit (stdenv.hostPlatform.rust) rustcTarget;
      filename = "${library}${stdenv.hostPlatform.extensions.sharedLibrary}";
      loaderInputs = [ pkg-config ] ++ nativeBuildInputs;
      releaseEnv = {
        # Avoid reoptimizing every dependency when only the loader changed
        CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
        CARGO_PROFILE_RELEASE_LTO = "off";
        # Don't retain the vendor tree through file paths in panic messages
        RUSTFLAGS = "--remap-path-prefix=${finalAttrs.cargoDeps}=vendor";
      };
    in
    {
      # Keep the workspace manifests with the fixed-output vendor sources.
      # Neither the snapshot date nor edits to Rust files should invalidate them
      cargoDepsName = finalAttrs.pname;
      depsExtraArgs.postBuild = ''
        mkdir "$out/workspace"
        cp --parents Cargo.toml Cargo.lock crates/*/Cargo.toml "$out/workspace"
        if [[ -f .cargo/config.toml ]]; then
          cp --parents .cargo/config.toml "$out/workspace"
        fi
      '';

      # Cargo fingerprints source paths and mtimes. Use the store directly rather
      # than a fresh vendor copy under a different Darwin build directory each time
      cargoDepsHook = ''
        cargoVendorDir=vendor
        ln -s "$cargoDeps" "$sourceRoot/$cargoVendorDir"
      '';

      passthru = passthru // {
        inherit loaderCrate;
        libraryPath = "lib/${filename}";
      };

      # Custom vendor trees without workspace manifests need matching artifacts
      cargoArtifacts = lib.trivial.defaultTo (rustPlatform.buildRustPackage {
        name = "${finalAttrs.pname}-dependencies";
        inherit (finalAttrs)
          cargoDeps
          cargoDepsHook
          cargoBuildFlags
          buildInputs
          ;
        src = "${finalAttrs.cargoDeps.vendorStaging}/workspace";
        nativeBuildInputs = loaderInputs;
        env = releaseEnv;
        # Resolve exactly the loader's feature graph without compiling its code
        postPatch = ''
          for crate in crates/*; do
            mkdir "$crate/src"
            touch "$crate/src/lib.rs"
          done
        '';
        doCheck = false;
        installPhase = ''
          runHook preInstall
          cargo clean --offline --workspace --release --target ${rustcTarget}
          mv target "$out"
          runHook postInstall
        '';
        dontFixup = true;
      }) cargoArtifacts;

      nativeBuildInputs =
        loaderInputs
        ++ lib.lists.optionals isDarwin [
          fixDarwinDylibNames
          rcodesign
        ];
      env = releaseEnv // env;
      preBuild = ''
        cp -R --preserve=timestamps --reflink=auto "$cargoArtifacts" target
        chmod -R u+w target
      ''
      + preBuild;
      cargoBuildFlags = [
        "--locked"
        "-p"
        loaderCrate
        "--lib"
      ];
      doCheck = false;

      installPhase = ''
        runHook preInstall
        install -Dm755 target/${rustcTarget}/release/${filename} \
          -t "$out/lib"
        runHook postInstall
      '';
      postFixup =
        postFixup
        + lib.strings.optionalString isDarwin ''
          # Re-sign after fixDarwinDylibNames updates the dylib's install name
          rcodesign sign --config-file /dev/null "$out/lib/${filename}"
        '';
    };
}
