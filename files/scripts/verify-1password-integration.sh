#!/usr/bin/env bash
set -euo pipefail

verify_metadata() {
  local path=$1
  local expected=$2
  local actual

  actual=$(stat -Lc '%u:%g:%a' "$path")
  if [[ "$actual" != "$expected" ]]; then
    printf '%s metadata mismatch: expected %s, got %s\n' \
      "$path" "$expected" "$actual" >&2
    exit 1
  fi
}

verify_sysusers_group() {
  local path=$1
  local group=$2
  local gid=$3

  if ! grep -Fxq "g $group $gid" "$path"; then
    printf '%s must declare group %s with GID %s\n' \
      "$path" "$group" "$gid" >&2
    exit 1
  fi
}

verify_vendor_group_absent() {
  local group=$1

  if grep -qE "^${group}:" /etc/group; then
    printf '/etc/group must not contain build-time group %s\n' "$group" >&2
    exit 1
  fi
}

# The socket trust check compares numeric process credentials. Validate numeric
# ownership so a build-time group name cannot hide a deployment-time GID drift.
verify_metadata /usr/bin/op 0:1600:2755
verify_metadata /opt/1Password/1Password-BrowserSupport 0:1500:2755
verify_sysusers_group /usr/lib/sysusers.d/onepassword-cli.conf onepassword-cli 1600
verify_sysusers_group /usr/lib/sysusers.d/onepassword.conf onepassword 1500
verify_vendor_group_absent onepassword-cli
verify_vendor_group_absent onepassword
