{
  config,
  pkgs,
  ...
}:
let
  nixosRebuildHost = pkgs.writeShellApplication {
    name = "nixos-rebuild-host";
    runtimeInputs = [ pkgs.nixos-rebuild ];
    text = ''
      host="$1"

      export NIX_SSHOPTS="-o ForwardAgent=yes"
      nixos-rebuild switch \
        --flake "/etc/nix-darwin#$host" \
        --target-host "$host" --build-host "$host" \
        --no-reexec --elevate=sudo --use-substitutes
    '';
  };
in
{
  programs.ssh.extraConfig = ''
    Host chargin-chuck
      ForwardAgent yes
      User ${config.system.primaryUser}

    Host thwomp
      ForwardAgent yes
      User ${config.system.primaryUser}
  '';

  environment.systemPackages = [ nixosRebuildHost ];
}
