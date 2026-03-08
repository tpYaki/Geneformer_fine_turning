#!/bin/bash
# Set git user (if not set) and remote for this repo.
# Edit REMOTE_URL and optionally USER_NAME / USER_EMAIL below, then run: ./set_remote.sh

set -e
cd "$(dirname "$0")"

# Optional: set user for this repo only (skip if already set globally)
USER_NAME="${GIT_USER_NAME:-}"
USER_EMAIL="${GIT_USER_EMAIL:-}"
if [[ -n "$USER_NAME" ]]; then
  git config user.name "$USER_NAME"
  echo "Set user.name to $USER_NAME"
fi
if [[ -n "$USER_EMAIL" ]]; then
  git config user.email "$USER_EMAIL"
  echo "Set user.email to $USER_EMAIL"
fi
if [[ -z "$(git config user.name 2>/dev/null)" ]]; then
  echo "Warning: git user.name not set. Set with: git config user.name 'Your Name'"
fi
if [[ -z "$(git config user.email 2>/dev/null)" ]]; then
  echo "Warning: git user.email not set. Set with: git config user.email 'you@example.com'"
fi

# Edit this to your repo URL (HTTPS or SSH)
REMOTE_URL="https://github.com/tpYaki/Geneformer_fine_turning.git"
# Examples:
#   REMOTE_URL="https://github.com/jknight/Geneformer-scripts.git"
#   REMOTE_URL="git@github.com:jknight/Geneformer-scripts.git"

if git remote get-url origin 2>/dev/null; then
  echo "Updating existing origin..."
  git remote set-url origin "$REMOTE_URL"
else
  echo "Adding origin..."
  git remote add origin "$REMOTE_URL"
fi
git remote -v
# If no commits yet, there is no ref for master/main so push will fail. Check first.
if ! git rev-parse --verify HEAD >/dev/null 2>&1; then
  echo "No commits yet. Create the first commit, then push:"
  echo "  cd $(pwd)"
  echo "  git add . && git commit -m 'Initial commit'"
  echo "  git push -u origin \$(git branch --show-current)"
else
  BRANCH=$(git branch --show-current)
  echo "Done. Push from this repo with: git push -u origin $BRANCH"
  echo "  (from: $(pwd))"
fi
