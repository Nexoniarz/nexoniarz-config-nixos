# XPrism Control (https://github.com/XPrismOrg/xprism-control): shows and
# changes namespaces, permissions, connected apps and display settings while
# XPrism runs. `xprism-control-panel` is the GTK 4 window, `xprismctl` the
# terminal version. Update the same way as ../xprism.
{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  wrapGAppsHook4,
  libxcb,
  gtk4,
}:

stdenv.mkDerivation rec {
  pname = "xprism-control";
  version = "26.11.03";

  src = fetchFromGitHub {
    owner = "XPrismOrg";
    repo = "xprism-control";
    tag = "v${version}";
    hash = "sha256-QAxB4jUpXIg7RzWPIGL6XlDd3zroXfV4Kg2ZjgPgiWA=";
  };

  strictDeps = true;
  nativeBuildInputs = [ meson ninja pkg-config wrapGAppsHook4 ];
  buildInputs = [ libxcb gtk4 ];

  meta = {
    description = "Control panel and CLI for the XPrism X server";
    homepage = "https://github.com/XPrismOrg/xprism-control";
    platforms = lib.platforms.linux;
  };
}
