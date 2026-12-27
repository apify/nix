{
  lib,
  buildNpmPackage,
  fetchurl,
  nodejs,
  versionCheckHook,
}:

buildNpmPackage (finalAttrs: {
  pname = "mcpc";
  version = "0.9.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/@apify/mcpc/-/mcpc-${finalAttrs.version}.tgz";
    hash = "sha256-kowtcHFVdOhu6dupO79nGeSTAmNmXjYj/56gHWUNqsw=";
  };

  # The npm release has no lockfile. scripts/update.sh generates both files.
  postPatch = ''
    cp ${./package.json} package.json
    cp ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-JZGEi6du3fF31g/xceEdRmBVgaNDZg3O5dA9BuFNyLQ=";

  dontNpmBuild = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  # When the keyring module fails to load, mcpc silently stores credentials in a plain file.
  postInstallCheck = ''
    (cd $out/lib/node_modules/@apify/mcpc && ${lib.getExe nodejs} -e "require('@napi-rs/keyring')")
  '';

  meta = {
    description = "Command-line client for the Model Context Protocol (MCP)";
    homepage = "https://github.com/apify/mcpc";
    changelog = "https://github.com/apify/mcpc/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "mcpc";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
