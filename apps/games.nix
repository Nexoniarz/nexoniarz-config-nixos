{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;

    # Everything Steam launches (games, Proton/DXVK) renders on the RTX. Same
    # variables nvidia-offload sets; CUDA apps (LM Studio) don't need them.
    package = pkgs.steam.override {
      extraEnv = {
        __NV_PRIME_RENDER_OFFLOAD = "1";
        __NV_PRIME_RENDER_OFFLOAD_PROVIDER = "NVIDIA-G0";
        __GLX_VENDOR_LIBRARY_NAME = "nvidia";
        __VK_LAYER_NV_optimus = "NVIDIA_only";
      };
    };
  };

  users.users."nexoniarz".packages = with pkgs; [
    prismlauncher
    osu-lazer-bin
  ];
}
