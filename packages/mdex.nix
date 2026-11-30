{ lib
, stdenv
, fetchFromGitHub
, meson
, ninja
, pkg-config
, vala
, wrapGAppsHook4
, gtk4
, pantheon
, webkitgtk_6_0
, gtksourceview5
, json-glib
, libgee
}:

stdenv.mkDerivation {
  pname = "mdex";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "svandragt";
    repo = "mdex";
    rev = "main";
    hash = "sha256-tvS4PxxdEcITTo4OwO1xkDMPDJ3Aye9Cnz38Z5xkBVU=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    vala
    wrapGAppsHook4
  ];

  buildInputs = [
    gtk4
    pantheon.granite7
    webkitgtk_6_0
    gtksourceview5
    json-glib
    libgee
  ];

  meta = {
    description = "Markdown editor built with GTK4 and Granite";
    homepage = "https://github.com/svandragt/mdex";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    mainProgram = "mdex";
  };

  postInstall = ''
    desktop_file="$out/share/applications/com.github.svandragt.mdex.desktop"

    substituteInPlace "$desktop_file" \
      --replace-fail \
        'Icon=com.github.svandragt.mdex' \
        'Icon=accessories-text-editor'
  '';
}
