#!/bin/sh
# Script for symlinking into ~/.claude/skills
# If you update the repo, the skill will automatically be updated
# Make sure you trust the repo owner!

set -e

# Resolve the skill folder from this script's own location, so the script
# works from any directory and the symlink target is absolute.
# CDPATH is cleared because an exported CDPATH makes `cd` print the directory
# it resolved, which would corrupt the captured path.
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
source_dir="$script_dir/review-loop"
target="$HOME/.claude/skills/review-loop"

if [ ! -f "$source_dir/SKILL.md" ]; then
  echo "error: skill folder not found at $source_dir" >&2
  exit 1
fi

mkdir -p "$HOME/.claude/skills"

if [ -L "$target" ]; then
  # Replace an existing symlink (e.g. one pointing at an old checkout).
  rm "$target"
elif [ -e "$target" ]; then
  echo "error: $target already exists and is not a symlink; move it aside first" >&2
  exit 1
fi

ln -s "$source_dir" "$target"
echo "Linked $target -> $source_dir"
