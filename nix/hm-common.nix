{
  pkgs,
  config,
  lib,
  inputs,
  inputs',
  ...
}:
let
  ln = config.lib.jv.ln;
in
{
  imports = [
    ./hm-agents.nix
    inputs.quil.homeModules.default
  ];

  lib.jv.ln =
    path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/etc/${toString path}";

  nixpkgs.config.allowUnfree = true;

  home.stateVersion = "24.05";
  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    # using determinate nix now
    # nixVersions.nix_2_28
    cachix

    # utils
    git
    gh
    jujutsu
    wget
    htop
    jq
    duckdb
    fd
    eza
    ripgrep
    # GNU userland throughout, as project devshells have it, so `sed` agrees
    # with `cp` in every shell.
    coreutils
    gnused
    gawk
    findutils
    gnugrep
    gnutar
    diffutils
    abduco
    numbat
    xh
    imagemagick # convert command useful for image previews in nvim
    difftastic

    # compilers
    clang
    cargo
    bun
    typescript
    lua-language-server
    stylua
    ghidra-bin

    tinymist # typst-lsp
    websocat # typst-preview nvim plugin dep

    # TODO: fix this somehow overriding the PATH of flakes in devshell..
    # zig

    inputs'.neovim-nightly-overlay.packages.default
    (inputs'.helix.packages.default.override {
      # 403 from codeberg when fetching spade grammar src
      includeGrammarIf = grammar: grammar.name != "spade";
    })

    # inputs'.nixpkgs-master.legacyPackages.radare2
    # # TODO make this conditional on darwin
    # (inputs'.nixpkgs-master.legacyPackages.radare2.overrideAttrs (prev: {
    #   mesonFlags = prev.mesonFlags ++ [
    #     (lib.mesonOption "cpp_args" "-march=native")
    #     (lib.mesonOption "c_args" "-march=native")
    #   ];
    #   preBuild = ''export NIX_ENFORCE_NO_NATIVE='';
    #   postBuild = ''
    #     pushd $src
    #
    #     find
    #
    #     make -C binr/radare2 macos-sign
    #     make -C binr/radare2 macos-sign-libs
    #
    #     popd
    #
    #     codesign -dv binr/radare2
    #   '' + (prev.postBuild or "");
    # }))
    pkg-config
    zlib
    zlib.dev

    mpv
    # https://github.com/NixOS/nixpkgs/issues/450042
    # inputs'.nixpkgs-gtk-unbroken.legacyPackages.thunderbird
    thunderbird
    obsidian
    # native-comp broken on macos 15.4:
    # https://github.com/NixOS/nixpkgs/issues/395169
    # inputs'.emacs-overlay.packages.emacs-unstable
    # Mailutils 3.21 fails its "ali: group name" test on this Darwin build.
    (emacs.override { withMailutils = !stdenv.hostPlatform.isDarwin; })
    kakoune
    kakoune-lsp

    # (nerdfonts.override { fonts = [ "Monaspace" ]; })
    nerd-fonts.monaspace
    nerd-fonts.jetbrains-mono
    nerd-fonts.intone-mono
    nerd-fonts.commit-mono
  ];

  home.sessionVariables = {
    EDITOR = "hx";
    SHELL = "${pkgs.fish}/bin/fish";
  };

  home.shellAliases = {
    ls = "eza";
  };

  # programs.alacritty = {
  #   enable = true;
  #   settings = {
  #     terminal.shell = "${pkgs.fish}/bin/fish";
  #     font = {
  #       normal.family = "MonaspiceKr Nerd Font";
  #       size = 14.0;
  #     };
  #     window = lib.mkMerge [
  #       (lib.mkIf pkgs.stdenv.isDarwin {
  #         option_as_alt = "Both";
  #         decorations = "Buttonless";
  #       })
  #       {
  #         blur = true;
  #         opacity = 0.9;
  #       }
  #     ];
  #     colors = {
  #       # Default colors
  #       primary = {
  #         background = "#000000";
  #         foreground = "#EBEBEB";
  #       };
  #
  #       # Normal colors
  #       normal = {
  #         black = "#0d0d0d";
  #         red = "#FF301B";
  #         green = "#A0E521";
  #         yellow = "#FFC620";
  #         blue = "#1BA6FA";
  #         magenta = "#8763B8";
  #         cyan = "#21DEEF";
  #         white = "#EBEBEB";
  #       };
  #
  #       # Bright colors
  #       bright = {
  #         black = "#6D7070";
  #         red = "#FF4352";
  #         green = "#B8E466";
  #         yellow = "#FFD750";
  #         blue = "#1BA6FA";
  #         magenta = "#A578EA";
  #         cyan = "#73FBF1";
  #         white = "#FEFEF8";
  #       };
  #     };
  #   };
  # };

  programs.tmux = {
    enable = true;
    prefix = "C-b";
    baseIndex = 1;
    reverseSplit = true;
    escapeTime = 0;
    focusEvents = true;
    historyLimit = 15000;
    keyMode = "vi";
    mouse = true;
    shell = "${pkgs.fish}/bin/fish";
    terminal = "tmux-256color";
    extraConfig = ''
      set -g status-keys emacs

      set -sa terminal-overrides ',xterm-256color:RGB,alacritty*:RGB,foot*:RGB,xterm-ghostty:RGB'

      set -g status 'on'
      set -g status-style bg=default,fg=colour255
      set -g status-justify 'left'
      set -g status-right '#{?#{m:*Z*,#F}, zoom,}#(timew > /dev/null && echo " timew:$(timew get dom.active.tag.1)")'
      set -g status-left '#S#[fg=colour255,nobold] | '
      set -g status-left-style fg=colour255,bold

      set -g message-style bg=default,fg=colour255

      set -gw window-status-format '#W'
      set -gw window-status-current-format '#W'
      set -gw window-status-style fg=colour255,bg=default
      set -gw window-status-current-style fg=colour98,bg=default,bold
      set -gw window-status-activity-style fg=colour200,bg=default

      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R

      # == tmux.nvim == #
      is_vim="ps -o state= -o comm= -t '#{pane_tty}' | grep -iqE '^[^TXZ ]+ +(\\S+\\/)?g?\.?(view|n?vim?x?)(-wrapped)?(diff)?$'"

      bind-key -n 'C-h' if-shell "$is_vim" 'send-keys C-h' 'select-pane -L'
      bind-key -n 'C-j' if-shell "$is_vim" 'send-keys C-j' 'select-pane -D'
      bind-key -n 'C-k' if-shell "$is_vim" 'send-keys C-k' 'select-pane -U'
      bind-key -n 'C-l' if-shell "$is_vim" 'send-keys C-l' 'select-pane -R'
      # bind-key -n 'C-n' if-shell "$is_vim" 'send-keys C-n' 'select-window -n'
      # bind-key -n 'C-p' if-shell "$is_vim" 'send-keys C-p' 'select-window -p'

      bind-key -T copy-mode-vi MouseDragEnd1Pane send-keys -X copy-selection -x

      bind-key -T copy-mode-vi 'C-h' select-pane -L
      bind-key -T copy-mode-vi 'C-j' select-pane -D
      bind-key -T copy-mode-vi 'C-k' select-pane -U
      bind-key -T copy-mode-vi 'C-l' select-pane -R
      # bind-key -T copy-mode-vi 'C-n' select-window -n
      # bind-key -T copy-mode-vi 'C-p' select-window -p

      bind -n 'C-M-h' if-shell "$is_vim" 'send-keys C-M-h' 'resize-pane -L 1'
      bind -n 'C-M-j' if-shell "$is_vim" 'send-keys C-M-j' 'resize-pane -D 1'
      bind -n 'C-M-k' if-shell "$is_vim" 'send-keys C-M-k' 'resize-pane -U 1'
      bind -n 'C-M-l' if-shell "$is_vim" 'send-keys C-M-l' 'resize-pane -R 1'

      bind-key -T copy-mode-vi C-M-h resize-pane -L 1
      bind-key -T copy-mode-vi C-M-j resize-pane -D 1
      bind-key -T copy-mode-vi C-M-k resize-pane -U 1
      bind-key -T copy-mode-vi C-M-l resize-pane -R 1

      bind -n 'C-H' if-shell "$is_vim" 'send-keys C-M-h' 'swap-pane -s "{left-of}"'
      bind -n 'C-J' if-shell "$is_vim" 'send-keys C-M-j' 'swap-pane -s "{down-of}"'
      bind -n 'C-K' if-shell "$is_vim" 'send-keys C-M-k' 'swap-pane -s "{up-of}"'
      bind -n 'C-L' if-shell "$is_vim" 'send-keys C-M-l' 'swap-pane -s "{right-of}"'

      bind-key -T copy-mode-vi C-H swap-pane -s "{left-of}"
      bind-key -T copy-mode-vi C-J swap-pane -s "{down-of}"
      bind-key -T copy-mode-vi C-K swap-pane -s "{up-of}"
      bind-key -T copy-mode-vi C-L swap-pane -s "{right-of}"

      # == #

      bind -n M-1 select-window -t 1
      bind -n M-2 select-window -t 2
      bind -n M-3 select-window -t 3
      bind -n M-4 select-window -t 4
      bind -n M-5 select-window -t 5
      bind -n M-6 select-window -t 6
      bind -n M-7 select-window -t 7
      bind -n M-8 select-window -t 8
      bind -n M-9 select-window -t '{end}'
      bind-key -T copy-mode-vi M-1 select-window -t 1
      bind-key -T copy-mode-vi M-2 select-window -t 2
      bind-key -T copy-mode-vi M-3 select-window -t 3
      bind-key -T copy-mode-vi M-4 select-window -t 4
      bind-key -T copy-mode-vi M-5 select-window -t 5
      bind-key -T copy-mode-vi M-6 select-window -t 6
      bind-key -T copy-mode-vi M-7 select-window -t 7
      bind-key -T copy-mode-vi M-8 select-window -t 8
      bind-key -T copy-mode-vi M-9 select-window -t '{end}'

      bind - split-window -v
      bind \\ split-window -h
      bind b set-option -g status
    '';
  };

  programs.zoxide.enable = true;

  programs.btop = {
    enable = true;
    settings = {
      vim_keys = true;
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    # programs.fish.interactiveShellInit installs a hook of its own.
    enableFishIntegration = false;
  };

  assertions = [
    {
      assertion = config.programs.direnv.package.version == "2.38.2";
      message = ''
        __jv_direnv_export_needed in nix/hm-common.nix repeats the reload
        decision of direnv 2.38.2. Compare it with exportCommand in
        internal/cmd/cmd_export.go and FileTime.Check in
        internal/cmd/file_times.go of the new direnv, then update this version.
      '';
    }
  ];

  programs.zsh = {
    enable = true;
    defaultKeymap = "emacs";
    history.ignoreDups = true;
    initContent = "export ZLE_RPROMPT_INDENT=0";
  };

  programs.fish = {
    enable = true;
    shellInit =
      let
        # run the bootstrap file created by the determinate nix installer
        nix-daemon = "/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish";
      in
      ''
        if test -e '${nix-daemon}'
          . '${nix-daemon}'
        end
      '';
    interactiveShellInit = ''
      set fish_greeting # Disable greeting

      # direnv's stock hook forks `direnv export` on every prompt. The
      # handlers below fork it only when direnv would change the environment.
      ${lib.getExe config.programs.direnv.package} hook fish | source
      functions --erase __direnv_export_eval __direnv_export_eval_2

      function __jv_direnv_export
          ${lib.getExe config.programs.direnv.package} export fish | source
          __direnv_update_fish_complete_path
          __jv_direnv_decode_watches
      end

      function __jv_direnv_on_prompt --on-event fish_prompt
          __jv_direnv_export_needed; and __jv_direnv_export

          # A directory change made at the prompt, as alt-left makes, applies
          # at once. A cd inside a running command waits for the next prompt.
          function __jv_direnv_on_cd --on-variable PWD
              __jv_direnv_export
          end
      end

      function __jv_direnv_on_preexec --on-event fish_preexec
          functions --erase __jv_direnv_on_cd
      end
    '';

    # The prompt runs on every RET, so it forks nothing: builtins only.
    functions = {
      # Prints the nearest directory, from $PWD upward, that contains one of
      # the named entries.
      __jv_find_up = ''
        set -l dir $PWD
        while true
            for name in $argv
                if test -e $dir/$name
                    echo $dir
                    return
                end
            end
            test $dir = /; and return 1
            set dir (path dirname $dir)
        end
      '';

      # [user ]<path> [<duration> ]->
      fish_prompt = ''
        set -l last_status $status
        set -l home_pattern '^'(string escape --style=regex -- $HOME)'(?=/|$)'

        if set -q SSH_CONNECTION; or fish_is_root_user
            echo -n "$USER "
        end

        # Inside a repo the path reads dim parents, bold repo root, plain
        # rest: ~/src/ + quil + /src/term.
        if set -l root (__jv_find_up .jj .git)
            set -l parents_and_name \
                (string replace -r -- $home_pattern '~' $root | string split -r -m1 /)
            if set -q parents_and_name[2]
                set_color --dim
                echo -n $parents_and_name[1]/
                set_color normal
            end
            set_color --bold
            echo -n $parents_and_name[-1]
            set_color normal
            echo -n (string sub -s (math (string length -- $root) + 1) -- $PWD)
        else
            echo -n (string replace -r -- $home_pattern '~' $PWD)
        end

        if test $CMD_DURATION -ge 2000
            set -l seconds (math "floor($CMD_DURATION / 1000)")
            set_color --bold yellow
            if test $seconds -ge 60
                echo -n " "(math "floor($seconds / 60)")m(math "$seconds % 60")s
            else
                echo -n " "$seconds"s"
            end
        end

        if test $last_status -eq 0
            set_color --bold blue
        else
            set_color --bold red
        end
        echo -n " -> "
        set_color normal
      '';

      # L when direnv has an allowed .envrc loaded. NL when an .envrc applies
      # here and is not loaded: direnv blocked it, or its hook did not run.
      fish_right_prompt = ''
        if set -q DIRENV_FILE; and set -q __jv_direnv_allowed
            set_color --dim
            echo -n L
        else if set -q DIRENV_FILE; or __jv_find_up .envrc >/dev/null
            set_color --bold red
            echo -n NL
        end
        set_color normal
      '';

      # Succeeds when `direnv export` would change the environment. Repeats
      # the decision of exportCommand in direnv's internal/cmd/cmd_export.go
      # without forking. Any doubt answers yes, which costs one fork.
      __jv_direnv_export_needed = ''
        set -l rc_dir (__jv_find_up .envrc)
        if not set -q DIRENV_FILE
            # Nothing is loaded: direnv loads an .envrc that applies here, or
            # reverts a leftover diff.
            test -n "$rc_dir"; or set -q DIRENV_DIFF
            return
        end
        test -n "$rc_dir"; or return 0
        test "$(path resolve -- $rc_dir)/.envrc" = "$DIRENV_FILE"; or return 0
        test -z "$DIRENV_REQUIRED"; or return 0

        __jv_direnv_decode_watches
        # direnv reloads on an empty watch list too.
        set -q __jv_direnv_present_paths[1]; or return 0
        test "$(path mtime -- $__jv_direnv_present_paths)" = "$__jv_direnv_present_mtimes"
        or return 0
        set -q __jv_direnv_absent_paths[1]
        and test -n "$(path mtime -- $__jv_direnv_absent_paths)"
      '';

      # Unpacks $DIRENV_WATCHES, the files direnv recorded when it loaded the
      # .envrc, into the lists __jv_direnv_export_needed compares against.
      # Forks only when $DIRENV_WATCHES differs from the value last unpacked.
      __jv_direnv_decode_watches = ''
        test "$DIRENV_WATCHES" = "$__jv_direnv_decoded_watches"; and return
        set -g __jv_direnv_decoded_watches $DIRENV_WATCHES
        set -g __jv_direnv_present_paths
        set -g __jv_direnv_absent_paths
        set -e __jv_direnv_allowed
        set -l present_mtimes
        set -q DIRENV_WATCHES; or return

        for watch in (
            ${lib.getExe config.programs.direnv.package} show_dump $DIRENV_WATCHES 2>/dev/null |
                ${lib.getExe pkgs.jq} -r '.[] | [.exists, .modtime, .path] | @tsv'
        )
            set -l exists_mtime_path (string split -m2 \t -- $watch)
            if test $exists_mtime_path[1] = true
                set -a __jv_direnv_present_paths $exists_mtime_path[3]
                set -a present_mtimes $exists_mtime_path[2]
                # direnv records its approval of an .envrc as a file here.
                string match -q '*/direnv/allow/*' -- $exists_mtime_path[3]
                and set -g __jv_direnv_allowed
            else
                set -a __jv_direnv_absent_paths $exists_mtime_path[3]
            end
        end
        set -g __jv_direnv_present_mtimes "$(string join \n -- $present_mtimes)"

        if not set -q __jv_direnv_present_paths[1]
            echo "direnv: cannot read the watch list; exporting on every prompt" >&2
        end
      '';
    };
  };

  # TODO: install ghostty here. check out the ghostty support in home-manager

  programs.fzf = {
    enable = true;
    defaultOptions = [
      "--preview-window border-rounded"
      "--layout reverse"
      "--exact" # turn off fuzzy matching
      "--color 16"
    ];
  };

  # `quil` is a link to the build `zig build self` last made current.
  programs.quil.enable = true;
  # fish's C-r picks history with `quil pick`, replacing fzf's.
  programs.quil.enableFishIntegration = true;
  # M-j shows `quil log` in the prompt's place.
  programs.quil.fishBindings."alt-j" = "quil_look_widget log";

  programs.git = {
    enable = true;
    settings = {
      user.name = "Javier A. Pollak";
      user.email = "javi.po.123@gmail.com";
      fetch.parallel = 0;
      push.autoSetupRemote = true;
      push.default = "current";
      branch.autoSetupMerge = "inherit";
      init.defaultBranch = "master";
      submodule.recurse = true;
      branch.sort = "-committerdate";
      url."git@github.com:n1xyz/" = {
        insteadOf = "https://github.com/n1xyz/";
      };
    };
    ignores = [
      ".DS_STORE"
      ".DS_Store"
      ".direnv/"
      ".envrc"
      ".claude/"
      ".agents/"
      ".agent/"
    ];
  };

  # Need to impure-symlink since lazy.lock needs to be writeable, but
  # store is read-only.
  xdg.configFile."nvim".source = ln "nvim";
  xdg.configFile."kak".source = ln "kak";
  xdg.configFile."helix".source = ln "helix";
  xdg.configFile."emacs".source = ln "emacs";
  xdg.configFile."home-manager.conf".text = ''
    command = ${config.home.sessionVariables.SHELL}
  '';
  xdg.configFile."ghostty".source = ln "ghostty";
}
