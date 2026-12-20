{
  users.users.craig = {
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM0nQ0+2/lJ76GQ9a1InSyIZnew6a/HooBERZ/ClsjeT craig@lakitu"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJtoRYkck6xPST9qKYyQWp/k5FadDso//44jrb4yXOX4 JuiceSSH"
    ];
  };

  services.openssh = {
    enable = true;

    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
    };
  };

  security.pam.sshAgentAuth.enable = true;
}
