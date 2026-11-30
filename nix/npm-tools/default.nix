{
  buildNpmPackage,
  lib,
  makeWrapper,
  nodejs,
}:

buildNpmPackage {
  pname = "npm-tools";
  version = "0";
  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./package.json
      ./package-lock.json
    ];
  };
  npmDepsHash = "sha256-Jer1pJLsLE9BwSEGbC5cOss3pEoZiUqtpYOf1VxF+ls=";
  dontNpmBuild = true;
  nativeBuildInputs = [ makeWrapper ];
  postInstall = ''
    modules=$out/lib/node_modules/npm-tools/node_modules
    makeWrapper ${nodejs}/bin/node $out/bin/cf --add-flags $modules/cf/bin/cf
    makeWrapper ${nodejs}/bin/node $out/bin/difit --add-flags $modules/difit/dist/cli/index.js
  '';
}
