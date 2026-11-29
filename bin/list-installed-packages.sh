#!/usr/bin/env bash
# Write the list of packages explicitly installed on this Arch machine.
#
# Usage:
#   list-installed-packages.sh [output-file]
#
# Default output: ~/Documents/MainOnlineSync/Computers/installed-packages-<host>.md
# (an Obsidian vault folder), or ~/installed-packages-<host>.md if that folder
# does not exist. The file is Markdown.
#
# - Only explicitly installed packages (pacman -Qe), never dependencies.
# - Pacman does not record that a *group* was installed, so a group is listed
#   (instead of its members) when every member of the group in the sync repos
#   is installed and at least one is explicit. Its members are then hidden.
# - Foreign packages (AUR / not in any sync repo) are listed in their own section.
#
# Reinstall later with:
#   sed '/^## AUR/,$d' <file> | sed -n 's/^- //p' | sudo pacman -S --needed -
#   (then install the AUR section with your AUR helper)

set -euo pipefail

HOST="$(uname -n)"
DEFAULT_DIR="$HOME/Documents/MainOnlineSync/Computers"
[[ -d $DEFAULT_DIR ]] || DEFAULT_DIR="$HOME"
OUT="${1:-$DEFAULT_DIR/installed-packages-$HOST.md}"

declare -A explicit=()  # explicitly installed native packages
declare -A installed=() # every installed package
declare -A hidden=()    # explicit packages covered by a listed group

while read -r p; do explicit[$p]=1; done < <(pacman -Qqen)
while read -r p; do installed[$p]=1; done < <(pacman -Qq)

# Groups that have at least one explicitly installed member.
mapfile -t candidate_groups < <(pacman -Qg | awk '{print $1}' | sort -u)

groups=()
for g in "${candidate_groups[@]}"; do
  mapfile -t members < <(pacman -Sgq "$g" 2>/dev/null)
  ((${#members[@]})) || continue

  complete=1 has_explicit=0
  for m in "${members[@]}"; do
    [[ -n ${installed[$m]:-} ]] || {
      complete=0
      break
    }
    [[ -n ${explicit[$m]:-} ]] && has_explicit=1
  done
  ((complete && has_explicit)) || continue

  groups+=("$g")
  for m in "${members[@]}"; do hidden[$m]=1; done
done

{
  echo "# Installed packages on $HOST"
  echo
  echo "Generated $(date '+%Y-%m-%d %H:%M') by \`list-installed-packages.sh\`. Explicitly installed packages only, no dependencies."
  echo
  if ((${#groups[@]})); then
    echo "## Groups"
    echo
    printf -- '- %s\n' "${groups[@]}"
    echo
  fi
  echo "## Packages (official repos)"
  echo
  for p in $(printf '%s\n' "${!explicit[@]}" | sort); do
    [[ -n ${hidden[$p]:-} ]] || echo "- $p"
  done
  echo
  echo "## AUR / foreign packages"
  echo
  pacman -Qqem | sed 's/^/- /'
} >"$OUT"

echo "Wrote $OUT"
