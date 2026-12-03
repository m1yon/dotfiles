{ config, lib, ... }:

{
  services.colima = {
    enable = true;
    profiles.default = {
      isService = true;
      # DOCKER_HOST already selects Colima's socket, so the agent doesn't switch Docker contexts.
      isActive = false;
      setDockerHost = true;
    };
  };

  launchd.agents.colima-default.config = {
    # Without it, Colima writes its Docker context to ~/.docker instead of the config the shell reads.
    EnvironmentVariables.DOCKER_CONFIG = config.home.sessionVariables.DOCKER_CONFIG;

    # Flags, not `settings`: a settings block replaces Colima's whole config file,
    # and Colima reads every key it leaves out as zero.
    ProgramArguments = lib.mkAfter [
      "--cpus"
      "4"
      "--memory"
      "8"
    ];
  };
}
