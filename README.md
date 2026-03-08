# Geneformer – minimal usage

Minimal scripts to run [Geneformer](https://huggingface.co/ctheodoris/Geneformer) (transformer for single-cell transcriptomes): tokenize data and extract cell embeddings.

## Requirements

- **Data**: Raw count matrix in `.loom` or `.h5ad` format.
  - Genes: attribute `ensembl_id` (Ensembl ID per gene).
  - Cells: attribute `n_counts` (total counts per cell).
- **Environment**: Python 3.10+, GPU recommended. Install [git-lfs](https://git-lfs.com) before cloning.

## Installation

```bash
# Install git-lfs then clone (includes model weights)
git lfs install
git clone https://huggingface.co/ctheodoris/Geneformer
cd Geneformer
pip install .
```

Or use a virtualenv/conda and install from a local clone:

```bash
cd /path/to/Geneformer   # clone as above
pip install -e .
```

## Data preparation

- **Loom**: row attributes = genes (include `ensembl_id`); column attributes = cells (include `n_counts`).
- **H5ad**: standard AnnData; `.var` must have Ensembl IDs in a column (e.g. `var["ensembl_id"]`); `.obs` must have total counts (e.g. `obs["n_counts"]` = `X.sum(axis=1)`).

Optional: add a column attribute `filter_pass` (0/1) in loom, or equivalent in h5ad, to select which cells to tokenize.

## Minimal workflow

1. **Tokenize** – convert loom/h5ad to Geneformer’s rank-value `.dataset` format.
2. **Extract embeddings** – load pretrained (or fine-tuned) model and write cell embeddings to file.

Run the minimal script (edit paths inside the script or pass via env):

```bash
# From the directory containing this README (sibling to Geneformer repo or after pip install)
python run_geneformer_minimal.py
```

See `run_geneformer_minimal.py` for the exact steps and configurable paths.

## References

- [Geneformer on Hugging Face](https://huggingface.co/ctheodoris/Geneformer)
- [Docs](https://geneformer.readthedocs.io/)
- Theodoris et al., *Nature* (2023); Chen et al., *bioRxiv* (2024).
