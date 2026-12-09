
{ pkgs, ... }:

let
  runtimePath = pkgs.lib.makeBinPath [
    pkgs.networkmanager
    pkgs.coreutils
    pkgs.gnugrep
    pkgs.gnused
  ];

  syncScript = pkgs.writeShellScript "wg-profile-sync" ''
    set -euo pipefail
    export PATH="${runtimePath}:$PATH"
    shopt -s nullglob

    SOURCE_DIR="/home/saturn/Documents/WG"
    STATE_DIR="/var/lib/wg-profile-sync"

    if [ ! -d "$SOURCE_DIR" ]; then
      echo "Source directory does not exist: $SOURCE_DIR" >&2
      exit 1
    fi

    files=("$SOURCE_DIR"/*.conf)

    if [ "''${#files[@]}" -eq 0 ]; then
      echo "No .conf files found; refusing to remove profiles." >&2
      exit 1
    fi

    mkdir -p "$STATE_DIR"
    temp_dir="$(mktemp -d /run/wg-profile-sync.XXXXXX)"
    trap 'rm -rf "$temp_dir"' EXIT

    declare -A present=()

    for file in "''${files[@]}"; do
      base="$(basename "$file" .conf)"
      interface="wg-$base"
      profile="WG - $base"

      if [ "''${#interface}" -gt 15 ]; then
        echo "Interface name too long: $interface" >&2
        exit 1
      fi

      present["$base"]=1

      hash="$(sha256sum "$file" | cut -d ' ' -f 1)"
      hash_file="$STATE_DIR/$base.sha256"
      old_hash=""

      if [ -f "$hash_file" ]; then
        old_hash="$(cat "$hash_file")"
      fi

      if [ "$hash" = "$old_hash" ] && nmcli -t -f NAME connection show | grep -Fxq "$profile"; then
        echo "Unchanged: $profile"
        continue
      fi

      echo "Synchronizing $profile"

      temp_file="$temp_dir/$interface.conf"
      cp "$file" "$temp_file"
      chmod 600 "$temp_file"

      import_output="$(nmcli connection import type wireguard file "$temp_file")"
      echo "$import_output"

      uuid="$(printf '%s\n' "$import_output" | grep -oE '[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}' | tail -n 1)"

      if [ -z "$uuid" ]; then
        echo "Could not determine imported connection UUID for $file" >&2
        exit 1
      fi

      nmcli connection modify "$uuid" \
        connection.id "$profile" \
        connection.interface-name "$interface" \
        connection.autoconnect no

      while IFS= read -r old_uuid; do
        [ -z "$old_uuid" ] && continue
        [ "$old_uuid" = "$uuid" ] && continue
        nmcli connection delete "$old_uuid"
      done < <(nmcli -g connection.uuid connection show "$profile" 2>/dev/null || true)

      printf '%s\n' "$hash" > "$hash_file"
      chmod 600 "$hash_file"
    done

    while IFS=: read -r name uuid; do
      case "$name" in
        "WG - "*)
          base="''${name#WG - }"
          if [ -z "''${present[$base]+x}" ]; then
            echo "Removing obsolete profile: $name"
            nmcli connection delete "$uuid"
            rm -f "$STATE_DIR/$base.sha256"
          fi
          ;;
      esac
    done < <(nmcli -t -f NAME,UUID connection show)

    nmcli connection delete wg-proton 2>/dev/null || true

    echo "WireGuard profile synchronization complete."
  '';
in
{
  systemd.services.wg-profile-sync = {
    description = "Synchronize WireGuard profiles with NetworkManager";
    wantedBy = [ "multi-user.target" ];
    after = [ "NetworkManager.service" ];
    wants = [ "NetworkManager.service" ];

    serviceConfig = {
      Type = "oneshot";
      User = "root";
      StateDirectory = "wg-profile-sync";
      ExecStart = syncScript;
    };
  };

  systemd.timers.wg-profile-sync = {
    description = "Periodically synchronize WireGuard profiles";
    wantedBy = [ "timers.target" ];

    timerConfig = {
      OnBootSec = "45s";
      OnUnitActiveSec = "60s";
      Unit = "wg-profile-sync.service";
    };
  };
}

