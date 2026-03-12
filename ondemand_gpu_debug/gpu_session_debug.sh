#!/bin/bash
# Run this script *inside* an Interactive GPU session (e.g. from the VNC desktop
# terminal, or by sourcing it from before.sh/after.sh in your batch_connect app).
# It prints and optionally saves key env and GPU state for debugging.
#
# Canonical path: /well/jknight/users/ops851/Practice/Trajactory/script/Geneformer/ondemand_gpu_debug/gpu_session_debug.sh
#
# Usage:
#   bash /path/to/gpu_session_debug.sh
#   bash /path/to/gpu_session_debug.sh --save   # also write to gpu_session_debug_<date>.log

set -e
SAVE_LOG=""
[[ "${1:-}" == "--save" ]] && SAVE_LOG="gpu_session_debug_$(date +%Y%m%d_%H%M%S).log"

log() {
  echo "$@"
  [[ -n "$SAVE_LOG" ]] && echo "$@" >> "$SAVE_LOG"
  true
}

log "===== Interactive GPU session debug ====="
log "Date: $(date -Iseconds 2>/dev/null || date)"
log "Host: $(hostname)"
log "User: $USER"
log "PWD: $PWD"
log ""

log "--- Environment ---"
log "DISPLAY=${DISPLAY:-<not set>}"
log "XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-<not set>}"
log "PIP_CACHE_DIR=${PIP_CACHE_DIR:-<not set>}"
log "TMPDIR=${TMPDIR:-<not set>}"
log "PATH (first 3): $(echo "$PATH" | tr ':' '\n' | head -3 | tr '\n' ' ')"
log "WEBSOCKIFY_CMD=${WEBSOCKIFY_CMD:-<not set>}"
log "FSLSUB_NESTED=${FSLSUB_NESTED:-<not set>}"
log ""

# If cache/temp not set, offer default and let user confirm or override
DEFAULT_PIP_CACHE="/well/jknight/users/ops851/.pip_cache"
DEFAULT_TMPDIR="/well/jknight/users/ops851/.pip_tmp"
OLD_PIP_CACHE_DIR="${PIP_CACHE_DIR:-}"
OLD_TMPDIR="${TMPDIR:-}"
NEED_PIP_CACHE=""
NEED_TMPDIR=""
REACTIVATE=""
[[ -z "${PIP_CACHE_DIR:-}" ]] && NEED_PIP_CACHE=1
[[ -z "${TMPDIR:-}" ]] && NEED_TMPDIR=1

if [[ -n "$NEED_PIP_CACHE" || -n "$NEED_TMPDIR" ]]; then
  log "--- Pip cache / TMPDIR (not set - suggest defaults) ---"
  if [[ -n "$NEED_PIP_CACHE" ]]; then
    log "PIP_CACHE_DIR is not set. Default: $DEFAULT_PIP_CACHE"
  fi
  if [[ -n "$NEED_TMPDIR" ]]; then
    log "TMPDIR is not set. Default: $DEFAULT_TMPDIR"
  fi
  if [[ -t 1 ]]; then
    if [[ -n "$NEED_PIP_CACHE" ]]; then
      echo -n "Use default PIP_CACHE_DIR? [Y/n] or type path: "
      read -r reply
      reply="${reply:-Y}"
      if [[ "${reply^^}" == "N" || "${reply^^}" == "NO" ]]; then
        log "Skipped setting PIP_CACHE_DIR."
      else
        if [[ -n "$reply" && "${reply^^}" != "Y" && "${reply^^}" != "YES" ]]; then
          DEFAULT_PIP_CACHE="$reply"
        fi
        export PIP_CACHE_DIR="$DEFAULT_PIP_CACHE"
        mkdir -p "$PIP_CACHE_DIR"
        log "Set PIP_CACHE_DIR=$PIP_CACHE_DIR (current session)"
        [[ "$PIP_CACHE_DIR" != "$OLD_PIP_CACHE_DIR" ]] && REACTIVATE=1
      fi
    fi
    if [[ -n "$NEED_TMPDIR" ]]; then
      echo -n "Use default TMPDIR? [Y/n] or type path: "
      read -r reply
      reply="${reply:-Y}"
      if [[ "${reply^^}" == "N" || "${reply^^}" == "NO" ]]; then
        log "Skipped setting TMPDIR."
      else
        if [[ -n "$reply" && "${reply^^}" != "Y" && "${reply^^}" != "YES" ]]; then
          DEFAULT_TMPDIR="$reply"
        fi
        export TMPDIR="$DEFAULT_TMPDIR"
        mkdir -p "$TMPDIR"
        log "Set TMPDIR=$TMPDIR (current session)"
        [[ "$TMPDIR" != "$OLD_TMPDIR" ]] && REACTIVATE=1
      fi
    fi
    log "To set permanently for Geneformer env: conda env config vars set PIP_CACHE_DIR=${PIP_CACHE_DIR:-$DEFAULT_PIP_CACHE} TMPDIR=${TMPDIR:-$DEFAULT_TMPDIR} ; then conda deactivate && conda activate Geneformer"
    if [[ -n "$REACTIVATE" ]]; then
      log "Path(s) differ from current environment. Reactivate your environment:"
      log "  conda deactivate && conda activate Geneformer"
      if command -v conda &>/dev/null; then
        log "Running now..."
        conda deactivate 2>/dev/null || true
        conda activate Geneformer 2>/dev/null || log "Run in your shell: conda deactivate && conda activate Geneformer"
      fi
    fi
  else
    log "Run this script from a terminal to confirm or change these defaults."
    log "One-time persistent: conda env config vars set PIP_CACHE_DIR=$DEFAULT_PIP_CACHE TMPDIR=$DEFAULT_TMPDIR ; conda deactivate && conda activate Geneformer"
  fi
  log ""
fi

log "--- GPU ---"
if command -v nvidia-smi &>/dev/null; then
  log "nvidia-smi:"
  nvidia-smi 2>&1 | while read -r line; do log "$line"; done
else
  log "nvidia-smi: not found (GPU may not be visible or driver not in PATH)"
fi
log ""

log "--- VNC / connection ---"
if [[ -n "${port:-}" ]]; then
  log "port (VNC): $port"
  log "display: ${display:-<not set>}"
  log "host: ${host:-<not set>}"
  log "websocket: ${websocket:-<not set>}"
fi
if [[ -f "connection.yml" ]]; then
  log "connection.yml (current dir):"
  cat connection.yml 2>/dev/null | while read -r line; do log "  $line"; done
elif [[ -f "${BC_OUTPUT_DIR:-.}/connection.yml" ]]; then
  log "connection.yml (BC_OUTPUT_DIR):"
  cat "${BC_OUTPUT_DIR}/connection.yml" 2>/dev/null | while read -r line; do log "  $line"; done
else
  log "connection.yml: not found in PWD or BC_OUTPUT_DIR"
fi
log ""

log "--- Session directory ---"
log "Session root (if set): ${BC_OUTPUT_DIR:-<not set>}"
if [[ -d "${BC_OUTPUT_DIR:-.}" ]]; then
  log "Contents: $(ls -la "${BC_OUTPUT_DIR:-.}" 2>/dev/null | head -20)"
fi
log ""

log "--- Quick checks ---"
if [[ -n "${DISPLAY:-}" ]]; then
  if xdpyinfo -display "$DISPLAY" &>/dev/null; then
    log "DISPLAY $DISPLAY: reachable (xdpyinfo ok)"
  else
    log "DISPLAY $DISPLAY: xdpyinfo failed (display may not be ready)"
  fi
else
  log "DISPLAY not set - GUI apps may fail"
fi
log ""

log "--- Conda/CUDA load (reminder) ---"
log "To load CUDA and open Geneformer env in this session, run:"
log "  module load CUDA/11.8.0"
log "  module load Miniforge3/24.1.2-0"
log "  eval \"\$(conda shell.bash hook)\""
log "  conda activate Geneformer"
log ""
log "One-time: set pip cache/temp to /well (see INTERACTIVE_GPU_PAGE.md):"
log "  conda activate Geneformer"
log "  conda env config vars set PIP_CACHE_DIR=/well/jknight/users/ops851/.pip_cache"
log "  conda env config vars set TMPDIR=/well/jknight/users/ops851/.pip_tmp"
log "  (then conda deactivate && conda activate Geneformer)"
log ""

log "===== End debug ====="
if [[ -n "$SAVE_LOG" ]]; then
  log "Log saved to: $SAVE_LOG"
fi
