# House style — ATS-safe, recruiter-neutral

Resolved by Karl 2026-06-15 (Resume Forge spec, Call 4); carried into resume-loop.

- **Serif**: New Computer Modern (Typst's bundled default; LaTeX-recognizable, professional)
- **Single column**, left-aligned — never justified (justification breeds ligature/spacing corruption in extracted text)
- 11pt body, 0.7in margins
- **No** color, graphics, tables, multi-column layouts, icons, or accent rules
- Structure: name/contact header → summary (≤3 lines) → experience (reverse-chron, bullets) → skills (compact lines) → projects → education
- Markdown source of truth; `bin/render.sh` renders and certifies

Rationale: the primary channel is warm intros, where the resume confirms an impression rather than makes one — clean single-column serif is simultaneously the most parser-safe and the most human-credible format, so there is no ATS-vs-human trade-off to manage.
