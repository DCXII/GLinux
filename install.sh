#!/usr/bin/env bash
set -e
if [[ -f /etc/os-release ]]; then
  . /etc/os-release
  case "$ID" in
    ubuntu|debian)
      exec "$(dirname "$0")/install-debian.sh"
      ;;
    fedora|rhel|centos)
      exec "$(dirname "$0")/install-fedora.sh"
      ;;
    arch|manjaro)
      exec "$(dirname "$0")/install-arch.sh"
      ;;
    suse|opensuse)
      exec "$(dirname "$0")/install-opensuse.sh"
      ;;
    alpine)
      exec "$(dirname "$0")/install-alpine.sh"
      ;;
    *)
      echo "Unsupported distro: $ID. Please install unzip manually."
      exit 1
      ;;
  esac
else
  echo "Cannot determine OS. Please install unzip manually."
  exit 1
fi

