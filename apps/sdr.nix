{ pkgs, ... }:

let
  # Both SDR++ and rtl_433 default to supporting every radio ever made, which
  # drags in UHD (USRP firmware), BladeRF and LimeSuite — ~1.5 GB for
  # hardware we don't own. These overrides cut that down to the RTL-SDR paths.
  # (The RTL-SDR Blog V4 itself is set up in ../hardware/peripherals.nix.)

  soapysdrLean = pkgs.soapysdr.override {
    extraPackages = with pkgs; [
      soapyrtlsdr
      soapyremote
    ];
  };

  rtl433Lean = pkgs.rtl_433.override {
    soapysdr-with-plugins = soapysdrLean;
  };

  # Leaves the RTL-SDR, rtl_tcp, file and network sources on.
  sdrppLean = pkgs.sdrpp.override {
    soapy_source = false;
    bladerf_source = false;
    limesdr_source = false;
    plutosdr_source = false;
    airspy_source = false;
    airspyhf_source = false;
    hermes_source = false;
    rfspace_source = false;
    dragonlabs_source = false;
    spectran_http_source = false;
  };
in
{
  users.users."nexoniarz".packages = [ sdrppLean rtl433Lean ];
}
