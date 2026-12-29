{
  lib,
  python3Packages,
  fetchFromGitHub,
  installShellFiles,
  ansilove,
  fastfetch,
  versionCheckHook,
}:

let
  version = "0.31.1";
in
python3Packages.buildPythonApplication {
  pname = "durdraw";
  inherit version;
  pyproject = true;

  src = fetchFromGitHub {
    owner = "durdraw";
    repo = "durdraw";
    rev = version;
    hash = "sha256-aOLpRFxguxZpeV1MkPQzposknDion3Np+izIsYVBcSA=";
  };

  postPatch = ''
    substituteInPlace durdraw/durdraw_ansiparse.py \
      --replace-fail "log.getLogger('ansiparse', level='DEBUG', override=True)" "log.getLogger('ansiparse')"
  '';

  build-system = with python3Packages; [
    setuptools
    wheel
  ];

  nativeBuildInputs = [ installShellFiles ];

  dependencies = with python3Packages; [
    pillow
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      ansilove
      fastfetch
    ])
  ];

  postInstall = ''
    installManPage durdraw.1 durfetch.1 durview.1
    install -Dm644 durdraw.desktop -t $out/share/applications
    install -Dm644 durdraw.png -t $out/share/pixmaps
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Unicode, ANSI and ASCII art editor for the terminal";
    homepage = "https://github.com/durdraw/durdraw";
    changelog = "https://github.com/durdraw/durdraw/releases/tag/${version}";
    license = lib.licenses.bsd3;
    mainProgram = "durdraw";
  };
}
