#!/usr/bin/env bash
set -e
if ! command -v unzip > /dev/null 2>&1; then
  echo "Installing unzip via zypper..."
  sudo zypper install -y unzip
else
  echo "unzip is already installed."
fi

