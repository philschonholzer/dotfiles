{
  flake.modules.homeManager.base = {
    services.espanso = {
      enable = true;
      configs.default.show_notifications = false;
      matches = {
        base = {
          matches = [
            {
              trigger = ":pa";
              replace = "philip.schoenholzer@apptiva.ch";
            }
            {
              trigger = ":ps";
              replace = "philip@schoenholzer.com";
            }
            {
              trigger = ":name";
              replace = "Philip Schönholzer";
            }
            {
              trigger = ":ln";
              replace = "Schönholzer";
            }
            {
              trigger = ":cal15";
              replace = "https://cal.com/phisch/15min";
            }
            {
              trigger = ":cal30";
              replace = "https://cal.com/phisch/30min";
            }
            {
              trigger = ":blush";
              replace = "☺️";
            }
            {
              regex = ":hi(?P<person>.*)\\.";
              replace = "Hi {{person}}!";
            }
          ];
        };
        global_vars = {
          global_vars = [
            {
              name = "currentdate";
              type = "date";
              params = {
                format = "%d.%m.%Y";
              };
            }
            {
              name = "currenttime";
              type = "date";
              params = {
                format = "%R";
              };
            }
          ];
        };
      };
    };
  };

  flake.modules.homeManager.linux =
    { lib, ... }:
    {
      services.espanso.waylandSupport = true;

      # Wait for the session environment before Espanso selects X11 or Wayland.
      systemd.user.services.espanso = {
        Unit = {
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Install.WantedBy = lib.mkForce [ "graphical-session.target" ];
      };
    };
}
