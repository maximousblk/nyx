{
  lib,
  pkgs,
  modx,
  inputs,
  config,
  umbra,
  ...
}:
{
  imports = [
    ./packages.nix
    ./zeditor.nix
    ./git.nix

    inputs.rex.homeManagerModules.default
    modx.hm.clanker
  ];

  config = {
    optx.clanker = {
      opencode.enable = true;
      claude.enable = true;
      omp = {
        enable = true;
        defaultPreset = "claude";
        memory.backend = "mnemopi";
      };
      pi.enable = true;
      omp-auth.enable = true;
      ollama.enable = true;
    };

    services.rex.enable = true;
    services.rex.extraListen = [ "127.0.0.1:7297" ];
    services.rex.allowAnonymous = true;
    # Go listens with MPTCP by default. WSL mirrored networking routes 127.0.0.1 through Windows,
    # which refuses connections to an MPTCP listener on a fixed port.
    # https://github.com/microsoft/WSL/blob/fb8844bccaba73cf7c2f94c86c0186cee5fdb5e1/src/linux/init/GnsPortTracker.cpp#L619-L628
    services.rex.environment.GODEBUG = "multipathtcp=0";
    programs.rex.sshGuard = false;
    programs.rex.config = ./rex.lua;

    programs.mcp = {
      enable = true;
      servers = {
        gh_grep.url = "https://mcp.grep.app";
        heimdall.url = "https://heimdall.aftershoot.dev/mcp";
        lightpanda = {
          command = lib.getExe pkgs.nur.repos.xddxdd.lightpanda;
          args = [ "mcp" ];
        };
      };
    };

    home.stateVersion = "25.05";

    home.sessionPath = [
      "$HOME/.local/bin"
      "$HOME/bin"
    ];

    home.sessionVariables = {
      EDITOR = "nvim";
      LIBVA_DRIVERS_PATH = "${pkgs.intel-media-driver}/lib/dri";
      DOCKER_HOST = umbra.containerHost;
      CONTAINER_HOST = umbra.containerHost;
      PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig";
    };

    home.shell = {
      enableBashIntegration = true;
      enableFishIntegration = true;
    };

    programs.nix-index-database.comma.enable = true;
    programs.nix-index = {
      enableBashIntegration = false;
    };
    services.ssh-agent.enable = true;

    programs.home-manager.enable = true;
    programs.man.generateCaches = false;
    programs.nix-index.enable = true;
    programs.lazydocker.enable = true;

    programs.herdr = {
      enable = true;

      settings = {
        theme.name = "rose-pine-dawn";
        onboarding = false;
        update.version_check = false;
        update.manifest_check = false;
        session.resume_agents_on_restore = true;
        experimental.pane_history = true;
        keys.prefix = "ctrl+b";
        keys.new_worktree = "prefix+shift+g";
        keys.open_worktree = "prefix+shift+o";
        keys.remove_worktree = "prefix+alt+d";
        keys.previous_workspace = "prefix+shift+left";
        keys.next_workspace = "prefix+shift+right";
        keys.focus_agent = "prefix+alt+1..9";
        terminal.default_shell = "${config.programs.fish.package}/bin/fish";
      };
    };

    programs.sesh = {
      enable = true;
      enableTmuxIntegration = false;
    };

    programs.fzf = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      tmux.enableShellIntegration = true;
    };

    programs.fish = {
      enable = true;
      package = pkgs.fish;

      functions = {
        prompt_hostname = ''
          if test -n "$CONTAINER_ID"
            echo $CONTAINER_ID
          else
            hostname -s
          end
        '';
      };
    };

    programs.tmux = {
      enable = true;
      shell = "${config.programs.fish.package}/bin/fish";
      terminal = "tmux-256color";
      historyLimit = 100000;

      plugins = with pkgs; [
        {
          plugin = tmuxPlugins.rose-pine;
          extraConfig = "set -g @rose_pine_variant 'main'";
        }
        tmuxPlugins.better-mouse-mode
      ];

      extraConfig = ''
        set -s escape-time 0
        setw -g mode-keys vi
        set-option -g mouse on

        bind-key "^k" display-popup -E -w 40% "sesh connect \"$(
         sesh list -i | gum filter --limit 1 --no-sort --fuzzy --placeholder 'Pick a sesh' --height 50
        )\""
      '';
    };

    programs.bash = {
      enable = true;

      historyControl = [ "ignoreboth" ];
      historySize = 1000;
      historyFileSize = 2000;

      shellOptions = [ "histappend" ];

      shellAliases = {
        ls = "ls --color=auto";
        grep = "grep --color=auto";
        fgrep = "fgrep --color=auto";
        egrep = "egrep --color=auto";
      };

      profileExtra = ''
        if [ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
          . "$HOME/.nix-profile/etc/profile.d/nix.sh"
        fi
      '';

      initExtra = ''
        command_not_found_handle() {
          comma --print-packages "$@"
          return $?
        }
      '';
    };

    programs.zoxide = {
      enable = true;
      options = [ "--cmd cd" ];
      enableFishIntegration = true;
      enableBashIntegration = true;
    };

    fonts.fontconfig.enable = true;
  };
}
