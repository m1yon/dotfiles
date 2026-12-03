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
}
