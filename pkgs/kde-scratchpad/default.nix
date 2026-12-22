{
  lib,
  kdePackages,
  src,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation {
  pname = "kde-scratchpad";
  version = "1.0";

  inherit src;

  nativeBuildInputs = [
    kdePackages.kpackage
    kdePackages.kwin
  ];

  dontBuild = true;
  dontWrapQtApps = true;

  installPhase = ''
    runHook preInstall

    kpackagetool6 --type=KWin/Script --install="$src" --packageroot="$out/share/kwin/scripts"

    runHook postInstall
  '';

  meta = {
    description = "Scratchpad KWin script similar to i3's scratchpads";
    homepage = "https://github.com/kenoiobi/kde-scratchpad";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
  };
}
