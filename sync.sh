#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${HOME}/.agents/skills"
ENABLE_ALL=0
INCLUDE_DISABLED=0
USE_SYMLINK=0
DO_PULL=0
DO_COLLECT=0
FORCE_ALL=0
CATEGORIES=()

usage() {
  cat <<'EOF'
Usage: ./sync.sh [OPTIONS]

Sync skills between alk-zhao/AI-skills (skills/<skill-name>/) and local agent directories.

Options:
  --target <dir>         Target skills directory (default: ~/.agents/skills)
                         Examples: ~/.agents/skills, ~/.gemini/skills, ~/.claude/skills
  --category <name>      Sync only specified category (repeatable):
                         nature-research | dev-workflow | academic-writing |
                         firecrawl | career-resume | artifact-templates
  --enable-all           Enable all skills including disabled_by_default (career-resume)
  --include-disabled     Copy disabled_by_default skills as .SKILL.md.disabled
  --force                Do not skip non-nature skills already active in ~/.gemini/skills
  --symlink              Symlink skill folders instead of copying files
  --pull                 Run 'git pull --ff-only' before syncing
  --collect              Reverse-sync local edits from ~/.agents/skills and ~/.gemini/skills
                         back into this repository's skills/ directory
  -h, --help             Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      TARGET_DIR="$2"
      shift 2
      ;;
    --category)
      CATEGORIES+=("$2")
      shift 2
      ;;
    --enable-all)
      ENABLE_ALL=1
      shift
      ;;
    --include-disabled)
      INCLUDE_DISABLED=1
      shift
      ;;
    --force)
      FORCE_ALL=1
      shift
      ;;
    --symlink)
      USE_SYMLINK=1
      shift
      ;;
    --pull)
      DO_PULL=1
      shift
      ;;
    --collect)
      DO_COLLECT=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ "$DO_PULL" -eq 1 ]]; then
  if git -C "$REPO_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "Pulling latest changes from GitHub..."
    git -C "$REPO_DIR" pull --ff-only || echo "Warning: git pull skipped or failed." >&2
  fi
fi

PYTHON_BIN="python3"
if [[ -x "/home/antigravity/.venvs/skills-python/bin/python" ]]; then
  PYTHON_BIN="/home/antigravity/.venvs/skills-python/bin/python"
fi

"$PYTHON_BIN" - "$REPO_DIR" "$TARGET_DIR" "$ENABLE_ALL" "$INCLUDE_DISABLED" "$USE_SYMLINK" "$DO_COLLECT" "$FORCE_ALL" "${CATEGORIES[@]}" <<'PYEOF'
import json
import os
import shutil
import sys

repo_dir = sys.argv[1]
target_dir = os.path.expanduser(sys.argv[2])
enable_all = sys.argv[3] == "1"
include_disabled = sys.argv[4] == "1"
use_symlink = sys.argv[5] == "1"
do_collect = sys.argv[6] == "1"
force_all = sys.argv[7] == "1"
selected_cats = sys.argv[8:]

skills_src = os.path.join(repo_dir, "skills")
config_path = os.path.join(repo_dir, "skills-config.json")
config = json.load(open(config_path, encoding="utf-8"))
disabled_set = set(config.get("disabled_by_default", []))
categories_map = config.get("categories", {})

ignore_fn = shutil.ignore_patterns(
    "__pycache__", "*.pyc", "*.pyo", ".DS_Store", ".pytest_cache", "node_modules", ".venv"
)

if do_collect:
    collected = 0
    for local_root in [os.path.expanduser("~/.agents/skills"), os.path.expanduser("~/.gemini/skills")]:
        if not os.path.isdir(local_root):
            continue
        for name in sorted(os.listdir(local_root)):
            src = os.path.join(local_root, name)
            if not os.path.isdir(src) or os.path.islink(src):
                continue
            # Prefer ~/.agents/skills for nature-* skills
            if local_root.endswith(".gemini/skills") and name.startswith("nature-") and os.path.isdir(os.path.expanduser(f"~/.agents/skills/{name}")):
                continue
            dst = os.path.join(skills_src, name)
            if os.path.exists(dst):
                shutil.rmtree(dst)
            shutil.copytree(src, dst, ignore=ignore_fn)
            dis = os.path.join(dst, ".SKILL.md.disabled")
            sk = os.path.join(dst, "SKILL.md")
            if os.path.exists(dis):
                if not os.path.exists(sk):
                    os.rename(dis, sk)
                else:
                    os.remove(dis)
            collected += 1
    print(f"Collected {collected} skill directories back into {skills_src}")
    sys.exit(0)

if selected_cats:
    wanted = set()
    for c in selected_cats:
        if c not in categories_map:
            raise SystemExit(f"Unknown category '{c}'. Available: {', '.join(categories_map)}")
        wanted.update(categories_map[c])
    skill_names = sorted(s for s in os.listdir(skills_src) if s in wanted)
else:
    skill_names = sorted(s for s in os.listdir(skills_src) if os.path.isdir(os.path.join(skills_src, s)))

gemini_dir = os.path.expanduser("~/.gemini/skills")
agents_default = os.path.abspath(target_dir) == os.path.abspath(os.path.expanduser("~/.agents/skills"))

os.makedirs(target_dir, exist_ok=True)
installed_enabled = 0
installed_disabled = 0
skipped_duplicate = 0
skipped_disabled = 0

for name in skill_names:
    src = os.path.join(skills_src, name)
    if not os.path.isdir(src):
        continue

    is_disabled = (name in disabled_set) and not enable_all and (not selected_cats or "career-resume" not in selected_cats)
    if is_disabled and not include_disabled:
        skipped_disabled += 1
        continue

    # Avoid duplicate registration if skill is already active in ~/.gemini/skills (except nature-* suite which must stay together in ~/.agents/skills)
    if (
        agents_default
        and not force_all
        and not name.startswith("nature-")
        and os.path.isfile(os.path.join(gemini_dir, name, "SKILL.md"))
    ):
        skipped_duplicate += 1
        continue

    dst = os.path.join(target_dir, name)
    if os.path.islink(dst) or os.path.isfile(dst):
        os.unlink(dst)
    elif os.path.isdir(dst):
        shutil.rmtree(dst)

    if use_symlink and not is_disabled:
        os.symlink(src, dst)
        installed_enabled += 1
    else:
        shutil.copytree(src, dst, ignore=ignore_fn)
        if is_disabled:
            sk = os.path.join(dst, "SKILL.md")
            dis = os.path.join(dst, ".SKILL.md.disabled")
            if os.path.exists(sk):
                os.rename(sk, dis)
            installed_disabled += 1
        else:
            installed_enabled += 1

print(
    f"Synced to {target_dir}: {installed_enabled} enabled"
    + (f", {installed_disabled} disabled" if installed_disabled else "")
    + (f", {skipped_duplicate} already active in ~/.gemini/skills" if skipped_duplicate else "")
    + (f", {skipped_disabled} disabled_by_default skipped (use --enable-all to include)" if skipped_disabled else "")
)
PYEOF
