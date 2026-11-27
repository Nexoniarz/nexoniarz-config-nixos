{ pkgs, ... }:

# Small scripts from ./scripts, plus the NexoPass window (built in
# ../pkgs/nexopass-gui).
let
  vaultToggle = pkgs.writeShellScriptBin "vault-toggle" (builtins.readFile ./scripts/vault-toggle.sh);
  stripMetadata = pkgs.writeShellScriptBin "strip-metadata" (builtins.readFile ./scripts/strip-metadata.sh);
in
{
  environment.systemPackages = with pkgs; [
    gocryptfs
    exiftool
    vaultToggle
    stripMetadata
    nexopass-gui
  ];
}
