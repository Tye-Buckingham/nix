{
  lib,
  python3,
  fetchFromGitHub,
  fetchPypi,
}:

let
  json5-new = python3.pkgs.json5.overrideAttrs (old: rec {
    version = "0.14.0";
    src = fetchPypi {
      pname = "json5";
      inherit version;
      hash = "sha256-s/SS+tn2zbzti31AsoubHJcBxfVhvvDTO4HC/0M/78s=";
    };
  });

  typer-new = python3.pkgs.typer.overrideAttrs (old: rec {
    version = "0.24.1";
    src = fetchPypi {
      pname = "typer";
      inherit version;
      hash = "sha256-45tHMtZfvc3hia52z3zUiurnKRneof38Flk74BYla0U=";
    };
  });
in
python3.pkgs.buildPythonApplication rec {
  pname = "spec-kit";
  version = "0.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "github";
    repo = "spec-kit";
    rev = "v${version}";
    hash = "sha256-Nny7b+r4dup+46Wv7pI9WCETLd65+qCNFTX3kQV7zs8=";
  };

  build-system = with python3.pkgs; [
    hatchling
    pythonRelaxDepsHook
  ];

  pythonRelaxDeps = [
    "json5"
    "typer"
  ];

  dependencies = with python3.pkgs; [
    typer-new
    rich
    httpx
    socksio
    platformdirs
    readchar
    truststore
    pyyaml
    packaging
    pathspec
    json5-new
  ];

  pythonImportsCheck = [ "specify_cli" ];

  passthru.category = "Workflow & Project Management";

  meta = with lib; {
    description = "Specify CLI, part of GitHub Spec Kit. A tool to bootstrap your projects for Spec-Driven Development (SDD)";
    homepage = "https://github.com/github/spec-kit";
    changelog = "https://github.com/github/spec-kit/releases/tag/v${version}";
    license = licenses.mit;
    sourceProvenance = with sourceTypes; [ fromSource ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
    ];
    mainProgram = "specify";
  };
}
