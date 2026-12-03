{ lib, ... }:

{
  services.colima = {
    enable = true;
    profiles.default = {
      isService = true;
      # `docker context use` in the agent would write to ~/.docker, since launchd lacks DOCKER_CONFIG.
      isActive = false;
      setDockerHost = true;
    };
  };

  # Flags, not `settings`: a settings block replaces Colima's whole config file,
  # and Colima reads every key it leaves out as zero.
  launchd.agents.colima-default.config.ProgramArguments = lib.mkAfter [
    "--cpus"
    "4"
    "--memory"
    "8"
  ];
}
