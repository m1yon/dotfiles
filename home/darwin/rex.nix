{
  config,
  nixConfigDir,
  ...
}:

{
  home.file.".config/rex/init.lua" = {
    source = config.lib.file.mkOutOfStoreSymlink "${nixConfigDir}/dotfiles/rex/init.lua";
    force = true;
  };
}
