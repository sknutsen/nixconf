{
  lib,
  appimageTools,
  requireFile,
  makeWrapper,
  vulkan-loader,
}:

let
  pname = "tradeskillmaster";
  version = "1.0.16";

  # No stable direct URL. The download page refuses scripted fetches.
  src = requireFile {
    name = "TradeSkillMaster.AppImage";
    hash = "sha256-ID3XnOIjGy0V7sQ+RvN6MExT42u8EY+Lsr6gXpjue8c=";
    url = "https://tradeskillmaster.com/download";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
    # The AppImage ships Ubuntu's libvulkan, which never looks in
    # /run/opengl-driver. Same loader swap Nixpkgs uses for Chromium.
    postExtract = ''
      ln -sfn ${lib.getLib vulkan-loader}/lib/libvulkan.so.1 $out/libvulkan.so.1
    '';
  };
in
appimageTools.wrapAppImage {
  inherit pname version;
  src = appimageContents;

  nativeBuildInputs = [makeWrapper];

  # keytar stores the login token in the Secret Service.
  extraPkgs = pkgs: [pkgs.libsecret];

  extraInstallCommands = ''
    # chrome-sandbox cannot be setuid from the Nix store. The upstream
    # desktop entry already passes --no-sandbox for the same reason.
    wrapProgram $out/bin/${pname} \
      --add-flags "--no-sandbox" \
      --add-flags "\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations}"

    install -m 444 -D ${appimageContents}/TradeSkillMaster.desktop -t $out/share/applications
    substituteInPlace $out/share/applications/TradeSkillMaster.desktop \
      --replace-fail 'Exec=AppRun --no-sandbox %U' 'Exec=${pname} %U'
    cp -r ${appimageContents}/usr/share/icons $out/share
  '';

  meta = {
    description = "TradeSkillMaster desktop application";
    mainProgram = pname;
    homepage = "https://tradeskillmaster.com/download";
    license = lib.licenses.unfree;
    platforms = ["x86_64-linux"];
    sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
  };
}
