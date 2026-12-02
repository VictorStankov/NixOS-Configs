# Upstream release AppImage; nixpkgs lags behind and building from source
# needs an Electron major that nixpkgs may not have yet.
{
  lib,
  appimageTools,
  fetchurl,
}: let
  pname = "vesktop";
  version = "1.7.2";

  src = fetchurl {
    url = "https://github.com/Vencord/Vesktop/releases/download/v${version}/Vesktop-${version}.AppImage";
    hash = "sha256-elu+Em6FjDJfTyQ1ZxTbGpjLeSQFBWZas+pFS9j5/0I=";
  };

  contents = appimageTools.extract {inherit pname version src;};
in
  appimageTools.wrapType2 {
    inherit pname version src;

    extraInstallCommands = ''
      install -Dm644 ${contents}/vesktop.desktop $out/share/applications/vesktop.desktop
      substituteInPlace $out/share/applications/vesktop.desktop \
        --replace-fail 'Exec=AppRun' 'Exec=vesktop'
      install -Dm644 ${contents}/vesktop.svg $out/share/icons/hicolor/scalable/apps/vesktop.svg
    '';

    meta = {
      description = "Alternative Discord client with Vencord built-in";
      homepage = "https://github.com/Vencord/Vesktop";
      license = lib.licenses.gpl3Only;
      platforms = ["x86_64-linux"];
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      mainProgram = "vesktop";
    };
  }
