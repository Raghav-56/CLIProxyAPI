#!/usr/bin/env bash
# Run the fork updater from custom in a dedicated clone, never a working checkout.
set -euo pipefail
repo="${UPDATE_FORK_CLONE:-$HOME/.local/share/cliproxy-update-fork/CLIProxyAPI}"
if [[ ! -d "$repo/.git" ]]; then
  mkdir -p "$(dirname "$repo")"
  git clone --quiet --branch custom https://github.com/Raghav-56/CLIProxyAPI.git "$repo"
fi
cd "$repo"
git fetch --quiet --prune origin
git switch --quiet --detach origin/custom
# The updater refuses to reuse a local branch left by an interrupted run.
git for-each-ref --format='%(refname:short)' refs/heads/updates | xargs -r git branch --quiet -D
python3 -B .github/scripts/update-fork.py
