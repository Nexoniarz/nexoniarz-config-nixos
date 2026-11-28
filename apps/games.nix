{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;

    # Vulkan games (Proton/DXVK/VKD3D, native Vulkan) render on the RTX.
    # OpenGL offload would need NVIDIA's X driver, which XPrism can't load
    # yet (see ../desktop/xprism.nix), so OpenGL games use the iGPU.
    package = pkgs.steam.override {
      extraEnv = {
        __VK_LAYER_NV_optimus = "NVIDIA_only";
      };
    };
  };

  users.users."nexoniarz".packages = with pkgs; [
    prismlauncher
    osu-lazer-bin
  ];
}
