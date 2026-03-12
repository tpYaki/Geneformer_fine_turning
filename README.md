# Geneformer – minimal usage

Minimal scripts to run [Geneformer](https://huggingface.co/ctheodoris/Geneformer) (transformer for single-cell transcriptomes): tokenize data and extract cell embeddings.

## Git remote

### 1. Commit author identity (not your login)

Git needs your identity for each commit (author name and email). This is **not** your GitHub/GitLab login—it only appears in commit history.

```bash
# Global (all repos on this machine)
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

# Or only for this repo
cd /well/jknight/users/ops851/Practice/Trajactory/script/Geneformer
git config user.name "Your Name"
git config user.email "your.email@example.com"
```

### 2. Authentication (required to push)

Setting name/email does **not** connect you to GitHub/GitLab. To push, you must **authenticate** in one of these ways:

**Option A: HTTPS + Personal Access Token (PAT)**  
- On GitHub: Settings → Developer settings → Personal access tokens → Generate a token (enable `repo` scope).  
- When you run `git push`, use your GitHub username and paste the **token** as the password (not your account password).  
- Optional: cache credentials so you don’t type them every time:  
  `git config --global credential.helper store`

**Option B: SSH key**  
- Generate a key: `ssh-keygen -t ed25519 -C "your.email@example.com"` (press Enter to accept defaults).  
- Add the **public key** to GitHub: Settings → SSH and GPG keys → New SSH key; paste the contents of `~/.ssh/id_ed25519.pub`.  
- Use an SSH remote URL: `git remote add origin git@github.com:USERNAME/REPO.git`  
- **Verify SSH**: run `ssh -T git@github.com`; success looks like: `Hi USERNAME! You've successfully authenticated...`

### 3. Verifying the connection

- **SSH**: Run `ssh -T git@github.com`. If you see the success message, SSH is set up and you can push.  
- **HTTPS**: Run `git push -u origin master` (or `main`). If Git prompts for username/password (use your token as password) and the push succeeds, authentication is working.

Then do the first commit and push:

```bash
cd /well/jknight/users/ops851/Practice/Trajactory/script/Geneformer

# If "git branch" shows nothing, make the first commit (this creates the branch):
git add .
git commit -m "Initial commit: Geneformer minimal scripts"

# Add remote (replace with your repo URL)
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git

# Push (use the branch you actually have; run "git branch" to see it)
git branch
git push -u origin $(git branch --show-current)
# Or explicitly: git push -u origin main   (if that's what git branch shows)
```

If `origin` already exists, update the URL:

```bash
git remote set-url origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
```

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

**PBMC fine-tune + KO/OE:** For fine-tuning on local PBMC data (disease, severity, cell type) and running in silico KO/OE for a specific gene, see **`PBMC_finetune_KO_OE.ipynb`** (Jupyter notebook). Set `GENE_A_ENSEMBL_ID` and paths at the top, then run cells in order.

## References

- [Geneformer on Hugging Face](https://huggingface.co/ctheodoris/Geneformer)
- [Docs](https://geneformer.readthedocs.io/)
- Theodoris et al., *Nature* (2023); Chen et al., *bioRxiv* (2024).
