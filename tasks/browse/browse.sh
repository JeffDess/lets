#!/usr/bin/env bash
# shellcheck disable=SC2154

open_url() {
  if [[ $(uname -s) == Darwin ]]; then
    open "$1"
  elif [[ -r /proc/version ]] && grep -qi microsoft /proc/version; then
    if command -v powershell.exe &>/dev/null; then
      powershell.exe -NoProfile -NonInteractive -Command \
        "Start-Process '${1//\'/\'\'}'"
    else
      info "powershell.exe not found in PATH: check the WSL interop settings"
      error "Unable to open: $1"
      return 1
    fi
  else
    xdg-open "$1"
  fi
}

info "Opening $url in your browser"
open_url "$url"
