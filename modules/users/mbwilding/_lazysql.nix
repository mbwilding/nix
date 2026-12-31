{ config, secrets, ... }:

let
  ph = config.programs.onepassword-secrets.placeholder;
  d = secrets.databases.devl;
in
{
  programs.onepassword-secrets.templates.lazysql = {
    path = ".config/lazysql/config.toml";
    content = ''
      [application]
      DefaultPageSize = 300
      DisableSidebar = false
      SidebarOverlay = false
      MaxQueryHistoryPerConnection = 100

      [[database]]
      Name = "Local Dev"
      URL = "postgres://postgres:Developer01@127.0.0.1?sslmode=disable"
      Provider = "postgres"

      [[database]]
      Name = "Devl"
      URL = "postgres://${d.username}:${ph.dbDevlPassword}@${d.host}:${d.port}"
      Provider = "postgres"
    '';
  };
}
