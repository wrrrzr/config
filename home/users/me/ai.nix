{ pkgs, lib, ... }:

let
  enable-godot = false;
in
{
  programs.opencode = {
    enable = true;
    enableMcpIntegration = true;
    settings = {
      experimental = {
        disable_paste_summary = true;
      };
      permission = {
        external_directory = {
          "/tmp/*" = "allow";
          "/tmp/**" = "allow";
        };
      };
    };
  };
  programs.mcp = {
    enable = true;
    servers = {
      godot-editor-mcp = lib.mkIf enable-godot {
        enabled = true;
        command = lib.getExe pkgs.uv;
        args = [
          "run"
          "godot-editor-mcp"
        ];
      };
    };
  };
  home.packages = lib.mkIf enable-godot (
    with pkgs;
    [
      godot
    ]
  );
}
