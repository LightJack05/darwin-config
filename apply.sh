#!/usr/bin/env bash
set -exo pipefail

cd "$(dirname "$0")"

if [[ -f STATE.env ]]; then
    source STATE.env
fi

if [[ -n "$1" ]]; then
    echo "DARWIN_PROFILE=$1" > STATE.env
    source STATE.env
fi

if [[ -z "$DARWIN_PROFILE" ]]; then
    echo "No profile specified (macos or macos-desktop)."
    exit 1
fi

# Set DOTFILES to a local checkout to build against it instead of the version
# pinned in flake.lock, e.g. to test dotfiles changes before pushing them:
#   DOTFILES=~/dotfiles ./apply.sh
overrides=()
if [[ -n "$DOTFILES" ]]; then
    overrides=(--override-input dotfiles "git+file://$(realpath "$DOTFILES")")
fi

# darwin-rebuild has to run as root; the home-manager profile is applied to
# the user who ran sudo (see flake.nix).
sudo nix --extra-experimental-features "nix-command flakes" \
    run ".#darwin-rebuild" -- switch --flake ".#$DARWIN_PROFILE" --impure "${overrides[@]}"
