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

  # FPS/frame-time overlay: `mangohud %command%` in a Steam game's launch
  # options, or `mangohud <game>`. Steam's sandbox finds it through
  # extraPackages; Shift_R+F12 toggles it.
  programs.steam.extraPackages = [ pkgs.mangohud ];

  users.users."nexoniarz".packages = with pkgs; [
    mangohud
    prismlauncher
    osu-lazer-bin
  ];
}
