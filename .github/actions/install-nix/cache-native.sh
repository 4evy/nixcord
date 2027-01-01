#!/bin/bash

# Reserve Actions storage for expensive intermediates and VM results
# Release assets already cover portable stores and signed client packages
set -f
for path in $OUT_PATHS; do
  case "${path#*-}" in
  discord-launcher-* | discord-krisp-module | goofcord-modules-* | \
    equicord-phoenix-dependencies | sunbird-dependencies | \
    vm-test-run-discord-phoenix-launch)
    OUT_PATHS="$path" "${0%/*}/post-build-hook" || true
    ;;
  esac
done
