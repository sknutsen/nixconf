{
  config,
  inputs,
  pkgs,
  ...
}: {
  home.packages = with pkgs; [
    go
    nodejs
    python3
    zig
  ];
}
