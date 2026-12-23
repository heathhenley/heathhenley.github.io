# heathhenley.github.io

- Build the Astro site with `npm ci`, `npm run check`, then `npm run build`, as CI does. Only pushes to `main` publish `dist/` to `gh-pages`.
- Run `amp orb services ensure` for both previews. `site` includes drafts and future posts. Refresh the static preview with `amp orb service restart build`.
- Keep existing post URLs and RSS item GUIDs stable. Notes can reference posts without moving them out of `content/posts/`.
