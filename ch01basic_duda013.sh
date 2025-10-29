#!/usr/bin/env bash
set -euo pipefail

# setup_basic_challenge1_rootlock_autoenter_noprint.sh
# Must be run as root (sudo).
# Usage:
#   sudo ./setup_basic_challenge1_rootlock_autoenter_noprint.sh
#   sudo ./setup_basic_challenge1_rootlock_autoenter_noprint.sh reset

if [ "$(id -u)" -ne 0 ]; then
  echo "This installer must be run as root (sudo)." >&2
  exit 1
fi

PLAYER="${SUDO_USER:-}"
if [ -z "$PLAYER" ]; then
  echo "Cannot determine invoking non-root user (SUDO_USER empty)." >&2
  exit 1
fi

PLAYER_HOME="$(eval echo "~$PLAYER")"
ROOT="$PLAYER_HOME/basic_challenge_1"

if [ "${1-}" = "reset" ]; then
  rm -rf "$ROOT"
  echo "Removed $ROOT"
  exit 0
fi

# create dirs
mkdir -p "$ROOT" \
         "$ROOT/level1" "$ROOT/level2" "$ROOT/level3" "$ROOT/level4" \
         "$ROOT/.store" "$ROOT/solution"

# ---- create puzzle content in root-only store ----
# Level1 visible to player
printf '%s\n' "open" > "$ROOT/level1/.secret-word.txt"
chown "$PLAYER":"$PLAYER" "$ROOT/level1/.secret-word.txt"
chmod 600 "$ROOT/level1/.secret-word.txt"

# Level2 stored puzzle (root-only)
printf '\n%.0s' {1..53} > "$ROOT/.store/level2_hidden_lines.txt"
chown root:root "$ROOT/.store/level2_hidden_lines.txt"
chmod 600 "$ROOT/.store/level2_hidden_lines.txt"

# Level3 stored puzzle (root-only)
cat > "$ROOT/.store/level3_wordlist.txt" <<'EOF'
banana
bloom
able
barrel
abacus
bison
balloon
basic
caper
breeze
apricot
basket
cave
brisk
bacon
blob
ballet
barnacle
blunt
about
brave
cabinet
beacon
basil
badge
bargain
cabin
batter
cave
caperberry
bamboo
ball
berry
beetle
black
bolt
boulder
bundle
bother
buffer
bounty
baconator
caperol
caboodle
bracket
breezelet
cabana
cab
balm
babble
backpack
baker
cabbage
cactus
cabinetry
bubble
caboose
banter
box
biscuit
cobalt
cobble
cobaltite
coda
cove
counsel
cover
crane
crown
crest
curio
curl
cursor
cupid
cup
cucumber
cult
cubic
cue
cuisine
cycle
czar
dog
elephant
mysteryfruit
umbrella
violet
EOF
chown root:root "$ROOT/.store/level3_wordlist.txt"
chmod 600 "$ROOT/.store/level3_wordlist.txt"

# Level4 stored puzzle (root-only)
cat > "$ROOT/.store/level4_employees.csv" <<'EOF'
name,email,department,status
Alice Johnson,alice@company.com,Engineering,active
Bob Smith,bob@company.com,Sales,active
Carol White,carol@company.com,Engineering,inactive
David Brown,david@company.com,Marketing,active
Eve Davis,eve@company.com,Engineering,active
Frank Miller,frank@company.com,HR,active
Grace Lee,grace@company.com,Sales,active
Henry Wilson,henry@company.com,Engineering,inactive
Iris Moore,iris@company.com,Marketing,active
Jack Taylor,jack@company.com,Engineering,active
Karen Anderson,karen@company.com,Sales,inactive
Leo Thomas,leo@company.com,Engineering,active
Mary Martinez,mary@company.com,HR,active
Nathan Garcia,nathan@company.com,Engineering,active
Olivia Rodriguez,olivia@company.com,Marketing,active
Paul Hernandez,paul@company.com,Engineering,inactive
Quinn Lopez,quinn@company.com,Sales,active
Rachel Gonzalez,rachel@company.com,Engineering,active
Steve Perez,steve@company.com,HR,inactive
Tina Clark,tina@company.com,Engineering,active
EOF
chown root:root "$ROOT/.store/level4_employees.csv"
chmod 600 "$ROOT/.store/level4_employees.csv"

# instructor solution (root-only)
cat > "$ROOT/solution/final_code.txt" <<'EOF'
CODE assembled across levels: open + 53 + cave + 10
EOF
chown root:root "$ROOT/solution/final_code.txt"
chmod 600 "$ROOT/solution/final_code.txt"

# ---- lock levels by making them root-owned and inaccessible ----
chown root:root "$ROOT/level2" "$ROOT/level3" "$ROOT/level4"
chmod 000 "$ROOT/level2" "$ROOT/level3" "$ROOT/level4"

# make level1 owned by player and accessible
chown "$PLAYER":"$PLAYER" "$ROOT/level1"
chmod 750 "$ROOT/level1"

# ---- helper to write unlock scripts placed inside levels ----
write_unlock_in_level() {
  local target="$1" prompt="$2" expected="$3" next_dir="$4" next_label="$5" store_file="$6" placed_name="$7"
  cat > "$target" <<SH
#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="\$(cd "\$(dirname "\$0")/.." && pwd)"
read -r -p "$prompt" ans
ans="\$(printf "%s" "\$ans" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*\$//')"
if [ "\$ans" = "give-up" ]; then
  echo
  echo "You gave up. CHALLENGE FAILED."
  exec "\${SHELL:-/bin/bash}"
fi
if [ "\$ans" = "$expected" ]; then
  echo "Correct. Unlocking level $next_label..."
  sudo /bin/sh -c 'cp \"\$1/.store/$store_file\" \"\$1/$next_dir/$placed_name\"' _ "\$ROOT_DIR"
  sudo /bin/sh -c 'chown $SUDO_USER:$SUDO_USER \"\$1/$next_dir/$placed_name\"' _ "\$ROOT_DIR"
  sudo /bin/sh -c 'chmod 644 \"\$1/$next_dir/$placed_name\"' _ "\$ROOT_DIR"
  sudo /bin/sh -c 'chown $SUDO_USER:$SUDO_USER \"\$1/$next_dir\"' _ "\$ROOT_DIR"
  sudo /bin/sh -c 'chmod 750 \"\$1/$next_dir\"' _ "\$ROOT_DIR"
  cd "\$ROOT_DIR" || exit 1
  cd "$next_dir" || exit 1
  export PS1="[level-$next_label] \\w \\$ "
  export HISTFILE=/dev/null
  echo
  echo "===== Level $next_label ====="
  case "$next_label" in
    2) echo "Task: Count the lines in the file placed in this directory. When ready, run ./unlock-level3" ;;
    3) echo "Task: Find the duplicated word in the wordlist placed in this directory. When ready, run ./unlock-level4" ;;
    4) echo "Task: Count how many Engineering employees exist in the CSV placed in this directory. When ready, run ./finish-challenge" ;;
  esac
  exec /bin/bash --noprofile --norc
else
  echo "Incorrect answer."
  exit 2
fi
SH
  chmod 755 "$target"
  chown root:root "$target"
}

# create unlock scripts inside levels
write_unlock_in_level "$ROOT/level1/unlock-level2" \
  "Enter the answer for Level 1 (or type give-up): " \
  "open" "level2" "2" "level2_hidden_lines.txt" "hidden_lines.txt"

write_unlock_in_level "$ROOT/level2/unlock-level3" \
  "Enter the answer for Level 2 (or type give-up): " \
  "53" "level3" "3" "level3_wordlist.txt" "wordlist.txt"

write_unlock_in_level "$ROOT/level3/unlock-level4" \
  "Enter the answer for Level 3 (or type give-up): " \
  "cave" "level4" "4" "level4_employees.csv" "employees.csv"

# finish-challenge inside level4
cat > "$ROOT/level4/finish-challenge" <<'FIN'
#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
read -r -p "Enter the answer for Level 4 (or type give-up): " ans
ans="$(printf "%s" "$ans" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
if [ "$ans" = "give-up" ]; then
  echo
  echo "You gave up. CHALLENGE FAILED."
  exec "${SHELL:-/bin/bash}"
fi
if [ "$ans" = "10" ]; then
  echo
  cat <<'EOF'
========================================
CONGRATULATIONS — you have beaten the challenge!
You solved all 4 levels.
========================================
EOF
  exec "${SHELL:-/bin/bash}"
else
  echo "Incorrect answer."
  exit 2
fi
FIN
chmod 755 "$ROOT/level4/finish-challenge"
chown root:root "$ROOT/level4/finish-challenge"

# give-up and quit helpers (root-owned, executable by player)
cat > "$ROOT/give-up" <<'GUP'
#!/usr/bin/env bash
cat <<'EOF'

You chose to give up.
========================================
CHALLENGE FAILED
========================================

EOF
exec "${SHELL:-/bin/bash}"
GUP
chmod 755 "$ROOT/give-up"
chown root:root "$ROOT/give-up"

cat > "$ROOT/quit" <<'Q'
#!/usr/bin/env bash
exec "${SHELL:-/bin/bash}"
Q
chmod 755 "$ROOT/quit"
chown root:root "$ROOT/quit"

# ensure challenge root owned by player so they can cd into level1
chown "$PLAYER":"$PLAYER" "$ROOT"
chmod 750 "$ROOT"

# final state: level1 player-owned, levels 2..4 root-owned and mode 000 (inaccessible)
chown "$PLAYER":"$PLAYER" "$ROOT/level1"
chmod 750 "$ROOT/level1"
chown root:root "$ROOT/level2" "$ROOT/level3" "$ROOT/level4"
chmod 000 "$ROOT/level2" "$ROOT/level3" "$ROOT/level4"

# Minimal final notice only
echo "Setup complete at: $ROOT"

exit 0
 
