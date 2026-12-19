{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    sbctl
    openssl
    sbsigntool
  ];
}
