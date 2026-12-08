{
  config,
  lib,
  pkgs,
  ...
}:

let
  json = pkgs.formats.json { };
in
{
  options.programs.chrome-devtools.settings = lib.mkOption {
    type = json.type;
    default = { };
    description = "Written to cd4a/config.json, which the chrome-devtools CLI daemon and MCP server read.";
  };

  config = {
    programs.chrome-devtools.settings = {
      usageStatistics = false;
      # Adds the heap-snapshot tools, such as compare_heapsnapshots, that the memory-leak-debugging skill needs.
      memoryDebugging = true;
    };

    xdg.configFile."cd4a/config.json".source =
      json.generate "cd4a-config.json" config.programs.chrome-devtools.settings;

    home.packages = [
      (pkgs.writeShellApplication {
        name = "chrome-devtools";
        runtimeInputs = [ pkgs.nodejs ];
        text = ''exec npx -y -p chrome-devtools-mcp@latest chrome-devtools "$@"'';
      })
    ];
  };
}
