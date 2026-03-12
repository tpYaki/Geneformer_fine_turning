# Interactive GPU session (OnDemand Batch Connect) – what it looks like

**This doc lives under**: `/well/jknight/users/ops851/Practice/Trajactory/script/Geneformer/ondemand_gpu_debug`

## What the "Interactive GPU" page is

- **Web UI**: You click "Interactive GPU" (or similar) in the cluster’s OnDemand dashboard and submit a job (partition, QOS, walltime, etc.). After the job starts, you get a **"Connect"** (or "Launch") button.
- **After Connect**: A **browser tab** opens with a **virtual desktop** (VNC over WebSocket). You see a full Linux desktop (often XFCE) running on the **compute node** that has the GPU. You do **not** SSH to the node; you use this in-browser desktop.
- **Under the hood**: On the compute node, the batch script:
  1. Sets a clean environment (e.g. `XDG_RUNTIME_DIR`, `PATH`, unset `LD_LIBRARY_PATH`).
  2. Starts a **TurboVNC** server (display like `:1`, port 5901).
  3. Runs your **desktop startup script** with `DISPLAY=:1` (so GUI apps use that VNC display).
  4. Starts **websockify** so the browser can talk to the VNC port.
  5. Writes **connection.yml** (host, port, password, websocket port) so the dashboard can open the in-browser viewer.

So: **Interactive GPU page = browser tab showing a VNC desktop on a GPU node**, with `DISPLAY` set and GPU available to processes you start in that desktop.

## Typical layout

- **Dashboard**: Job card with "Connect" / "Launch Desktop".
- **After launch**: Single browser tab with the desktop (noVNC or similar); you may be asked for the VNC password (from the batch script).
- **On the node**: `$DISPLAY` is set (e.g. `:1`), `nvidia-smi` works if GPU is allocated, and the session directory contains `connection.yml`, `vnc.log`, `vnc.passwd`, and hooks like `before.sh`, `script.sh`, `after.sh`, `clean.sh`.

## Paths in your setup

- Session root (UUID changes each run):  
  `/users/jknight/ops851/ondemand/data/sys/dashboard/batch_connect/sys/bc_desktop/slurm_gpu_desktop/output/<uuid>/`
- Important files there: `connection.yml`, `script.sh`, `before.sh`, `after.sh`, `vnc.log`, `vnc.passwd`.
- The script you found is the **batch_connect launcher**: it runs on the compute node and starts VNC + your `script.sh` with `DISPLAY` set.

Use the companion script `gpu_session_debug.sh` inside a running Interactive GPU job to print/save these values and confirm GPU, DISPLAY, and ports.

## Conda in the session

The batch launcher runs `conda deactivate` at startup to sanitize the job environment. That does **not** prevent using conda inside the session: in a terminal in the VNC desktop, load the conda module and activate your env. The deactivation only clears whatever was active when the job started.

**How to open conda (e.g. Geneformer env) in the session:**

```bash
module load CUDA/11.8.0
module load Miniforge3/24.1.2-0
eval "$(conda shell.bash hook)"
conda activate Geneformer
```

**One-time: set pip cache and temp to /well (avoid disk quota on home):**

Run once so that every time you use the Geneformer env, pip uses the large filesystem for cache/build instead of `$HOME` (gpfs3). After running, exit and run `conda activate Geneformer` again so the vars take effect.

```bash
conda activate Geneformer
conda env config vars set PIP_CACHE_DIR=/well/jknight/users/ops851/.pip_cache
conda env config vars set TMPDIR=/well/jknight/users/ops851/.pip_tmp
```

Then `conda deactivate` and `conda activate Geneformer` again. You do **not** need to run the `conda env config vars set` commands every time—only once per env.
