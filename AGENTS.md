# vietz.dev

Personal portfolio of Justin Vietz. People investigating `vietz.dev` or Justin's `@vietz.dev` email address should find the person behind them. Justin is employed and is not seeking a new role, so the site must not imply job availability.

## Guardrails

- **Facts about Justin come only from Justin.** Roles, dates, employers, skills, projects and bio text must be given by the user or already be on the site. When a fact is missing, ask.
- **Profile facts are duplicated with no shared source.** When one changes, update every copy in the same change:
  - `src/cv/cv.yaml`: the CV (experience, skills, education); the CV page and the PDF download are both built from it
  - `src/pages/index.astro`: quick facts and intro
  - `public/llms.txt`: AI-readable profile that LLMs use to describe Justin
  - `src/pages/impressum.astro`: name and address
- **Legal pages follow German law.** The site is English; `impressum.astro` and `datenschutz.astro` are German on purpose. Any new third-party request (font, script, embed, analytics, host) must be declared in `datenschutz.astro`, so self-host where possible. Confirm legal wording with the user before changing it.

## Working with Astro

- **Check Astro APIs against current docs before writing them.** This is Astro 7; models often suggest older patterns (content collections especially). Use the Astro Docs MCP server (`https://mcp.docs.astro.build/mcp`, configured in `.mcp.json`) or https://docs.astro.build.
- **Install through the CLI.** Official integrations: `pnpm astro add <name>`. Other packages: `pnpm add <name>`. This keeps `package.json` and `astro.config.mjs` consistent.
- **The CV PDF is built with Typst.** `src/pages/CV_EN.pdf.ts` runs the Typst CLI on `src/cv/cv.typ` during `astro build` and `astro dev`, so `typst` must be on PATH: `mise install` gets the version pinned in `mise.toml`, and the Dockerfile copies the same version.
- **The dev server runs detached for agents.** `pnpm dev` returns immediately; the URL and PID are in `.astro/dev.json`, and `GET /_astro/status` returns `{"ok": true}` when it is ready.
