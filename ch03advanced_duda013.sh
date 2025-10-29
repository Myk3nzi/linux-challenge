#!/usr/bin/env bash
set -euo pipefail

# setup_custom_tree_challenge.sh
# Usage:
#   ./setup_custom_tree_challenge.sh        # create environment
#   ./setup_custom_tree_challenge.sh reset  # remove environment

USER_HOME="$(eval echo "~")"
ROOT="$USER_HOME/custom_tree_challenge"

if [ "${1-}" = "reset" ]; then
  rm -rf "$ROOT"
  echo "Removed $ROOT"
  exit 0
fi

mkdir -p "$ROOT" "$ROOT/starter"

# README
cat > "$ROOT/README.txt" <<'TXT'
Custom Tree Challenge

Task:
  Provide an executable script named user-script.sh that, when run inside an empty directory,
  creates the following tree relative to the current working directory:

    main/
      directory1/
        file1.txt ... file15.txt   (each file contains one line: "This is fileN")
      directory2/
        text/
          text1.txt ... text13.txt (each textN.txt contains lines 1..N, one number per line)
        archive.text.tar.gz        (gzipped tar copy of the text directory; originals must remain)

How to test:
  1) Place your script at: ~/custom_tree_challenge/starter/user-script.sh
  2) Make it executable: chmod +x ~/custom_tree_challenge/starter/user-script.sh
  3) Run the validator:
     ~/custom_tree_challenge/validate_custom_tree.sh ~/custom_tree_challenge/starter/user-script.sh

Notes:
  - Validator runs the script inside a fresh empty sandbox to prevent cheating by pre-creating files.
  - The archive must be named exactly: main/directory2/archive.text.tar.gz and be a gzipped tar containing text/text1.txt ... text/text13.txt.
TXT

chmod 644 "$ROOT/README.txt"

# Validator (full)
cat > "$ROOT/validate_custom_tree.sh" <<'VAL'
#!/usr/bin/env bash
set -euo pipefail

USCRIPT="${1:-}"
if [ -z "$USCRIPT" ]; then
  echo "Usage: $0 /path/to/user-script.sh" >&2
  exit 2
fi
if [ ! -f "$USCRIPT" ]; then
  echo "Error: $USCRIPT not found" >&2
  exit 2
fi
if [ ! -x "$USCRIPT" ]; then
  echo "Error: $USCRIPT not executable; run: chmod +x $USCRIPT" >&2
  exit 2
fi

TMPDIR="$(mktemp -d)"
cleanup() { rm -rf "$TMPDIR"; }
trap cleanup EXIT

pushd "$TMPDIR" >/dev/null

# ensure empty sandbox
if [ "$(ls -A . 2>/dev/null)" != "" ]; then
  echo "Internal: sandbox not empty" >&2
  exit 1
fi

# copy user script into sandbox and run it
cp "$USCRIPT" ./user-script.sh
chmod +x ./user-script.sh

# run with a short timeout if available
if command -v timeout >/dev/null 2>&1; then
  timeout 8s ./user-script.sh || rc=$?
else
  ./user-script.sh || rc=$?
fi
rc=${rc:-0}
if [ "$rc" -ne 0 ]; then
  echo "FAIL: user script exited with code $rc" >&2
  popd >/dev/null
  exit 1
fi

# Expected root directory
ROOT="$TMPDIR/main"
if [ ! -d "$ROOT" ]; then
  echo "FAIL: expected 'main' directory missing" >&2
  popd >/dev/null
  exit 1
fi

# ensure nothing was created outside main (allowing the runner user-script.sh file)
shopt -s dotglob
items=( "$TMPDIR"/* )
for p in "${items[@]}"; do
  name="$(basename "$p")"
  if [ "$name" != "main" ] && [ "$name" != "user-script.sh" ]; then
    echo "FAIL: unexpected item created at sandbox root: $p" >&2
    popd >/dev/null
    exit 1
  fi
done

# directory1 structure and contents
DIR1="$ROOT/directory1"
if [ ! -d "$DIR1" ]; then
  echo "FAIL: main/directory1 missing" >&2
  popd >/dev/null
  exit 1
fi
for i in $(seq 1 15); do
  f="$DIR1/file${i}.txt"
  if [ ! -f "$f" ]; then
    echo "FAIL: missing $f" >&2
    popd >/dev/null
    exit 1
  fi
  line="$(head -n1 "$f" || true)"
  if [ "$line" != "This is file${i}" ]; then
    echo "FAIL: $f content mismatch. Expected: 'This is file${i}' Got: '$line'" >&2
    popd >/dev/null
    exit 1
  fi
done

# directory2/text structure and contents (each textN.txt must contain lines 1..N)
DIR2="$ROOT/directory2"
TEXTDIR="$DIR2/text"
if [ ! -d "$DIR2" ]; then
  echo "FAIL: main/directory2 missing" >&2
  popd >/dev/null
  exit 1
fi
if [ ! -d "$TEXTDIR" ]; then
  echo "FAIL: main/directory2/text missing" >&2
  popd >/dev/null
  exit 1
fi
for i in $(seq 1 13); do
  f="$TEXTDIR/text${i}.txt"
  if [ ! -f "$f" ]; then
    echo "FAIL: missing $f" >&2
    popd >/dev/null
    exit 1
  fi
  # read all lines and compare to expected sequence 1..i
  mapfile -t lines < "$f"
  if [ "${#lines[@]}" -ne "$i" ]; then
    echo "FAIL: $f should have $i lines but has ${#lines[@]}" >&2
    popd >/dev/null
    exit 1
  fi
  for idx in $(seq 1 $i); do
    want="$idx"
    got="${lines[$((idx-1))]}"
    if [ "$got" != "$want" ]; then
      echo "FAIL: $f line $idx mismatch. Expected: '$want' Got: '$got'" >&2
      popd >/dev/null
      exit 1
    fi
  done
done

# check archive file exists inside directory2 and is a gzipped tar
ARCHIVE="$DIR2/archive.text.tar.gz"
if [ ! -f "$ARCHIVE" ]; then
  echo "FAIL: archive main/directory2/archive.text.tar.gz missing" >&2
  popd >/dev/null
  exit 1
fi
# verify it's a gzip tar and contains the text/ files (relative paths)
if ! tar -tzf "$ARCHIVE" >/dev/null 2>&1; then
  echo "FAIL: archive is not a valid gzipped tar" >&2
  popd >/dev/null
  exit 1
fi
# list members and check expected text files are present (paths may be text/... or ./text/...)
mapfile -t members < <(tar -tzf "$ARCHIVE" | sed 's#^\./##' | sed 's#^/##')
expected=()
for i in $(seq 1 13); do expected+=( "text/text${i}.txt" ); done
for e in "${expected[@]}"; do
  if ! printf '%s\n' "${members[@]}" | grep -x -- "$e" >/dev/null 2>&1; then
    echo "FAIL: archive missing expected member: $e" >&2
    popd >/dev/null
    exit 1
  fi
done

# ensure original text files still exist (archive must be a copy)
for i in $(seq 1 13); do
  if [ ! -f "$TEXTDIR/text${i}.txt" ]; then
    echo "FAIL: original $TEXTDIR/text${i}.txt missing after archiving (should remain)" >&2
    popd >/dev/null
    exit 1
  fi
done

popd >/dev/null
echo "PASS: all checks succeeded"
exit 0
VAL

chmod 755 "$ROOT/validate_custom_tree.sh"

# Starter user script placeholder
cat > "$ROOT/starter/user-script.sh" <<'TPL'
#!/usr/bin/env bash
set -euo pipefail
# Example starter: replace with your implementation
echo "Implement user-script.sh" >&2
exit 1
TPL
chmod 755 "$ROOT/starter/user-script.sh"

echo "Setup complete at: $ROOT"
echo "Read: $ROOT/README.txt"
echo "Test with: $ROOT/validate_custom_tree.sh $ROOT/starter/user-script.sh"
exit 0
 
