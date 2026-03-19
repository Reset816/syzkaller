#!/usr/bin/env bash
set -euo pipefail

ADB_BIN="${ADB_BIN:-adb}"

args=("$@")
for i in "${!args[@]}"; do
  if [[ "${args[$i]}" == "shell" ]]; then
    before=("${args[@]:0:$i}")
    after=("${args[@]:$((i+1))}")

    if (( ${#after[@]} == 0 )); then
      exec "$ADB_BIN" "${before[@]}" shell su
    fi

    cmd="${after[*]}"
    cmd="${cmd//\'/\'\\\'\'}"
    
    # Use the pattern syzkaller expects
    exec "$ADB_BIN" "${before[@]}" shell "su -c '$cmd'"
  fi
done

exec "$ADB_BIN" "${args[@]}"