---
name: artifact-template-data-analyst
description: "Create a document using the 赵文杰 Data Analyst 中文简历 template and its retained reference file. Use when the user selects this template, names 赵文杰 Data Analyst 中文简历, or explicitly invokes $artifact-template-data-analyst. Editable Word resume with native text boxes and embedded fonts. Preserve the source typography and fixed page positions; edit text inside existing boxes, and check overflow after content changes. Never replace the resume with a full-page image."
---

# 赵文杰 Data Analyst 中文简历

Create a document from this template. Keep the reference file unchanged.

## Workflow

1. Read `artifact-template.json` and resolve its paths relative to this skill directory.
2. Load [@documents](plugin://documents@openai-primary-runtime) and invoke its reference/template workflow with the retained file.
3. Treat the user's prompt and available sources as the content input. Do not invent facts merely to fill a template slot.
4. Clone or import the reference instead of replacing its visual system with generic defaults.
5. Render and verify the finished document, then return the final artifact.

## Fidelity

Preserve page setup, sections, styles, lists, tables, headers, footers, and recurring page elements.

User instructions control requested content and explicit deviations. The retained reference controls layout and formatting where the user has not requested a change.
