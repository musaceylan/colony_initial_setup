#!/usr/bin/env bash
set -euo pipefail

APP_NAME="Tailscale Customer Setup"
DEFAULT_HOSTNAME_PREFIX="customer-device"

info() {
  printf '\033[1;34m[INFO]\033[0m %s\n' "$*"
}

ok() {
  printf '\033[1;32m[OK]\033[0m %s\n' "$*"
}

warn() {
  printf '\033[1;33m[WARN]\033[0m %s\n' "$*"
}

fail() {
  printf '\033[1;31m[ERROR]\033[0m %s\n' "$*" >&2
  exit 1
}

have() {
  command -v "$1" >/dev/null 2>&1
}

run_sudo() {
  if [[ "$(id -u 2>/dev/null || echo 1)" == "0" ]]; then
    "$@"
  elif have sudo; then
    sudo "$@"
  else
    fail "sudo is required for this step. Please install sudo or run as an administrator."
  fi
}

detect_os() {
  local kernel
  kernel="$(uname -s)"
  case "$kernel" in
    Linux*) echo "linux" ;;
    Darwin*) echo "macos" ;;
    MINGW*|MSYS*|CYGWIN*) echo "windows" ;;
    *) echo "unknown" ;;
  esac
}

device_name() {
  local base
  base="${TAILSCALE_HOSTNAME:-}"
  if [[ -n "$base" ]]; then
    printf '%s\n' "$base"
    return
  fi

  if have hostname; then
    base="$(hostname | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9-' '-' | sed 's/^-//; s/-$//')"
  fi

  if [[ -z "${base:-}" ]]; then
    base="${DEFAULT_HOSTNAME_PREFIX}"
  fi

  printf '%s\n' "$base"
}

windows_tailscale_exe() {
  local candidates=(
    "/c/Program Files/Tailscale/tailscale.exe"
    "/c/Program Files (x86)/Tailscale/tailscale.exe"
  )
  for candidate in "${candidates[@]}"; do
    if [[ -x "$candidate" ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

macos_tailscale_exe() {
  local candidates=(
    "/Applications/Tailscale.app/Contents/MacOS/Tailscale"
    "/Applications/Tailscale.app/Contents/MacOS/tailscale"
  )
  if have tailscale; then
    command -v tailscale
    return 0
  fi
  for candidate in "${candidates[@]}"; do
    if [[ -x "$candidate" ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

install_linux() {
  info "Installing Tailscale on Linux using the official installer"
  if ! have curl; then
    if have apt-get; then
      run_sudo apt-get update
      run_sudo apt-get install -y curl ca-certificates
    else
      fail "curl is required. Install curl, then rerun this script."
    fi
  fi

  curl -fsSL https://tailscale.com/install.sh | sh
  ok "Tailscale installed"
}

install_macos() {
  if have tailscale; then
    ok "Tailscale CLI already available"
    return
  fi

  if have brew; then
    info "Installing Tailscale on macOS with Homebrew Cask"
    brew install --cask tailscale
    open -a Tailscale || true
    ok "Tailscale app installed"
    return
  fi

  warn "Homebrew was not found."
  warn "Install Tailscale manually from https://tailscale.com/download/mac, then rerun this script."
  fail "Tailscale CLI is not available yet."
}

install_windows() {
  if windows_tailscale_exe >/dev/null 2>&1; then
    ok "Tailscale already installed"
    return
  fi

  if command -v winget.exe >/dev/null 2>&1; then
    info "Installing Tailscale on Windows with winget"
    winget.exe install --id Tailscale.Tailscale --source winget --accept-package-agreements --accept-source-agreements
  elif command -v choco.exe >/dev/null 2>&1; then
    info "Installing Tailscale on Windows with Chocolatey"
    choco.exe install tailscale -y
  else
    warn "winget/choco was not found."
    warn "Install Tailscale manually from https://tailscale.com/download/windows, then rerun this script in Git Bash."
    fail "Tailscale is not installed."
  fi

  ok "Tailscale installed"
}

tailscale_cmd() {
  case "$(detect_os)" in
    windows)
      windows_tailscale_exe || fail "Tailscale executable not found. Try opening Tailscale once, then rerun this script."
      ;;
    macos)
      macos_tailscale_exe || fail "Tailscale CLI not found. Open the Tailscale app, sign in, then rerun this script if status output is needed."
      ;;
    *)
      command -v tailscale || fail "tailscale command not found after install."
      ;;
  esac
}

start_tailscale_service() {
  case "$(detect_os)" in
    linux)
      if have systemctl; then
        run_sudo systemctl enable --now tailscaled
      else
        warn "systemctl not found. Start tailscaled manually if login fails."
      fi
      ;;
    macos)
      open -a Tailscale || true
      ;;
    windows)
      powershell.exe -NoProfile -Command "Start-Process 'tailscale-ipn:'" >/dev/null 2>&1 || true
      ;;
  esac
}

login_tailscale() {
  local ts hostname up_args
  ts="$(tailscale_cmd)"
  hostname="$(device_name)"
  up_args=(up --hostname "$hostname")

  if [[ "${TAILSCALE_ACCEPT_ROUTES:-}" == "1" ]]; then
    up_args+=(--accept-routes)
  fi

  if [[ -n "${TAILSCALE_AUTHKEY:-}" ]]; then
    info "Using TAILSCALE_AUTHKEY from the environment for non-interactive login"
    up_args+=(--authkey "$TAILSCALE_AUTHKEY")
  else
    info "Starting interactive Tailscale login"
    info "A browser window may open. If a login URL appears in the terminal, open it and sign in."
  fi

  "$ts" "${up_args[@]}"
  ok "Tailscale login step completed"
}

print_summary() {
  local ts ip4 status
  ts="$(tailscale_cmd)"
  ip4="$("$ts" ip -4 2>/dev/null || true)"
  status="$("$ts" status --self 2>/dev/null || "$ts" status 2>/dev/null || true)"

  printf '\n'
  ok "Setup summary"
  printf 'Device name: %s\n' "$(device_name)"
  printf 'Tailscale IPv4: %s\n' "${ip4:-not available yet}"
  printf '\nStatus:\n%s\n' "${status:-status not available yet}"
  cat <<'MESSAGE'

Send your support contact this information only:
- Device name
- Tailscale IPv4 address
- Screenshot or text of the status above

Do NOT send:
- Your Tailscale password
- Any auth key
- Browser cookies
- SSH keys
- Recovery codes
MESSAGE
}

main() {
  local os
  os="$(detect_os)"
  printf '%s\n' "$APP_NAME"
  printf 'Detected OS: %s\n\n' "$os"

  case "$os" in
    linux) install_linux ;;
    macos) install_macos ;;
    windows) install_windows ;;
    *) fail "Unsupported OS. Supported: Ubuntu/Linux, macOS, Windows Git Bash/MSYS." ;;
  esac

  start_tailscale_service
  login_tailscale
  print_summary
}

main "$@"
