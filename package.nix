{ lib, stdenvNoCC, fetchurl, unzip, pname, release }:

let
  system = stdenvNoCC.hostPlatform.system;
  platform = release.platforms.${system};
  artifact = platform.programs.${pname};
  inherit (release) version;
  suffix = if stdenvNoCC.hostPlatform.isLinux then "${system}-musl.tar.gz" else "${system}.zip";
  filename = "${pname}-v${version}-${suffix}";
in
assert lib.assertMsg (builtins.hasAttr system release.platforms && builtins.hasAttr pname platform.programs)
  "No official ${pname} archive for ${system}";
stdenvNoCC.mkDerivation ({
  inherit pname version;
  src = (fetchurl.override { hashedMirrors = []; }) {
    url = "https://github.com/peerunlock/peerunlock/releases/download/v${version}/${filename}";
    sha256 = artifact.archive;
  };

  nativeBuildInputs = lib.optional stdenvNoCC.hostPlatform.isDarwin unzip;
  strictDeps = true;
  phases = [ "installPhase" ];
  installPhase = builtins.readFile ./install.sh;
  executableHash = artifact.executable;
  noticeHash = platform.notice;

  meta = {
    description = if pname == "peerunlock" then "PeerUnlock remote disk unlocking client"
      else "PeerUnlock early-boot disk unlocking daemon";
    mainProgram = pname;
    homepage = "https://github.com/peerunlock/peerunlock";
    license = with lib.licenses; [ mit asl20 ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.filter (s: builtins.hasAttr pname release.platforms.${s}.programs)
      (builtins.attrNames release.platforms);
  };
} // lib.optionalAttrs stdenvNoCC.hostPlatform.isLinux { allowedReferences = []; })
