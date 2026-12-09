{
  lib,
  rustPlatform,
  makeWrapper,
  nix-prefetch-git,
  git, # for git ls-remote

  pkg-config,
  aws-lc,
}:
let
  toml = (lib.importTOML ./Cargo.toml).package;
  fs = lib.fileset;
  s = ./.;
in
rustPlatform.buildRustPackage {
  pname = "npins";
  inherit (toml) version;
  src = fs.toSource {
    root = s;
    fileset = fs.unions [
      (s + /src)
      (s + /Cargo.lock)
      (s + /Cargo.toml)
    ];
  };
  cargoLock = {
    lockFile = ./Cargo.lock;
    outputHashes = {
      "nix-compat-0.1.0" = "sha256-b1EuVuU7HEwfoSfTNvw1F+geJjUe2erM+0Dajc9pono=";
    };
  };
  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    aws-lc
  ];

  # (Almost) all tests require internet
  doCheck = false;

  postFixup = ''
    wrapProgram $out/bin/npins --prefix PATH : "${
      lib.makeBinPath [
        nix-prefetch-git
        git
      ]
    }"
  '';

  meta.mainProgram = "npins";
}
