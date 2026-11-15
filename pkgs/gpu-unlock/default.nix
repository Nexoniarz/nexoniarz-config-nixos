# gpu-unlock (https://github.com/Zagitta/gpu-unlock) 2.0.0, packaged for NixOS.
# `src/` is a copy of the upstream kernel module, firmware extractors and
# licenses (dkms.conf left out). The NVIDIA 610.43.03 driver is downloaded only
# to extract firmware from it; it is pinned to the hashes from upstream's PKGBUILD.
{ lib, stdenv, stdenvNoCC, fetchurl, kernel, kernelModuleMakeFlags ? kernel.makeFlags or [ ], python3, zstd }:

let
  version = "2.0.0";
  nv = "610.43.03";
  src = ./src;

  nvSource = fetchurl {
    url = "https://download.nvidia.com/XFree86/NVIDIA-kernel-module-source/NVIDIA-kernel-module-source-${nv}.tar.xz";
    sha256 = "7e118923c7a23edc36114d63273a46e3e04e9af98695a42203e7ac2dfe9fc1dc";
  };
  nvInstaller = fetchurl {
    url = "https://download.nvidia.com/XFree86/Linux-x86_64/${nv}/NVIDIA-Linux-x86_64-${nv}-no-compat32.run";
    sha256 = "e084451db730a6df29d3d74f655749c4d236e3c945f7d94b5205e84318fe2f90";
  };
in
{
  firmware = stdenvNoCC.mkDerivation {
    pname = "gpu-unlock-firmware";
    inherit version src;
    nativeBuildInputs = [ python3 zstd ];
    dontConfigure = true;
    buildPhase = ''
      runHook preBuild
      mkdir nvsrc
      tar -xf ${nvSource} -C nvsrc
      python3 -I firmware/extract_gsp.py ${nvInstaller} assets
      python3 -I firmware/extract_boot_assets.py nvsrc/NVIDIA-kernel-module-source-${nv} assets
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      fw=$out/lib/firmware/gpu-unlock/${nv}
      mkdir -p $fw
      for f in booter_load_ad102 booter_load_ga102 gsp_boot_ad102 gsp_boot_desc_ad102 \
               booter_load_tu102 gsp_boot_tu102 gsp_boot_desc_tu102 sec2_bl_tu102 \
               booter_load_ga100 falcon_loader gsp_ga10x gsp_tu10x \
               gsp_boot_ga102 gsp_boot_desc_ga102 gsp_boot_ga100 gsp_boot_desc_ga100; do
        install -m644 assets/$f.bin $fw/
      done
      install -Dm644 assets/NVIDIA-LICENSE $out/share/licenses/gpu-unlock-firmware/NVIDIA-LICENSE
      install -Dm644 firmware/NOTICE.md $out/share/licenses/gpu-unlock-firmware/NOTICE.md
      runHook postInstall
    '';
    meta.license = lib.licenses.unfreeRedistributableFirmware;
  };

  module = stdenv.mkDerivation {
    pname = "gpu-unlock";
    version = "${version}-${kernel.version}";
    inherit src;
    sourceRoot = "src/kernel/gpu_unlock";
    nativeBuildInputs = kernel.moduleBuildDependencies;
    makeFlags = kernelModuleMakeFlags ++ [
      "-C" "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
      "modules"
    ];
    preBuild = ''makeFlagsArray+=("M=$PWD")'';
    dontStrip = true;   # upstream packages it unstripped too
    dontPatchELF = true;
    installPhase = ''
      runHook preInstall
      install -Dm644 gpu_unlock.ko $out/lib/modules/${kernel.modDirVersion}/extra/gpu_unlock.ko
      runHook postInstall
    '';
    meta = {
      description = "Pre-driver tensor-core rate unlock for GeForce RTX 20/30/40";
      license = lib.licenses.gpl2Only;
      platforms = [ "x86_64-linux" ];
    };
  };
}
