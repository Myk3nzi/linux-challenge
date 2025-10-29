#!/usr/bin/env bash
set -euo pipefail

questions=(
  "Give the numeric chmod command to give cheese.txt read and write permissions for all users"
  "Give the symbolic chmod command to give file.txt execute permission for the owner only"
  "Show the command to list hidden files and long details in the current directory"
  "Give the find command to print null-separated paths of all .log files under /var/log"
  "Give the tar command to create a gzip archive logs.tar.gz from the directory logs storing paths relative to logs"
)

patterns=(
  "^(chmod[[:space:]]+666[[:space:]]+cheese\\.txt|chmod[[:space:]]+a\\+rw[[:space:]]+cheese\\.txt)$"
  "^(chmod[[:space:]]+u\\+x[[:space:]]+file\\.txt|chmod[[:space:]]+700[[:space:]]+file\\.txt)$"
  "^(ls[[:space:]]+-la|ls[[:space:]]+-al|ls[[:space:]]+-a[[:space:]]+-l)$"
  "^find[[:space:]]+/var/log[[:space:]]+-type[[:space:]]f[[:space:]]+-name[[:space:]]+'?\"?\\*\\.log'?\"?[[:space:]]+-print0$|^find[[:space:]]+/var/log[[:space:]]+-type[[:space:]]f[[:space:]]+-name[[:space:]]+\\*\\.log[[:space:]]+-print0$"
  "^(tar[[:space:]]+-C[[:space:]]+logs[[:space:]]+-czf[[:space:]]+logs\\.tar\\.gz[[:space:]]+\\.|tar[[:space:]]+-czf[[:space:]]+logs\\.tar\\.gz[[:space:]]+logs)$"
)

norm() {
  local v="$1"
  v="${v%%$'\r'}"
  v="$(printf '%s' "$v" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  printf '%s' "$v"
}

echo
echo "Command-entry quiz — type the correct command to proceed. Ctrl-C to quit."
echo

for i in "${!questions[@]}"; do
  qnum=$((i+1))
  echo "Q$qnum: ${questions[$i]}"
  while true; do
    printf "Enter command: "
    IFS= read -r user || exit 1
    user="$(norm "$user")"
    if [ -z "$user" ]; then
      echo "Empty input — try again."
      continue
    fi
    if printf '%s\n' "$user" | grep -E -q "${patterns[$i]}"; then
      echo "Correct."
      echo
      break
    else
      echo "Incorrect — try again."
    fi
  done
done

echo "All questions answered correctly."
exit 0
