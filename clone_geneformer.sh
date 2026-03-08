#!/bin/bash
# Clone Geneformer from Hugging Face (includes model weights via git-lfs).
# Run from this directory or set GENEFORMER_CLONE_DIR to target path.

set -e
CLONE_DIR="${GENEFORMER_CLONE_DIR:-$(dirname "$0")/Geneformer_repo}"

echo "Cloning Geneformer to: $CLONE_DIR"
if [[ -d "$CLONE_DIR" ]]; then
  echo "Directory exists. Pulling latest..."
  (cd "$CLONE_DIR" && git pull && git lfs pull)
else
  git lfs install
  git clone https://huggingface.co/ctheodoris/Geneformer "$CLONE_DIR"
  (cd "$CLONE_DIR" && git lfs pull)
fi
echo "Done. Install with: pip install -e $CLONE_DIR"
