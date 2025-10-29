#!/usr/bin/env bash
set -euo pipefail

# challenge1.sh — installs to the invoking user's home using ~ and starts the runner
# Usage:
#   ./challenge1.sh        # install/ensure and start interactive runner in ~/basic_challenge_1
#   ./challenge1.sh reset  # remove ~/basic_challenge_1

# Expand the current user's home reliably using tilde expansion
USER_HOME="$(eval echo "~")"
ROOT="$USER_HOME/basic_challenge_1"
TOKENS_DIR="$ROOT/.tokens"

ensure_tokens() {
  mkdir -p "$TOKENS_DIR"
  chmod 700 "$TOKENS_DIR"
}

create_subdirs() {
  mkdir -p "$ROOT" \
           "$ROOT/level1" "$ROOT/level2" "$ROOT/level3" "$ROOT/level4" "$ROOT/solution"
}

write_files() {
  # Level 1
  cat > "$ROOT/level1/.secret_word.txt" <<'EOF'
open
EOF
  chmod 644 "$ROOT/level1/.secret_word.txt"

  cat > "$ROOT/level1/README.txt" <<'EOF'
Level 1: find the hidden file and read it.
Commands you can use: ls -la level1 ; cat level1/.secret_word.txt
Expected submission: open
EOF
  chmod 644 "$ROOT/level1/README.txt"

  # Level 2
  yes '' | head -n 53 > "$ROOT/level2/lines_file.txt"
  chmod 644 "$ROOT/level2/lines_file.txt"

  cat > "$ROOT/level2/README.txt" <<'EOF'
Level 2: count lines in the provided file.
Commands: cat level2/lines_file.txt | wc -l
Expected submission: 53
EOF
  chmod 644 "$ROOT/level2/README.txt"

  # Level 3
  cat > "$ROOT/level3/wordlist.txt" <<'EOF'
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
  chmod 644 "$ROOT/level3/wordlist.txt"

  cat > "$ROOT/level3/README.txt" <<'EOF'
Level 3: locate the duplicated word in the wordlist.
Commands that work: sort level3/wordlist.txt | uniq -d
Expected submission: cave
EOF
  chmod 644 "$ROOT/level3/README.txt"

  # Level 4
  cat > "$ROOT/level4/employees.csv" <<'EOF'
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
  chmod 644 "$ROOT/level4/employees.csv"

  cat > "$ROOT/level4/README.txt" <<'EOF'
Level 4: Extract data from a CSV file and count entries.
The file employees.csv contains employee records with: name,email,department,status

Your task: Count how many employees work in the Engineering department.

Commands you can use:
  cut -d',' -f3 level4/employees.csv | grep "Engineering" | wc -l

Expected submission: 10
EOF
  chmod 644 "$ROOT/level4/README.txt"

  # Solution
  cat > "$ROOT/solution/final_code.txt" <<'EOF'
CODE assembled across levels: open + cave + 53 + 10
EOF
  chmod 600 "$ROOT/solution/final_code.txt"

  # Unlock script
  cat > "$ROOT/unlock" <<'UNLOCK_SCRIPT'
#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
TOKENS_DIR="$SCRIPT_DIR/.tokens"
usage() { echo "Usage: ./unlock submit <level> <answer> | ./unlock status"; exit 2; }
trim() { printf '%s' "$1" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'; }
if [ "${1-}" = "status" ]; then ls -1 "$TOKENS_DIR" 2>/dev/null || true; exit 0; fi
if [ "${1-}" != "submit" ] || [ "${#@}" -ne 3 ]; then usage; fi
_stage="$2"; _answer="$(trim "$3")"
if ! printf '%s' "$_stage" | grep -Eq '^[1-4]$'; then echo "Stage must be 1-4"; exit 3; fi
if [ "$_stage" -ne 1 ]; then prev=$(( _stage - 1 )); if [ ! -f "$TOKENS_DIR/stage${prev}.token" ]; then echo "Locked: complete stage $prev first."; exit 4; fi; fi
case "$_stage" in 1) expected="open" ;; 2) expected="53" ;; 3) expected="cave" ;; 4) expected="10" ;; esac
if [ "$_answer" = "$expected" ]; then touch "$TOKENS_DIR/stage${_stage}.token"; echo "Correct. Stage $_stage unlocked."; exit 0; else echo "Incorrect answer for stage $_stage."; exit 6; fi
UNLOCK_SCRIPT
  chmod +x "$ROOT/unlock"
}

install_challenge() {
  create_subdirs
  ensure_tokens
  write_files
  chmod -R a+r "$ROOT"
  chmod 700 "$TOKENS_DIR"
  echo "Installed challenge to: $ROOT"
}

remove_challenge() {
  if [ -d "$ROOT" ]; then rm -rf "$ROOT"; echo "Removed $ROOT"; else echo "Nothing to remove."; fi
}

# CLI
if [ "${1-}" = "reset" ]; then remove_challenge; exit 0; fi

install_challenge

# change into the challenge directory in the current user's home
cd "$ROOT" || { echo "Failed to cd into $ROOT"; exit 1; }

# simple welcome and instructions
echo
echo "Welcome — challenge installed at: $(pwd)"
echo "Type 'menu' to show the interactive runner commands."
echo

# Minimal runner helpers (same as previous)
expected_for() { case "$1" in 1) echo "open" ;; 2) echo "53" ;; 3) echo "cave" ;; 4) echo "10" ;; *) echo "" ;; esac; }
trim() { printf '%s' "$1" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'; }
can_access_level() { n="$1"; [ "$n" -eq 1 ] && return 0; prev=$((n - 1)); [ -f "$TOKENS_DIR/stage${prev}.token" ]; }

show_menu() {
  cat <<'MENU'
Interactive runner commands:
  menu               Show this menu
  list               List levels and lock status
  read <n>           Show level n README
  explore <n>        Open an exploration shell scoped to level n
  submit <n> <ans>   Submit answer for level n
  status             Show unlocked tokens
  quit               Exit
MENU
}

list_levels() { for i in 1 2 3 4; do [ -f "$TOKENS_DIR/stage${i}.token" ] && s=UNLOCKED || s=LOCKED; echo "Level $i: $s"; done; }
show_readme() { n="$1"; file="$ROOT/level${n}/README.txt"; [ -f "$file" ] || { echo "No README for level $n"; return 1; }; echo "---- level${n}/README.txt ----"; sed -n '1,200p' "$file"; echo "-----------------------------"; }
explore_level_shell() { n="$1"; leveldir="$ROOT/level${n}"; [ -d "$leveldir" ] || { echo "No level $n"; return 1; }; can_access_level "$n" || { echo "Locked"; return 1; }; echo "Entering $leveldir (type exit to return)"; (cd "$leveldir" && export PS1="[level$n explorer] \\w $ " && export HISTFILE=/dev/null && /bin/bash --noprofile --norc); echo "Returned."; }
submit_answer() { n="$1"; ans="$2"; can_access_level "$n" || { echo "Locked"; return 1; }; expected="$(expected_for "$n")"; [ -n "$expected" ] || { echo "No expected answer"; return 2; }; if [ "$(trim "$ans")" = "$expected" ]; then touch "$TOKENS_DIR/stage${n}.token"; echo "Correct. Level $n unlocked."; else echo "Incorrect."; fi; }
show_status() { echo "Unlocked tokens:"; ls -1 "$TOKENS_DIR" 2>/dev/null || true; }

# interactive loop
show_menu
while true; do
  printf "\nrunner$ "
  if ! read -r line; then echo; break; fi
  cmd=$(printf '%s' "$line" | awk '{print $1}')
  rest=$(printf '%s' "$line" | cut -s -d' ' -f2-)
  case "$cmd" in
    menu|'help') show_menu ;;
    list) list_levels ;;
    read) n=$(printf '%s' "$rest" | awk '{print $1}'); [ -z "$n" ] && echo "Usage: read <level>" || show_readme "$n" ;;
    explore) n=$(printf '%s' "$rest" | awk '{print $1}'); [ -z "$n" ] && echo "Usage: explore <level>" || explore_level_shell "$n" ;;
    submit) n=$(printf '%s' "$rest" | awk '{print $1}'); a=$(printf '%s' "$rest" | cut -s -d' ' -f2-); if [ -z "$n" ] || [ -z "$a" ]; then echo "Usage: submit <level> <answer>"; else submit_answer "$n" "$a"; fi ;;
    status) show_status ;;
    quit|'exit') echo "Goodbye."; break ;;
    '') ;; # ignore
    *) echo "Unknown command: $cmd. Type 'menu' for options." ;;
  esac
done
 
