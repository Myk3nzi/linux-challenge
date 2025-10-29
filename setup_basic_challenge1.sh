#!/usr/bin/env bash
set -euo pipefail

ROOT="basic_challenge_1"
TOKENS_DIR="$ROOT/.tokens"

# Remove existing tree (creator convenience)
if [ -d "$ROOT" ]; then
  echo "Removing existing $ROOT"
  rm -rf "$ROOT"
fi

# Create directories
mkdir -p "$ROOT/level1" "$ROOT/level2" "$ROOT/level3" "$ROOT/level4" "$ROOT/solution" "$TOKENS_DIR"

# -------------------------
# Level 1: Hidden dotfile
# -------------------------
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

# -------------------------
# Level 2: Empty-file lines
# -------------------------
# Create a file with exactly 53 empty lines
yes '' | head -n 53 > "$ROOT/level2/lines_file.txt"
chmod 644 "$ROOT/level2/lines_file.txt"

cat > "$ROOT/level2/README.txt" <<'EOF'
Level 2: count lines in the provided file.
Commands: cat level2/lines_file.txt | wc -l
Expected submission: 53
EOF
chmod 644 "$ROOT/level2/README.txt"

# -------------------------
# Level 3: Duplicate finder
# -------------------------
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

# -------------------------
# Level 4: CSV Field Extraction
# -------------------------
mkdir -p "$ROOT/level4"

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

Note: The CSV has a header row, so your count should exclude it.
Expected submission: 10
EOF
chmod 644 "$ROOT/level4/README.txt"

# -------------------------
# Solution (instructor)
# -------------------------
cat > "$ROOT/solution/final_code.txt" <<'EOF'
CODE assembled across levels: open + cave + 53 + 10
EOF
chmod 600 "$ROOT/solution/final_code.txt"

# -------------------------
# Unlock script
# -------------------------
cat > "$ROOT/unlock" <<'UNLOCK_SCRIPT'
#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
TOKENS_DIR="$ROOT_DIR/.tokens"

usage() {
  echo "Usage:"
  echo "  ./unlock submit <level> <answer>"
  echo "  ./unlock status"
  exit 2
}

trim() {
  printf '%s' "$1" | awk '{gsub(/^[[:space:]]+|[[:space:]]+$/, ""); print}'
}

if [ "${1-}" = "status" ]; then
  echo "Unlocked tokens:"
  ls -1 "$TOKENS_DIR" 2>/dev/null || true
  exit 0
fi

if [ "${1-}" != "submit" ] || [ "${#@}" -ne 3 ]; then
  usage
fi

_stage="$2"
_answer_raw="$3"
_answer="$(trim "$_answer_raw")"

if ! printf '%s' "$_stage" | grep -Eq '^[1-4]$'; then
  echo "Stage must be 1,2,3, or 4."
  exit 3
fi

if [ "$_stage" -ne 1 ]; then
  prev=$(($_stage - 1))
  if [ ! -f "$TOKENS_DIR/stage${prev}.token" ]; then
    echo "Locked: complete stage $prev first."
    exit 4
  fi
fi

case "$_stage" in
  1) expected="open" ;;
  2) expected="53" ;;
  3) expected="cave" ;;
  4) expected="10" ;;
esac

if [ -z "$expected" ]; then
  echo "No expected answer configured for stage $_stage."
  exit 5
fi

if [ "$_answer" = "$expected" ]; then
  touch "$TOKENS_DIR/stage${_stage}.token"
  echo "Correct. Stage ${_stage} unlocked."
  exit 0
else
  echo "Incorrect answer for stage $_stage."
  exit 6
fi
UNLOCK_SCRIPT

chmod +x "$ROOT/unlock"
chmod -R a+r "$ROOT"
chmod 700 "$TOKENS_DIR"

echo "Setup complete: $ROOT"
echo "Players should start at level1. Example:"
echo "  cd $ROOT"
echo "  cat level1/README.txt"
echo "  ls -la level1"
echo "  cat level1/.secret_word.txt"
echo "  ./unlock submit 1 open"
