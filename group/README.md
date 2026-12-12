# Group notes: Cup Stacking (NTHU, Entry Level)

Fork-style copy of `HCIS-lab/physical-ai26-course-project` with our data-collection changes.
Upstream is kept as the `upstream` remote; fetch course updates from there only.

## Datasets
| Round | Dataset | Collection settings |
|---|---|---|
| 0 (baseline) | `daiyunwei1998/cup_stacking` | course defaults (commit 99327bf), 50 attempts |
| 1 | `daiyunwei1998/cup_stacking_r1` | env ranges = eval ranges (A) + `CP_DIVERSE=1` (B) |

## Round 1 changes
**A. Environment randomization** (`tasks/cup_stacking/cup_stacking_env_cfg.py`), matched to `eval/cup_stacking_eval.py`:
- Cup nominal positions moved to the eval nominals: blue (8.90, 6.48), pink (9.10, 6.48).
- Cup position range +-0.11 m for both cups (eval +-0.10 m; default was blue +-0.05, pink +0.02..+0.05).
- Light intensity 2000-8500 (eval 2500-8000; default 4500-5500).
- Color temperature 2800-6800 K (eval 3000-6500 K; default 5300-5900 K).
- Task text by name / by color 50/50 (default 99/1).

**B. State-machine diversity** (`datagen/state_machine/cup_stacking.py`, only with `CP_DIVERSE=1`):
- Gripper yaw offset +-0.4 rad (default +-0.15).
- Per-episode height jitter: hover +-3 cm, pre-grasp +-1 cm, lift/carry +-4 cm, release +-0.5 cm.
- Per-episode speed factor 0.8-1.25 (step size and phase lengths; grasp phase length unchanged).
- Curved carry path: lateral bump up to 6 cm in the move-above-pink phase.

Evaluation always uses `eval/`, so these changes affect only the recorded data.

## Environment notes
- Isaac Sim 5.1 needs NVIDIA driver 580.x: Vast **VM** template "Ubuntu 22.04 VM" + RTX 4090 works; Docker instances with 590+/620 drivers segfault in `librtx.scenedb`.
- RTX 50xx: the general `.venv` needs torch cu128 (PyPI torch 2.7.0 is cu126, no sm_120).

## Reproduce from scratch
1. Rent a Vast **VM** ("Ubuntu 22.04 VM" template), RTX 4090, 120 GB disk; add the SSH key before renting.
2. Check: `systemd-detect-virt` = kvm, `nvidia-smi` driver 580.x, `vulkaninfo --summary` lists the GPU.
3. Stop Ubuntu from upgrading the driver mid-session (it caused a driver/library mismatch once):
   ```bash
   systemctl disable --now apt-daily.timer apt-daily-upgrade.timer unattended-upgrades
   apt-mark hold $(dpkg -l | awk '/nvidia|linux-image|linux-headers|linux-generic/ && /^ii/{print $2}')
   ```
4. Install: `apt-get install -y git make cmake build-essential ffmpeg curl libglu1-mesa libxt6 libx11-6 libvulkan1 vulkan-tools`, install uv, clone this repo, `git submodule update --init --recursive`, `make install-sim`, `make install-gen`.
5. Round 0 (course defaults, commit 99327bf task config): `generate.py --num_demos 50 ... --lerobot_dataset_repo_id daiyunwei1998/cup_stacking` → 34/50 saved.
6. Round 1: `bash group/collect_cup_stacking.sh cup_stacking_r1 330 4 1`.

## Status (2026-12-12)
Round-1 trial (A+B, 4 envs) succeeded 2/8; cause not yet isolated (next: A-only with 4 envs vs A+B with 1 env).
