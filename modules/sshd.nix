{ user-name, ... }:
{
  services.openssh = {
    enable = true;
    settings = {
      AllowUsers = [ user-name ];
      PermitRootLogin = "no";
      PasswordAuthentication = true;
    };
  };
}
