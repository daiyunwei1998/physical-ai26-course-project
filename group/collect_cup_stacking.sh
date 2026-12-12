#!/usr/bin/env bash
# Collect Cup Stacking demos with the scripted state machine (headless).
# Usage (in the repo root on the sim machine):
#   bash group/collect_cup_stacking.sh <repo_name> <num_demos> [num_envs] [diverse 0|1]
# Example (round 1): bash group/collect_cup_stacking.sh cup_stacking_r1 330 4 1
set -euo pipefail
REPO_NAME="${1:?repo name}"; NUM_DEMOS="${2:?num demos}"; NUM_ENVS="${3:-1}"; DIVERSE="${4:-1}"
HF_USER="${HF_USER:-daiyunwei1998}"
source scripts/sim_env.sh
export CP_DIVERSE="${DIVERSE}"
python scripts/datagen/generate.py \
  --task HCIS-CupStacking-SingleArm-v0 \
  --num_demos "${NUM_DEMOS}" --num_envs "${NUM_ENVS}" \
  --device cuda --enable_cameras --headless \
  --record --use_lerobot_recorder \
  --lerobot_dataset_repo_id "${HF_USER}/${REPO_NAME}"
