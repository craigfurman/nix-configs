{
  users.users.craig = {
    openssh.authorizedKeys.keys = [
      "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBA0SCr7vbGH1Ub1y3VPdt/niwb890RDUgGmp6MgyrdRVFhkHgxS1ddmW+n2ex8sg3v4E/R3NogglRnNofyDmbCnYLkqIJlIToCYhXSctGZC/WhtCmgqkbt+VfXF83FteSA== craig@lakitu"
      "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBOF6VEipnZ1IMLeuUBxl0N+RpKBAfnM8a5jex0ZKLln7eJrDSj+FPVK2COmh7CZyU9Rz4Sh8sDOG1kI72L5NAYC7RTmvYxdbqORttg11WTp7uTiQoT31nMH7U2BZN6D28A== JuiceSSH"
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
