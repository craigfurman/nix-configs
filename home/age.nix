{ config, ... }:
{
  age = {
    secrets = {
      "backup.env".file = ../secrets/backup.env.age;
    };

    identityPaths = [ "${config.home.homeDirectory}/.age/home-manager.txt" ];
  };
}
