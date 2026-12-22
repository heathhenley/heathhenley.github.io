# heathhenley.github.io

The redesign runs on [Astro](https://astro.build/). Production still uses Hugo on `main`.

With Node.js 22.23.4 or newer, run `npm ci`, then `npm run dev` to preview edits, drafts and future posts. Run `npm run check` and `npm run build`, then `npm run preview` to serve the static site from `dist/` without drafts or future posts.

In an Amp orb, `amp orb services ensure` starts both previews. The `site` portal updates as you edit. Run `amp orb service restart build` to refresh the static preview.

Keep Markdown in `content/` and assets in `static/`. Write inline math as `$x^2$` and put `$$` on its own line before and after display math. Escape literal dollar signs as `\$`. Astro renders equations as MathML at build time, so posts need no math flag or client-side script.

## Writing notes

Create `content/notes/my-note.md`. Only the title is required. The first tag groups the note on `/notes/`, all tags are searchable, and `lastmod` adds an optional updated date. Notes stay out of Latest writing and RSS.

```md
---
title: Spiral grids
tags: [math, experiments]
---

See [[knight-spiral|Knight spirals]].
```

For Obsidian, open `content/` as a vault and set **Files and links → Default location for new attachments** to **Same folder as current file**. Link notes by filename (`[[knight-spiral]]`) or use a path from the notes folder. The target lists incoming links under **Linked from**. Embed images with `![[pattern.png|A spiral grid]]` or `![A spiral grid](./pattern.png)`.

Use `draft: true` for unfinished notes in the live preview. This is a public repository, so keep private notes outside it.
