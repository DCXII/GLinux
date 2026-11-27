#!/usr/bin/env bash
set -e
if ! command -v unzip > /dev/null 2>&1; then
  echo "Installing unzip via apt..."
  sudo apt-get update
  sudo apt-get install -y unzip
else
  echo "unzip is already installed."
fi

