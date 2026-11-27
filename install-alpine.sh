#!/usr/bin/env bash
set -e
if ! command -v unzip > /dev/null 2>&1; then
  echo "Installing unzip via apk..."
  sudo apk add --no-cache unzip
else
  echo "unzip is already installed."
fi

