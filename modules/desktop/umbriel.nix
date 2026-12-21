{ inputs, ... }:
let
  inherit (inputs) umbriel;
  portalFor = pkgs: umbriel.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-umbriel;
  autoShareFor =
    pkgs:
    pkgs.writeShellApplication {
      name = "umbriel-auto-share";
      runtimeInputs = [
        pkgs.coreutils
        pkgs.jq
      ];
      text = ''
        request=$(cat)
        if selection=$(jq -ce '
          select((.types // []) | index("monitor"))
          | ([.outputs[] | select(.focused == true)][0]
              // (if (.outputs | length) == 1 then .outputs[0] else null end))
          | select(.name | type == "string" and length > 0)
          | {selections: [{kind: "monitor", output: .name}], dynamic: true}
        ' <<< "$request"); then
          printf '%s\n' "$selection"
        else
          # Keep the picker for window-only requests or an ambiguous output.
          exec ${portalFor pkgs}/libexec/umbriel-share-picker <<< "$request"
        fi
      '';
    };
in
{
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      imports = [ umbriel.nixosModules.default ];

      programs.umbriel = {
        enable = true;
        portalPackage = portalFor pkgs;
      };
    };

  flake.modules.homeManager.base = { config, lib, ... }: {
    imports = [ umbriel.homeModules.default ];

    programs.umbriel = {
      enable = true;
      # Active settings from Umbriel's packaged examples/config.toml, with personal overrides.
      settings = {
        include.files = [ ];
        include.optional.files = [ ];

        general = {
          autostart = [
            "noctalia"
            "handy --start-hidden"
          ];
          focus_on_activate = true;
        };

        input = {
          device = [
            {
              name = "Apple MTP multi-touch";
              tap = false;
              disable_while_typing = true;
            }
            {
              name = "ZSA Technology Labs Voyager Touchpad";
              tap = true;
              tap_and_drag = false;
              drag_lock = "off";
              natural_scroll = true;
            }
          ];
          keyboard = {
            layout = "us";
            variant = "altgr-intl";
            numlock_toggle = true;
          };
          touchpad.scroll_factor = 1.5;
          cursor = {
            follows_focus = true;
            hide_when_typing = true;
            hide_timeout_ms = 3000;
          };
          focus = {
            follows_mouse = "sloppy";
            follows_mouse_max_scroll = 0;
          };
        };

        output = {
          "LG Electronics LG ULTRAWIDE 312NTKF9B237" = {
            scale = 1.5;
          };
          "Dell Inc. DELL U3818DW 5KC0398F0RYL" = {
            scale = 1.25;
          };
        };

        appearance = {
          corner_radius = 12;
          shadow = {
            enabled = false;
          };
        };

        workspaces.back_and_forth = true;

        workspace = [
          { name = "Tel"; }
          { name = "Mail"; }
          { name = "Slack"; }
          { name = "Cal"; }
        ];

        overview = {
          zoom = 0.2;
        };

        # Defining this table replaces the built-in bindings.
        keybinds = {
          # Applications and session
          "Mod+D" = "spawn noctalia msg panel-toggle launcher";
          "Mod+T" = "spawn footclient";
          "Mod+B" = "spawn umbriel-focus-or-spawn qutebrowser-work qutebrowser-work";
          "Mod+Shift+B" = "spawn umbriel-focus-or-spawn qutebrowser-private qutebrowser-private";
          "Mod+E" = "spawn ~/open-trello-board";
          "Mod+M" = "spawn trello-tray --toggle";
          "Mod+A" =
            "spawn umbriel-focus-or-spawn dev.opencode footclient --app-id=dev.opencode --title=OpenCode opencode";
          "Mod+Shift+A" = "spawn umbriel-focus-or-spawn chatgpt webapp-chatgpt";
          "Mod+N" = "spawn ~/open-repo";
          "Mod+Shift+N" = "spawn footclient nvim";
          "Mod+I" = "spawn webapp-deepl";
          "Mod+Shift+Q" = "dpms-off";
          "Mod+W" = {
            action = "window-close";
            repeat = false;
          };
          "Mod+Escape" = "session-quit";
          "Mod+Shift+Escape" = {
            action = "shortcuts-inhibit-toggle";
            allow_when_inhibited = true;
            repeat = false;
          };

          # Clipboard and notifications
          "Mod+Shift+C" = "spawn noctalia msg panel-toggle clipboard";
          "Mod+Y" = "spawn noctalia msg panel-toggle control-center notifications";
          "Mod+Shift+Y" = "spawn noctalia msg notification-invoke-latest";
          "Mod+Ctrl+Y" = "spawn noctalia msg notification-clear-active";

          # Mac microphone key (F5 without Fn): press to start or stop recording.
          "XF86AudioMicMute" = {
            action = "spawn handy --toggle-transcription";
            release = "spawn handy --toggle-transcription";
            repeat = false;
          };

          # Hold to record, release to transcribe. Do not toggle on key repeat.
          "F24" = {
            action = "spawn handy --toggle-transcription";
            release = "spawn handy --toggle-transcription";
            repeat = false;
          };
          "Shift+F24" = {
            action = "spawn handy --toggle-post-process";
            release = "spawn handy --toggle-post-process";
            repeat = false;
          };

          # Screenshots
          "Print" = "spawn noctalia msg screenshot-region";
          "Mod+S" = "spawn noctalia msg screenshot-region";
          "Ctrl+Print" = "spawn noctalia msg screenshot-fullscreen";
          "Mod+Ctrl+S" = "spawn noctalia msg screenshot-fullscreen";
          "Shift+Print" = "spawn noctalia msg screenshot-window";
          "Mod+Shift+S" = "spawn noctalia msg screenshot-window";

          # Change or pause an active single-source screen share.
          "Mod+X" = {
            action = "screencast-set-window";
            repeat = false;
          };
          "Mod+Shift+X" = {
            action = "screencast-set-output";
            repeat = false;
          };
          "Mod+Ctrl+X" = {
            action = "screencast-clear";
            repeat = false;
          };

          # Media, volume and brightness, including while locked
          "XF86AudioRaiseVolume" = {
            action = "spawn noctalia msg volume-up";
            allow_when_locked = true;
          };
          "XF86AudioLowerVolume" = {
            action = "spawn noctalia msg volume-down";
            allow_when_locked = true;
          };
          "XF86AudioMute" = {
            action = "spawn noctalia msg volume-mute";
            allow_when_locked = true;
            repeat = false;
          };
          "XF86AudioPlay" = {
            action = "spawn noctalia msg media toggle";
            allow_when_locked = true;
            repeat = false;
          };
          "XF86AudioNext" = {
            action = "spawn noctalia msg media next";
            allow_when_locked = true;
          };
          "XF86AudioPrev" = {
            action = "spawn noctalia msg media previous";
            allow_when_locked = true;
          };
          "XF86MonBrightnessUp" = {
            action = "spawn noctalia msg brightness-up";
            allow_when_locked = true;
          };
          "XF86MonBrightnessDown" = {
            action = "spawn noctalia msg brightness-down";
            allow_when_locked = true;
          };

          # Focus and movement
          "Mod+Left" = "window-focus-left";
          "Mod+Down" = "window-focus-down";
          "Mod+Up" = "window-focus-up";
          "Mod+Right" = "window-focus-right";
          "Mod+H" = "window-focus-left";
          "Mod+J" = "window-focus-or-workspace-down";
          "Mod+K" = "window-focus-or-workspace-up";
          "Mod+L" = "window-focus-right";
          "Mod+F1" = "window-focus-next";
          "Mod+C" = "column-center";
          "Mod+Shift+Left" = "column-move-left";
          "Mod+Shift+Down" = "window-move-or-workspace-down";
          "Mod+Shift+Up" = "window-move-or-workspace-up";
          "Mod+Shift+Right" = "column-move-right";
          "Mod+Shift+H" = "column-move-left";
          "Mod+Shift+J" = "window-move-or-workspace-down";
          "Mod+Shift+K" = "window-move-or-workspace-up";
          "Mod+Shift+L" = "column-move-right";

          # Window state and layout
          "Mod+P" = {
            action = "window-toggle-pinned";
            repeat = false;
          };
          "Mod+Shift+P" = {
            action = "window-focus-switch-floating";
            repeat = false;
          };
          "Mod+F" = {
            action = "window-toggle-maximize";
            repeat = false;
          };
          "Mod+Shift+F" = {
            action = "window-toggle-fullscreen";
            repeat = false;
          };
          "Mod+R" = "window-cycle-primary-extent";
          "Mod+Shift+R" = "window-cycle-primary-extent-back";
          "Mod+Comma" = "window-modify-primary-extent -0.1";
          "Mod+Period" = "window-modify-primary-extent 0.1";
          "Mod+WheelUp" = "window-focus-left";
          "Mod+WheelDown" = "window-focus-right";
          "Mod+O" = {
            action = "overview-toggle";
            repeat = false;
          };

          # Select workspace positions explicitly; bare numbers are workspace names.
          "Mod+1" = "workspace-switch --index 1";
          "Mod+2" = "workspace-switch --index 2";
          "Mod+3" = "workspace-switch --index 3";
          "Mod+4" = "workspace-switch --index 4";
          "Mod+5" = "workspace-switch --index 5";
          "Mod+6" = "workspace-switch --index 6";
          "Mod+7" = "workspace-switch --index 7";
          "Mod+8" = "workspace-switch --index 8";
          "Mod+9" = "workspace-switch --index 9";
          "Mod+Shift+1" = "window-move-to-workspace --index 1";
          "Mod+Shift+2" = "window-move-to-workspace --index 2";
          "Mod+Shift+3" = "window-move-to-workspace --index 3";
          "Mod+Shift+4" = "window-move-to-workspace --index 4";
          "Mod+Shift+5" = "window-move-to-workspace --index 5";
          "Mod+Shift+6" = "window-move-to-workspace --index 6";
          "Mod+Shift+7" = "window-move-to-workspace --index 7";
          "Mod+Shift+8" = "window-move-to-workspace --index 8";
          "Mod+Shift+9" = "window-move-to-workspace --index 9";

          # Scratchpad
          "Mod+Shift+Space" = {
            action = "window-move-to-scratchpad";
            repeat = false;
          };
          "Mod+Space" = "scratchpad-toggle";
          "Mod+Ctrl+Space" = {
            action = "window-restore-from-scratchpad";
            repeat = false;
          };
          "Mod+Tab" = "scratchpad-focus-next";
        };

        layout = {
          gap = 8;
          struts = {
            top = -6;
            left = 32;
            right = 32;
          };
          extent_presets = [
            0.333
            0.5
            0.667
          ];
          scrolling.default_extent_fraction = 0.5;
        };

        window_rule = [
          { blur = true; }
          {
            match.app_id = "Bitwarden";
            block_capture = true;
          }
          {
            match.is_cast_target = true;
            border_width = 2;
            border_color_focused = "#f38ba8";
            border_color_unfocused = "#f38ba8";
          }
          {
            match.app_id = "^dev.noctalia.Noctalia$";
            default_floating = true;
            default_floating_size_px = {
              width = 1020;
              height = 900;
            };
          }
          {
            match.app_id = "^dev.noctalia.UmbrielSharePicker$";
            default_floating = true;
            default_floating_size_px = {
              width = 800;
              height = 600;
            };
          }
          {
            match.title = "^(Picture-in-Picture|Picture in picture)$";
            default_floating = true;
            default_maximize = false;
            default_position = {
              x = 20;
              y = 20;
              anchor = "bottom_right";
            };
          }
          {
            match.title = "^notificationtoasts_.+_desktop";
            default_position = {
              x = 0;
              y = 0;
              anchor = "bottom_right";
            };
            default_focused = false;
            default_pinned = true;
          }
        ];

        layer_rule = [
          # Umbriel has no layer capture-exclusion rule for Noctalia notifications yet.
          {
            match.namespace = ''^noctalia-(bar-[^"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^"]*)$'';
            blur = true;
            blur_ignore_alpha = 0.5;
            blur_popups = true;
          }
          {
            match.namespace = ''^noctalia-bar-[^"]+$'';
            blur = false;
            blur_popups = false;
          }
          {
            match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
            blur_optimized = false;
          }
        ];

        hot_corners.top_left = {
          enabled = true;
          delay_ms = 500;
          action = "overview-open";
        };
      };
    };
  };

  # User portal configuration replaces the system file, including its defaults.
  # Keep Umbriel available when other modules add interface-specific backends.
  flake.modules.homeManager.linux =
    { pkgs, ... }:
    {
      xdg.portal.config.umbriel.default = [
        "umbriel"
        "gtk"
      ];

      # Automatically approves monitor capture requests from any portal client.
      xdg.configFile."xdg-desktop-portal-umbriel/config.toml".text = ''
        [screencast]
        chooser_cmd = "${autoShareFor pkgs}/bin/umbriel-auto-share"
      '';
    };

  flake.modules.homeManager.genericLinux =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      portal = portalFor pkgs;
    in
    {
      xdg.portal = {
        enable = true;
        extraPortals = [
          portal
          pkgs.xdg-desktop-portal-gtk
        ];
        config.umbriel = {
          "org.freedesktop.impl.portal.ScreenCast" = [ "umbriel" ];
          "org.freedesktop.impl.portal.Screenshot" = [ "umbriel" ];
          "org.freedesktop.impl.portal.InputCapture" = [ "umbriel" ];
        };
      };

      # Fedora's session bus does not discover activation files in the Nix profile.
      xdg.dataFile."dbus-1/services/org.freedesktop.impl.portal.desktop.umbriel.service".source =
        "${portal}/share/dbus-1/services/org.freedesktop.impl.portal.desktop.umbriel.service";

      # The upstream Home Manager module does not register the session's systemd units.
      xdg.configFile =
        lib.genAttrs
          [
            "systemd/user/umbriel.service"
            "systemd/user/umbriel-session.target"
            "systemd/user/umbriel-shutdown.target"
          ]
          (name: {
            source = "${config.programs.umbriel.package}/lib/${name}";
          })
        // {
          # Keep the compositor running during Home Manager switches to avoid losing the session.
          # Binary updates take effect on the next login; settings still reload live.
          "systemd/user/umbriel.service.d/override.conf".text = ''
            [Unit]
            X-SwitchMethod=keep-old
          '';

          "systemd/user/xdg-desktop-portal-umbriel.service".source =
            "${portal}/lib/systemd/user/xdg-desktop-portal-umbriel.service";

          # Fedora's frontend does not support Home Manager's portal discovery variable.
          "systemd/user/xdg-desktop-portal.service.d/override.conf".text = ''
            [Service]
            ExecStart=
            ExecStart=${pkgs.xdg-desktop-portal}/libexec/xdg-desktop-portal
            Environment="NIX_XDG_DESKTOP_PORTAL_DIR=${config.home.profileDirectory}/share/xdg-desktop-portal/portals"
          '';
        };
    };

}
