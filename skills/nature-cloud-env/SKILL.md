---
name: nature-cloud-env
description: Cloud runtime, GitHub AI-skills sync, and path reference for the migrated nature-* research skills suite (Python venv, md-to-word, LibreOffice, Poppler, Pandoc, Noto CJK fonts, and sibling nature-shared resources).
---

# Nature Research Suite & AI-Skills Cloud Environment

All skills are centrally version-controlled in GitHub repository `alk-zhao/AI-skills` (`/home/antigravity/alk-zhao/AI-skills/skills/`) and synced into `/home/antigravity/.agents/skills/` via `sync.sh`.

All 25 `nature-*` research skills (including `nature-shared`) are installed side-by-side under `/home/antigravity/.agents/skills/` so relative paths such as `../nature-shared/core/...` and `../nature-shared/journal-formats/...` work directly on disk.

## Installed Runtime & Tools

- **Python venv (on `PATH`)**: `/home/antigravity/.venvs/skills-python/bin/python3`
  - Includes: `pymupdf`, `pdfplumber`, `pypdf`, `pypdfium2`, `python-docx`, `python-pptx`, `md-to-word-docx` (`md-to-word`), `pandas`, `scipy`, `seaborn`, `matplotlib`, `openpyxl`, `pybliometrics`, `mcp`, `latex2mathml`, `mammoth`, `openai`, `PyYAML`, `jsonschema`.
- **Document & Rendering CLIs**: `libreoffice` / `soffice`, `pandoc`, `pdftoppm`, `pdftotext`, `fc-match`.
- **Chinese / CJK Fonts**: `Noto Sans CJK SC` / `Noto Serif CJK SC` via `fonts-noto-cjk`.

## Syncing & Updating Skills (`alk-zhao/AI-skills`)

- Pull latest skills from GitHub & sync to `~/.agents/skills`:
  ```bash
  /home/antigravity/alk-zhao/AI-skills/sync.sh --pull
  ```
- Collect local skill edits back into the Git repository for committing:
  ```bash
  /home/antigravity/alk-zhao/AI-skills/sync.sh --collect
  ```

## Notes for Cloud Usage

- Replace any legacy Windows paths (`D:\codex\runtimes\skills-python\Scripts\python.exe`, `md-to-word.exe`) with `python3` and `md-to-word` from `PATH`.
- Optional API keys (e.g. OpenAI / OpenRouter / Scopus / Firecrawl / institutional credentials) are never stored in `AI-skills` or `env-setup.sh`; request them via `<credential-card>` when a specific workflow needs them.
