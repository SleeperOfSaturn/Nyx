
{ config, pkgs, ... }:

{
  # Zsh
  programs.zsh = {
    enable = true;
    enableCompletion = true;

    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;

    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
    ];

    shellAliases = {
      # Files and navigation
      ls = "eza --group-directories-first";
      ll = "eza -lah --group-directories-first";
      la = "eza -la --group-directories-first";
      cat = "bat --paging=never";
      grep = "rg";
      find = "fd";

      # System inspection
      df = "duf";
      du = "dust";
      ps = "procs";

      # Convenience
      cls = "clear";
      c = "clear";
      fuckoff = "shutdown now";
    };

    # Shared shell configuration
    shellInit = ''
      # History
      HISTFILE="$HOME/.zsh_history"
      HISTSIZE=100000
      SAVEHIST=100000

      setopt APPEND_HISTORY
      setopt SHARE_HISTORY
      setopt HIST_IGNORE_DUPS
      setopt HIST_IGNORE_ALL_DUPS
      setopt HIST_SAVE_NO_DUPS
      setopt HIST_EXPIRE_DUPS_FIRST
      setopt HIST_REDUCE_BLANKS
      setopt HIST_IGNORE_SPACE
      setopt EXTENDED_HISTORY
      setopt HIST_FCNTL_LOCK

      # General behaviour
      setopt AUTO_CD
      setopt INTERACTIVE_COMMENTS
      setopt NO_BEEP
      setopt CORRECT
      setopt TRANSIENT_RPROMPT

      # Completion cache
      mkdir -p "$HOME/.cache/zsh"

      # HTTP defaults
      export UA="Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0"

      typeset -ga HDRS
      HDRS=(
        -A "$UA"
        -H "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8"
        -H "Accept-Language: en-US,en;q=0.5"
      )

      export LOG="$PWD/requests.log"

      # Tor SOCKS5 endpoint
      export TOR="127.0.0.1:9050"

      # Internal request logger
      _probe() {
        local label="$1"
        local url="$2"
        shift 2

        local out result curl_status http_code elapsed size digest

        out="$(mktemp)" || return 1

        result=$(curl -sS \
          "''${HDRS[@]}" \
          "$@" \
          -o "$out" \
          -w '%{http_code}\t%{time_total}' \
          "$url" 2>/dev/null)

        curl_status=$?

        if (( curl_status == 0 )); then
          http_code="''${result%%$'\t'*}"
          elapsed="''${result#*$'\t'}"
        else
          http_code="ERR:$curl_status"
          elapsed="N/A"
        fi

        size="$(wc -c < "$out" | tr -d ' ')"
        digest="$(sha256sum "$out" | cut -c1-12)"

        printf '[%s] %-6s %-4s %8s bytes %8s s SHA256:%s %s\n' \
          "$(date '+%F %T')" \
          "$label" \
          "$http_code" \
          "$size" \
          "$elapsed" \
          "$digest" \
          "$url" | tee -a "$LOG"

        rm -f "$out"

        return "$curl_status"
      }

      # Direct HTTP request
      probe() {
        if (( $# != 1 )); then
          echo "Usage: probe URL" >&2
          return 2
        fi

        _probe DIRECT "$1"
      }

      # HTTP request through Tor
      probe-tor() {
        if (( $# != 1 )); then
          echo "Usage: probe-tor URL" >&2
          return 2
        fi

        _probe TOR "$1" --socks5-hostname "$TOR"
      }

      # Regular curl through Tor
      curl-tor() {
        curl --socks5-hostname "$TOR" "''${HDRS[@]}" "$@"
      }

      # Desktop proxy controls
      tor-on() {
        sudo systemctl start tor || return 1
        gsettings set org.gnome.system.proxy mode 'manual'
        echo "Tor enabled; desktop SOCKS5 proxy active."
      }

      tor-off() {
        sudo systemctl stop tor || return 1
        gsettings set org.gnome.system.proxy mode 'none'
        echo "Tor disabled; desktop proxy disabled."
      }

      tor-status() {
        printf 'Tor service: '
        systemctl is-active tor

        printf 'Desktop proxy: '
        gsettings get org.gnome.system.proxy mode
      }
    '';

    interactiveShellInit = ''
      # Completion behaviour
      zstyle ':completion:*' menu select
      zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
      zstyle ':completion:*' group-name ""
      zstyle ':completion:*' verbose yes
      zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
      zstyle ':completion:*' use-cache yes
      zstyle ':completion:*' cache-path "$HOME/.cache/zsh"

      # FZF integration
      eval "$(fzf --zsh)"

      # Keybindings
      bindkey '^R' fzf-history-widget
      bindkey '^[[A' up-line-or-search
      bindkey '^[[B' down-line-or-search

      # Transient Starship prompt
      # Starship renders the compact profile for completed commands.
      autoload -Uz add-zle-hook-widget

      _starship_transient_prompt() {
        PROMPT='$(starship prompt --profile transient)'
        RPROMPT=''
        zle .reset-prompt
      }

      add-zle-hook-widget zle-line-finish _starship_transient_prompt

      # Greeting
      if command -v pfetch >/dev/null 2>&1; then
        pfetch
      fi

      # Command correction
      if command -v pay-respects >/dev/null 2>&1; then
        eval "$(pay-respects zsh --alias thefuck)"
      fi
    '';
  };

  # Starship prompt
  programs.starship = {
    enable = true;

    settings = {
      command_timeout = 4000;
      add_newline = false;

      format = "$username$hostname$directory $fill $all $time$line_break$character";

      character = {
        success_symbol = "[@](bold green)";
        error_symbol = "[@](bold red)";
        vimcmd_symbol = "[@](bold blue)";
      };

      fill = {
        symbol = "─";
        style = "dimmed";
      };

      username = {
        style_user = "bold blue";
        style_root = "bold red";
        format = "[$user]($style)";
        show_always = false;
      };

      hostname = {
        ssh_only = true;
        style = "blue";
        format = "[@$hostname]($style)";
        disabled = false;
      };

      directory = {
        truncation_length = 4;
        truncate_to_repo = true;
        truncation_symbol = "…/";
        style = "cyan";
        format = "[$path]($style)";
        read_only = " 󰌾";
        read_only_style = "dimmed white";
      };

      shell.disabled = true;

      time = {
        disabled = false;
        time_format = "%F %T";
        style = "dimmed white";
        format = "[$time]($style)";
      };

      cmd_duration = {
        min_time = 10000;
        style = "dimmed white";
        format = "[⏱ $duration]($style)";
      };

      git_branch = {
        symbol = "git ";
        style = "yellow";
        format = "[$symbol$branch]($style)";
      };

      git_status = {
        style = "white";
        format = "([$all_status$ahead_behind]($style))";

        conflicted = "≠";
        ahead = "⇡";
        behind = "⇣";
        diverged = "⇕";
        untracked = "?";
        stashed = "$";
        modified = "!";
        staged = "+";
        renamed = "»";
        deleted = "✘";
      };

      git_commit = {
        style = "dimmed white";
        format = "[$hash]($style)";
      };

      git_state = {
        style = "dimmed white";
        format = "[$state( $progress_current of $progress_total)]($style)";
      };

      nodejs = {
        symbol = "node ";
        style = "green";
        format = "[$symbol($version )]($style)";
      };

      rust = {
        symbol = "rs ";
        style = "red";
        format = "[$symbol($version )]($style)";
      };

      golang = {
        symbol = "go ";
        style = "cyan";
        format = "[$symbol($version )]($style)";
      };

      python = {
        symbol = "py ";
        style = "yellow";
        format = "[$symbol($version )]($style)";
      };

      aws = {
        symbol = "aws ";
        style = "yellow";
        format = "[$symbol($profile )]($style)";
      };

      gcloud = {
        symbol = "gcp ";
        style = "blue";
        format = "[$symbol($active )]($style)";
      };

      kubernetes = {
        symbol = "k8s ";
        style = "cyan";
        format = "[$symbol($context)]($style)";
      };

      terraform = {
        symbol = "tf ";
        style = "magenta";
        format = "[$symbol($workspace)]($style)";
      };

      package = {
        symbol = "package ";
        style = "yellow";
        format = "[$symbol$version]($style)";
      };

      jobs = {
        symbol = "⚙ ";
        style = "blue";
        format = "[$symbol$number]($style)";
        threshold = 1;
      };

      memory_usage.disabled = true;
      battery.disabled = true;

      shlvl = {
        style = "dimmed white";
        format = "[$shlvl]($style)";
        threshold = 2;
      };

      # Compact prompt shown for completed commands
      profiles.transient = "$character";
    };
  };

  # Make Zsh completion definitions available system-wide
  environment.pathsToLink = [
    "/share/zsh"
  ];

  # CLI tools and shell dependencies
  environment.systemPackages = with pkgs; [
    zsh
    zsh-completions
    zsh-autosuggestions
    zsh-syntax-highlighting
    zsh-fzf-tab

    starship
    fzf
    pfetch
    pay-respects

    eza
    bat
    ripgrep
    fd
    jq
    yq-go

    duf
    dust
    procs

    curl
    tor
  ];
}

