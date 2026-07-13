# resume-loop

**A small agentic loop with an evaluation framework — for writing honest resumes in a market that stopped believing them.**

This repository is disclosed voluntarily. If a resume brought you here: yes, it was produced with AI — by this loop, openly, with every fact human-verified against source material. In a market where most AI-assisted applications hide the assistance and inflate the content, this is the opposite bet: **show the harness, verify the claims, let the process itself be the work sample.**

## Why this exists

The 2026 hiring market is an AI-vs-AI arms race: the majority of candidates use LLMs on their applications, screening is increasingly model-assisted, and resumes have converged into what Glassdoor's chief economist called a "sea of sameness" — keyword-matched, uniformly polished, mutually indistinguishable, and frequently embellished. Recruiters respond with suspicion; unverifiable polish now *reads as* fraud texture.

The counter-position isn't less AI. It's **verifiable content + transparent process**:

1. Every claim traces to a **fact base** — an oversupply of sourced, defensible facts maintained by a human. The loop *selects* facts; it never generates them. No number appears in any resume that can't be defended in a live interview.
2. Tailoring means **selection, not rewording**: analyze a job description, infer what the employer is actually screening for, then pick the facts that best answer that screen. The JD's language is never imported wholesale.
3. Every draft faces a **blind review panel** — three different frontier models (Claude, GPT, Gemini), zero context, prompted with a market-faithful screening rubric. Different model families have measurably different screening temperaments (we observed a 29-point spread on identical input), so panel diversity beats prompt engineering.
4. Iteration is **expectation-driven, not score-driven**. Scores get recorded as data, never used as the stop condition — optimizing a number teaches the loop to inflate, which is precisely the failure mode this exists to avoid (Goodhart's law, resume edition). The loop continues while panel feedback is *surprising*, and stops when it's expected and defensible.
5. Rendering is **deterministic** — Markdown → PDF via Typst, no language model anywhere in the render path, followed by an automated text-extraction check that certifies the PDF parses cleanly (ATS-safe) and that must-survive strings arrived byte-intact.

## The loop

```
JD in
  └─► blind 3-model panel (JD + current resume, market screening prompt)
        └─► human + agent review the feedback
              └─► tailoring pass (fact selection from the fact base)
                    └─► fresh 3-model panel (no memory of round one)
                          └─► notice, don't score: was the result unexpected?
                                ├─ yes → learn, tailor again
                                └─ no  → render, verify, ship
```

Resumes live in a **graph**: a base resume (superset, fact-base-complete) with branches per target, each branch recording its parent, the JD, and the panel feedback that shaped it. Feedback patterns cluster by employer type; old branches are read before new ones are cut.

## Contents

- `bin/panel.sh` — run one blind three-model review pass on a JD + resume
- `bin/render.sh` — Markdown → PDF (Typst engine) + parse certification
- `prompts/screen.txt` — the market-simulation screening prompt (sourced from production recruiter prompt libraries; kept faithful, deliberately not tuned)
- `templates/` — ATS-safe house style: single column, serif, no graphics, left-aligned

## What's deliberately absent

The fact base and the resume graph are private — they're the *content*. This repo is the *harness*. The separation is the point: the process is shareable precisely because it contains no claims, only the machinery that keeps claims honest.

---

*Built by Roy Karlo Nuyda with Claude. The loop is itself the demo: forward-deployed engineering is exactly this — designing an evaluation harness around a model, pointing it at a messy real-world process, and keeping the human in the decision seat.*
