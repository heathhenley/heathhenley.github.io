# heathhenley.github.io

Hugo blog using the `pickles` theme (git submodule in `themes/pickles`). Pushes to `main` build with Hugo 0.118.2 and deploy to GitHub Pages (`.github/workflows/gh-pages.yml`).

- Setup: `.agents/setup` initializes the theme submodule and installs Hugo 0.118.2 to `~/.local/bin`. Keep its `HUGO_VERSION` in sync with the workflow.
- Build: `hugo --minify` writes the site to `public/`, as CI does. A clean build with no errors or warnings is the check.
- Preview: `amp orb services ensure` starts the `site` service from `.amp/services.yaml` (Hugo dev server with drafts) and prints its portal URL.
