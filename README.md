# Heimaredis

Study workspace for learning Redis in a structured way.

## Goals

- Learn Redis basics, data structures, and core features step by step.
- Use imported course notes and example projects directly as the main study material.
- Build small labs for each topic instead of mixing all experiments together.
- Turn key concepts into runnable projects such as cache, rate limiter, and lock demo.
- Let Codex organize, explain, and extract what matters while you focus on learning.

## Current Status

- Phase: workspace setup
- Current roadmap: `docs/00-roadmap/`
- Primary study material: `references/courses/heima-redis/`
- Suggested first lab: `labs/01-cli-and-strings/`
- Suggested first project: `projects/01-cache-demo/`

## Layout

- `docs/`: Codex-curated study guides, extracted notes, and roadmap
- `references/`: imported course notes, reference projects, official docs, and links
- `env/`: shared Docker and Redis config
- `labs/`: topic-based experiments
- `projects/`: your own practice projects
- `templates/`: reusable skeletons for new labs and projects
- `archive/`: old trials and temporary material

## Study Flow

1. Read or ask from `references/`, especially `references/courses/heima-redis/`.
2. Let Codex extract the useful parts into `docs/` when you need a cleaner version.
3. Verify commands and small cases in `labs/`.
4. Turn recurring patterns into runnable work in `projects/`.

## Conventions

- Keep directory names in English.
- Use numbered folders when order matters.
- Prefer Markdown for guides, summaries, and extracted notes.
- Add one `README.md` per folder when navigation needs context.
- Reuse `env/` for shared Redis setup before creating project-specific config.
- Imported course notes can be used directly; you do not need to rewrite them by hand.

## Suggested Next Steps

1. Fill in `docs/00-roadmap/README.md` with your weekly plan.
2. Review `references/courses/heima-redis/README.md` to map imported material into your study path.
3. Start from `docs/01-basics/README.md` if you want a guided entry instead of reading raw course files directly.
4. Start Redis from `env/docker/docker-compose.yml`.
5. Record the first command-line lab in `labs/01-cli-and-strings/`.
6. Use `templates/` when creating a new topic or project.
