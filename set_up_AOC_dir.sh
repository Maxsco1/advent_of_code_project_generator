#!/usr/bin/env bash
YEAR=$1
VCS=${2:-git}

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <year> [VCS]" >&2
  exit 1
fi

if [[ ! $YEAR =~ ^[0-9]{4}$ ]]; then
  echo "Error: year must be a four digit integer" >&2
  exit 1
fi

if [ "$#" == 1 ]; then
  echo "VCS not set, defaulting to git"
fi

if ! command -v cargo >/dev/null 2>&1; then
  echo "Error: cargo is not installed or not on PATH" >&2
  exit 1
fi

AOC_DIR="AOC_$YEAR"
if ! mkdir "$AOC_DIR"; then
  echo "Error: could not create $AOC_DIR" >&2
  exit 1
fi

cleanup_on_failure() {
  local status=$?

  if [[ $status -ne 0 ]]; then
    echo "Error: setup failed; removing what I created so far ($AOC_DIR)" >&2
    rm -r "$AOC_DIR"
  fi
}
trap cleanup_on_failure EXIT

for day in {1..24}; do
  day_dir="$AOC_DIR/day$day"
  mkdir "$day_dir"

  for part in {1..2}; do
    if ! cargo new -q "$day_dir/part$part" --vcs "$VCS"; then
      echo "Error: failed to initialize Rust project for part $part of day $day" >&2
      exit 1
    fi
  done
done

trap - EXIT
echo "Created projects in $AOC_DIR"
