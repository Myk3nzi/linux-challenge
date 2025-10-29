e#!/usr/bin/env bash
set -euo pipefail

# setup_basic_challenge1.sh
# Usage:
#   ./setup_basic_challenge1.sh        # create challenge in ~/basic_challenge_1
#   ./setup_basic_challenge1.sh reset  # remove ~/basic_challenge_1

USER_HOME="$(eval echo "~")"
ROOT="$USER_HOME/basic_challenge_1"

# reset if requested
if [ "${1-}" = "reset" ]; then
  rm -rf "$ROOT"
  echo "Removed $ROOT"
  exit 0
fi

# create dirs
mkdir -p "$ROOT" "$ROOT/level1" "$ROOT/level2" "$ROOT/level3" "$ROOT/level4" "$ROOT/solution"
mkdir -p "$ROOT/.tokens"

# Level contents (data files used by players)
# Level1: hidden file
printf 'open\n' > "$ROOT/level1/.secret_word.txt"
chmod 644 "$ROOT/level1/.secret_word.txt"

# Level2: lines file (53 empty lines)
printf '\n%.0s' {1..53} > "$ROOT/level2/lines_file.txt"
chmod 644 "$ROOT/level2/lines_file.txt"

# Level3: wordlist with duplicate 'cave'
cat > "$ROOT/level3/wordlist.txt" <<'EOF'
apple
banana
cave
delta
echo
cave
foxtrot
golf
hotel
india
EOF
chmod 644 "$ROOT/level3/wordlist.txt"

# Level4: employees.csv
cat > "$ROOT/level4/employees.csv" <<'EOF'
name,email,department,status
Alice,a@x,Engineering,active
Bob,b@x,Sales,active
Carol,c@x,Engineering,active
Dan,d@x,Marketing,active
Eve,e@x,Engineering,active
Frank,f@x,HR,active
Gina,g@x,Engineering,active
Hank,h@x,Sales,active
Ivy,i@x,Engineering,active
Jack,j@x,Engineering,active
EOF
chmod 644 "$ROOT/level4/employees.csv"

# Solution (instructor)
cat > "$ROOT/solution/final_code.txt" <<'EOF'
CODE assembled: open + 53 + cave + 7
EOF
chmod 600 "$ROOT/solution/final_code.txt"

# Create unlock scripts that echo the next level prompt (no README files)
cat > "$ROOT/unlock-level2" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
read -r -p "Enter answer for Level 1 (or type give-up): " ans
case "$(printf "%s" "$ans" | sed -e "s/^[[:space:]]*//" -e "s/[[:space:]]*$//")" in
  give-up)
    echo
    echo "You gave up. CHALLENGE FAILED."
    exit 0
    ;;
  open)
    chmod 750 "$ROOT_DIR/level2"
    echo
    echo "Level 2 unlocked."
    echo "----- Level 2 -----"
    echo "Task: Count the number of lines in the file 'level2/lines_file.txt'."
    echo "Hint: use wc -l or similar tools."
    echo "When you have the answer run: ./unlock-level3"
    exit 0
    ;;
  *)
    echo "Incorrect answer for Level 1."
    exit 2
    ;;
esac
SH

cat > "$ROOT/unlock-level3" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
read -r -p "Enter answer for Level 2 (or type give-up): " ans
case "$(printf "%s" "$ans" | sed -e "s/^[[:space:]]*//" -e "s/[[:space:]]*$//")" in
  give-up)
    echo
    echo "You gave up. CHALLENGE FAILED."
    exit 0
    ;;
  53)
    chmod 750 "$ROOT_DIR/level3"
    echo
    echo "Level 3 unlocked."
    echo "----- Level 3 -----"
    echo "Task: Find the duplicated word in 'level3/wordlist.txt'."
    echo "Hint: try sort and uniq -d or use awk/perl to detect duplicates."
    echo "When you have the answer run: ./unlock-level4"
    exit 0
    ;;
  *)
    echo "Incorrect answer for Level 2."
    exit 2
    ;;
esac
SH

cat > "$ROOT/unlock-level4" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
read -r -p "Enter answer for Level 3 (or type give-up): " ans
case "$(printf "%s" "$ans" | sed -e "s/^[[:space:]]*//" -e "s/[[:space:]]*$//")" in
  give-up)
    echo
    echo "You gave up. CHALLENGE FAILED."
    exit 0
    ;;
  cave)
    chmod 750 "$ROOT_DIR/level4"
    echo
    echo "Level 4 unlocked."
    echo "----- Level 4 -----"
    echo "Task: Count how many employees work in the Engineering department in 'level4/employees.csv'."
    echo "Hint: cut -d',' -f3 level4/employees.csv | grep -c Engineering"
    echo "When you have the answer run: ./finish-challenge"
    exit 0
    ;;
  *)
    echo "Incorrect answer for Level 3."
    exit 2
    ;;
esac
SH

cat > "$ROOT/finish-challenge" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
read -r -p "Enter answer for Level 4 (or type give-up): " ans
case "$(printf "%s" "$ans" | sed -e "s/^[[:space:]]*//" -e "s/[[:space:]]*$//")" in
  give-up)
    echo
    echo "You gave up. CHALLENGE FAILED."
    exit 0
    ;;
  7)
    echo
    cat <<'EOF'
========================================
CONGRATULATIONS — you have beaten the challenge!
You solved all 4 levels.
========================================
EOF
    exit 0
    ;;
  *)
    echo "Incorrect answer for Level 4."
    exit 2
    ;;
esac
SH

cat > "$ROOT/give-up" <<'SH'
#!/usr/bin/env bash
cat <<'EOF'

You chose to give up.
========================================
CHALLENGE FAILED
========================================

EOF
exit 0
SH

# make scripts executable
chmod +x "$ROOT/unlock-level2" "$ROOT/unlock-level3" "$ROOT/unlock-level4" "$ROOT/finish-challenge" "$ROOT/give-up"

# set permissions: level1 accessible, others locked
chmod 750 "$ROOT/level1"
chmod 000 "$ROOT/level2" "$ROOT/level3" "$ROOT/level4"

# ensure owner can read/write files and others can read where appropriate
chmod -R u+rwX,go+rX "$ROOT"
chmod 000 "$ROOT/level2" "$ROOT/level3" "$ROOT/level4"

echo "Setup complete. To begin:"
echo "  cd \"$ROOT\""
echo "  (The first level is available immediately.)"
echo "To quit at any prompt type: give-up"
