# bitwarden-desktop with its main process left dumpable, so xdg-desktop-portal
# can identify it and file dialogs (attachment downloads, Send files) work.
# See bitwarden-procfix.c.
{
  bitwarden-desktop,
  runCommandCC,
  symlinkJoin,
  makeWrapper,
}: let
  procfix = runCommandCC "bitwarden-procfix" {} ''
    mkdir -p $out/lib
    $CC -shared -fPIC -O2 -o $out/lib/libbitwarden-procfix.so ${./bitwarden-procfix.c} -ldl
  '';
in
  symlinkJoin {
    name = "bitwarden-desktop-${bitwarden-desktop.version}";
    inherit (bitwarden-desktop) version meta;
    paths = [bitwarden-desktop];
    nativeBuildInputs = [makeWrapper];
    postBuild = ''
      wrapProgram $out/bin/bitwarden \
        --prefix LD_PRELOAD : ${procfix}/lib/libbitwarden-procfix.so
    '';
  }
