#!/usr/bin/env bash
set -e
if ! command -v unzip > /dev/null 2>&1; then
  echo "Installing unzip via pacman..."
  sudo pacman -Sy --noconfirm unzip
else
  echo "unzip is already installed."
fi

