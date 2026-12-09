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
  toml = (lib.importTOML ./Cargo.toml).workspace.package;
  fs = lib.fileset;
  s = ./.;
in
rustPlatform.buildRustPackage {
  pname = "npins";
  inherit (toml) version;
  src = fs.toSource {
    root = s;
    fileset = fs.unions [
      (s + /crates)
      (s + /tests)
      (s + /Cargo.lock)
      (s + /Cargo.toml)
    ];
  };
  cargoLock.lockFile = ./Cargo.lock;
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
