#!/usr/bin/env bash
# Godot's Linux drive enumeration repeatedly scans /etc/mtab. Docker Desktop
# can expose hundreds of bind mounts to WSL, stalling Godot during import.
# Give only affected processes a small mount namespace; leave host mounts alone.
set -euo pipefail

needs_private_mounts=false
if [[ -r /proc/self/mountinfo ]] && grep -q '/mnt/wsl/docker-desktop-bind-mounts/' /proc/self/mountinfo; then
  needs_private_mounts=true
fi

if [[ "$needs_private_mounts" != true ]]; then
  exec "$@"
fi

if ! command -v bwrap >/dev/null 2>&1; then
  echo "WSL Godot runs need bubblewrap; enter the devenv shell or install bubblewrap." >&2
  exit 127
fi

project_dir="$(pwd -P)"
nuget_packages="${NUGET_PACKAGES:-${HOME}/.nuget/packages}"
if [[ -z "${NUGET_PACKAGES:-}" && "${HOME}" == "$project_dir/"* ]]; then
  nuget_packages="$project_dir/.devenv/wsl-nuget/packages"
fi
bash_bin="$(readlink -f "$(command -v bash)")"
env_bin="$(readlink -f "$(command -v env)")"
mkdir -p "$nuget_packages"

safe_path=""
IFS=: read -r -a path_entries <<<"$PATH"
for entry in "${path_entries[@]}"; do
  case "$entry" in
    /nix/store/*/bin | /nix/store/*/sbin)
      if [[ -d "$entry" ]]; then
        safe_path="${safe_path:+$safe_path:}$entry"
      fi
      ;;
  esac
done
if [[ -z "$safe_path" ]]; then
  echo "Could not find Nix tool paths for the WSL mount namespace." >&2
  exit 127
fi

args=(
  bwrap
  --die-with-parent
  --new-session
  --unshare-user
  --unshare-pid
  --unshare-uts
  --unshare-ipc
  --proc /proc
  --dev /dev
  --tmpfs /tmp
  --dir /nix
  --ro-bind /nix/store /nix/store
  --dir /bin
  --symlink "$bash_bin" /bin/sh
  --dir /usr
  --dir /usr/bin
  --symlink "$env_bin" /usr/bin/env
  --dir /etc
  --ro-bind /etc/passwd /etc/passwd
  --ro-bind /etc/group /etc/group
  --ro-bind /etc/hosts /etc/hosts
  --ro-bind /etc/resolv.conf /etc/resolv.conf
  --ro-bind /etc/nsswitch.conf /etc/nsswitch.conf
  --ro-bind /etc/os-release /etc/os-release
  --symlink /proc/self/mounts /etc/mtab
  --dir /run
  # NixOS publishes active Mesa/OpenGL drivers here. Expose only this path so
  # WSLg can create graphics contexts without inheriting all of /run.
  --ro-bind-try /run/opengl-driver /run/opengl-driver
  --dir /etc/ssl
  --ro-bind /etc/ssl/certs /etc/ssl/certs
  --dir /home
  --tmpfs /home/agent
  --dir /home/agent/.config
  --dir /home/agent/.cache
  --dir /home/agent/.dotnet
  --dir /home/agent/.local
  --dir /home/agent/.local/share
  --dir /home/agent/.runtime
  --dir /home/agent/.nuget
  --dir /home/agent/.nuget/packages
  --bind "$nuget_packages" /home/agent/.nuget/packages
  --bind "$project_dir" /workspace
  --chdir /workspace
  --clearenv
  --setenv HOME /home/agent
  --setenv DOTNET_CLI_HOME /home/agent/.dotnet
  --setenv NUGET_PACKAGES /home/agent/.nuget/packages
  --setenv XDG_CONFIG_HOME /home/agent/.config
  --setenv XDG_CACHE_HOME /home/agent/.cache
  --setenv XDG_DATA_HOME /home/agent/.local/share
  --setenv TMPDIR /tmp
  --setenv PATH "$safe_path"
  --setenv DOTNET_CLI_TELEMETRY_OPTOUT 1
  --setenv DOTNET_NOLOGO 1
)
if [[ -d /tmp/.X11-unix ]]; then
  args+=(--dir /tmp/.X11-unix --bind /tmp/.X11-unix /tmp/.X11-unix)
fi
if [[ -d /etc/static ]]; then
  args+=(--ro-bind /etc/static /etc/static)
fi
if [[ -d /etc/fonts ]]; then
  args+=(--ro-bind /etc/fonts /etc/fonts)
fi

for name in DOTNET_ROOT SSL_CERT_FILE NIX_SSL_CERT_FILE GODOT_BIN LD_LIBRARY_PATH FONTCONFIG_FILE FONTCONFIG_PATH LIBGL_ALWAYS_SOFTWARE GALLIUM_DRIVER VK_DRIVER_FILES VK_ICD_FILENAMES HTTP_PROXY HTTPS_PROXY ALL_PROXY NO_PROXY http_proxy https_proxy all_proxy no_proxy; do
  if [[ -n "${!name:-}" ]]; then
    args+=(--setenv "$name" "${!name}")
  fi
done

if [[ -n "${DISPLAY:-}" ]]; then
  args+=(--setenv DISPLAY "$DISPLAY")
fi
if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
  wayland_socket="$WAYLAND_DISPLAY"
  if [[ "$wayland_socket" != /* ]]; then
    wayland_socket="${XDG_RUNTIME_DIR:-}/$wayland_socket"
  fi
  if [[ -S "$wayland_socket" ]]; then
    wayland_name="${wayland_socket##*/}"
    args+=(--bind "$wayland_socket" "/home/agent/.runtime/$wayland_name")
    args+=(--setenv WAYLAND_DISPLAY "$wayland_name" --setenv XDG_RUNTIME_DIR /home/agent/.runtime)
  fi
fi
if [[ "${PULSE_SERVER:-}" == unix:* ]]; then
  pulse_socket="${PULSE_SERVER#unix:}"
  if [[ -S "$pulse_socket" ]]; then
    args+=(--bind "$pulse_socket" /home/agent/.runtime/pulse-server)
    args+=(--setenv PULSE_SERVER unix:/home/agent/.runtime/pulse-server)
  fi
fi
if [[ -n "${XAUTHORITY:-}" && -f "$XAUTHORITY" ]]; then
  args+=(--ro-bind "$XAUTHORITY" /home/agent/.Xauthority --setenv XAUTHORITY /home/agent/.Xauthority)
fi

export_templates="${XDG_DATA_HOME:-${HOME}/.local/share}/godot/export_templates"
if [[ -e "$export_templates" ]]; then
  args+=(--dir /home/agent/.local/share/godot --ro-bind "$export_templates" /home/agent/.local/share/godot/export_templates)
fi

exec "${args[@]}" -- "$@"
