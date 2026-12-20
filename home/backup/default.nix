{
  config,
  lib,
  pkgs,
  ...
}:
let
  restic = pkgs.writeShellApplication {
    name = "restic";
    runtimeInputs = [ pkgs.restic ];
    text = ''
      # shellcheck source=/dev/null
      source "${config.age.secrets."backup.env".path}"
      exec restic "$@"
    '';
  };
in
{
  options.backup = {
    enable = lib.mkEnableOption "backup";
    enableService = lib.mkEnableOption "enableService";
  };

  config = lib.mkIf config.backup.enable {
    home.packages = [ restic ];

    launchd.agents.restic-backup = {
      enable = config.backup.enableService && pkgs.stdenv.hostPlatform.isDarwin;
      config = {
        ProgramArguments = [
          "${pkgs.bash}/bin/bash"
          "-c"
          ''
            ${restic}/bin/restic --cleanup-cache backup \
              --exclude-file ${./excludes.txt} \
              --one-file-system \
              --exclude-caches \
              --exclude-if-present .backupignore \
              ~
          ''
        ];

        StartCalendarInterval = [
          {
            Hour = 11;
            Minute = 0;
          }
        ];

        StandardOutPath = "/tmp/restic.log";
        StandardErrorPath = "/tmp/restic.log";
      };
    };
  };
}
