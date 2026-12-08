#!/usr/bin/env bash
set -euo pipefail

GITHUB_REPO_URL="https://github.com/alk-zhao/AI-skills.git"
REPO_DIR="/home/antigravity/alk-zhao/AI-skills"
VENV_DIR="/home/antigravity/.venvs/skills-python"
SKILLS_DIR="/home/antigravity/.agents/skills"

# 1. Install system tools & CJK fonts needed by nature-* skills (idempotent)
NEED_APT=0
for bin in soffice pandoc pdftoppm fc-match; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    NEED_APT=1
    break
  fi
done
if [ "$NEED_APT" -eq 0 ]; then
  if ! fc-match "Noto Sans CJK SC" 2>/dev/null | grep -qi "Noto"; then
    NEED_APT=1
  fi
fi

if [ "$NEED_APT" -eq 1 ]; then
  sudo DEBIAN_FRONTEND=noninteractive apt-get update -qq
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends \
    libreoffice-impress libreoffice-writer libreoffice-calc \
    poppler-utils pandoc fonts-noto-cjk fontconfig
  fc-cache -f
fi

# 2. Create/update shared Python runtime for nature-* skills (idempotent)
mkdir -p "$(dirname "$VENV_DIR")"
if [ ! -x "$VENV_DIR/bin/python" ]; then
  if command -v uv >/dev/null 2>&1; then
    uv venv "$VENV_DIR" --python python3
  else
    python3 -m venv "$VENV_DIR"
  fi
fi

REQ_FILE="$VENV_DIR/requirements.in"
cat <<'EOF' > "$REQ_FILE"
# Combined constraints for nature-* research skills
mcp>=1.0.0,<2.0.0
requests>=2.28.0,<3.0.0
toml>=0.10.2,<2.0.0
lxml>=4.9.0,<6.0.0
pybliometrics>=4.4.1,<5.0.0
defusedxml>=0.7.1,<1.0.0
pdfplumber>=0.11.0
pypdf>=4.0.0
PyYAML>=6.0.0
jsonschema>=4.0.0
PyMuPDF>=1.24.0,<2.0.0
pypdfium2>=4.30.0
Pillow>=10.0.0
numpy>=1.26.0
openai>=2.0.0
latex2mathml>=3.77.0
mammoth>=1.6.0
matplotlib>=3.8.0
python-docx>=1.1.0
python-pptx>=0.6.21
pandas
scipy
seaborn
openpyxl
md-to-word-docx
EOF

if ! "$VENV_DIR/bin/python" -c "
import pymupdf, pdfplumber, pypdf, pypdfium2, docx, pptx, pandas, scipy, seaborn, matplotlib, openpyxl, yaml, jsonschema, mcp, pybliometrics, mammoth, latex2mathml, openai
" >/dev/null 2>&1 || [ ! -x "$VENV_DIR/bin/md-to-word" ]; then
  if command -v uv >/dev/null 2>&1; then
    uv pip install --python "$VENV_DIR/bin/python" -r "$REQ_FILE"
  else
    "$VENV_DIR/bin/pip" install --no-input -q -r "$REQ_FILE"
  fi
fi

# Persist PATH in ~/.bashrc (strip non-interactive early-return guard first)
sed -i '/case \$- in/,/esac/d' "$HOME/.bashrc" 2>/dev/null || true
PATH_LINE='export PATH="/home/antigravity/.venvs/skills-python/bin:$PATH"'
grep -qxF "$PATH_LINE" "$HOME/.bashrc" || echo "$PATH_LINE" >> "$HOME/.bashrc"
export PATH="/home/antigravity/.venvs/skills-python/bin:$PATH"

# 3. Clone or update alk-zhao/AI-skills from GitHub and sync skills into ~/.agents/skills
if command -v gh >/dev/null 2>&1; then
  gh auth status >/dev/null 2>&1 || true
fi

if [ -d "$REPO_DIR/.git" ]; then
  git -C "$REPO_DIR" pull --ff-only 2>/dev/null || true
else
  mkdir -p "$(dirname "$REPO_DIR")"
  if command -v gh >/dev/null 2>&1 && gh repo clone alk-zhao/AI-skills "$REPO_DIR" -- --depth=1 2>/dev/null; then
    :
  else
    git clone --depth=1 "$GITHUB_REPO_URL" "$REPO_DIR"
  fi
fi

chmod +x "$REPO_DIR/sync.sh"
"$REPO_DIR/sync.sh" --target "$SKILLS_DIR"
date -u +"%Y-%m-%dT%H:%M:%SZ" > "$SKILLS_DIR/.nature-suite-synced"

echo "env-setup.sh (GitHub alk-zhao/AI-skills) completed successfully."
