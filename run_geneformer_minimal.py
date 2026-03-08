#!/usr/bin/env python3
"""
Minimal Geneformer workflow: tokenize single-cell data (loom/h5ad) and extract cell embeddings.
Edit the paths below or set env vars GENEFORMER_INPUT_DIR, GENEFORMER_OUTPUT_DIR, etc.
Requires: Geneformer installed (pip install . from clone of ctheodoris/Geneformer).
"""

import os

# ------------------------------------------------------------------------------
# Paths (edit or set via environment)
# ------------------------------------------------------------------------------
# Directory containing .loom or .h5ad files (raw counts; genes=ensembl_id, cells=n_counts)
INPUT_DATA_DIR = os.environ.get("GENEFORMER_INPUT_DIR", "loom_data_directory")
# Directory for tokenized .dataset and embedding outputs
OUTPUT_DIR = os.environ.get("GENEFORMER_OUTPUT_DIR", "geneformer_output")
# Prefix for tokenized dataset and embedding files
OUTPUT_PREFIX = os.environ.get("GENEFORMER_OUTPUT_PREFIX", "my_data")
# "loom" or "h5ad"
FILE_FORMAT = os.environ.get("GENEFORMER_FILE_FORMAT", "loom")
# Path to Geneformer model (after git clone: use repo root or fine_tuned_models subdir)
MODEL_PATH = os.environ.get("GENEFORMER_MODEL_PATH", "Geneformer")
# Model version: "V1" (30M) or "V2" (104M). Must match tokenizer.
MODEL_VERSION = os.environ.get("GENEFORMER_MODEL_VERSION", "V2")
# Number of processes for tokenization
NPROC = int(os.environ.get("GENEFORMER_NPROC", "4"))

# Optional: keep these cell attributes in the tokenized dataset (loom_col_attr : new_name)
CUSTOM_ATTRS = {}  # e.g. {"cell_type": "cell_type", "organ_major": "organ"}


def main():
    os.makedirs(OUTPUT_DIR, exist_ok=True)

    # --------------------------------------------------------------------------
    # Step 1: Tokenize transcriptomes to rank-value encoding .dataset
    # --------------------------------------------------------------------------
    from geneformer import TranscriptomeTokenizer

    tk = TranscriptomeTokenizer(
        CUSTOM_ATTRS,
        nproc=NPROC,
        model_version=MODEL_VERSION,
    )
    tokenized_dir = os.path.join(OUTPUT_DIR, "tokenized")
    os.makedirs(tokenized_dir, exist_ok=True)
    tk.tokenize_data(
        INPUT_DATA_DIR,
        tokenized_dir,
        OUTPUT_PREFIX,
        file_format=FILE_FORMAT,
    )
    # Tokenized dataset directory (EmbExtractor expects directory containing .dataset)
    input_dataset_dir = tokenized_dir

    # --------------------------------------------------------------------------
    # Step 2: Extract cell embeddings from pretrained model
    # --------------------------------------------------------------------------
    from geneformer import EmbExtractor

    embex = EmbExtractor(
        model_type="Pretrained",
        emb_mode="cell",
        emb_layer=-1,
        forward_batch_size=100,
        model_version=MODEL_VERSION,
    )
    emb_dir = os.path.join(OUTPUT_DIR, "embeddings")
    os.makedirs(emb_dir, exist_ok=True)
    embex.extract_embs(
        model_directory=MODEL_PATH,
        input_data_file=input_dataset_dir,
        output_directory=emb_dir,
        output_prefix=OUTPUT_PREFIX,
    )
    print(f"Embeddings written to {emb_dir} with prefix {OUTPUT_PREFIX}")


if __name__ == "__main__":
    main()
