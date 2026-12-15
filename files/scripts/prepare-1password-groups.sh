#!/usr/bin/env bash
set -euo pipefail

# Package scriptlets allocate these groups from the build container's current
# group database. Remove those build-only allocations so sysusers can create
# the fixed IDs declared by the BlueBuild 1Password installer on first boot.
for group in onepassword-cli onepassword; do
  if grep -qE "^${group}:" /etc/group; then
    groupdel "$group"
  fi
done
