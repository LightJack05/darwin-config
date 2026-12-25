#!/usr/bin/env bash
set -euxo pipefail

cd "$(dirname "$0")"

# Updates all inputs, including the dotfiles (and with them nixpkgs).
nix flake update
./apply.sh
