# Getting started

This site is built with [VitePress](https://vitepress.dev/) and published by
GitHub Actions to [GitHub Pages](https://pages.github.com/).

## Prerequisites

Install Node.js 24.22.3. The exact version is in `.node-version` at the
repository root. npm comes with that Node release (npm 11 is what CI uses).

## Clone and install

```bash
git clone https://github.com/samuel-poirier/github-pages-docs-demo.git
cd github-pages-docs-demo
npm ci
```

`npm ci` installs the lockfile as-is. Use it locally and in CI so the two
match.

## Dev server

```bash
npm run dev
```

Open `http://127.0.0.1:5173/github-pages-docs-demo/`.

The dev server uses the same `base` as production
(`/github-pages-docs-demo/`). A request to `http://127.0.0.1:5173/` is not
the site root.

## Production build

```bash
npm run build
npm run preview
```

The preview listens on `http://127.0.0.1:4173/github-pages-docs-demo/`. HTML
is written to `docs/.vitepress/dist`.

## Published URL

Pushes to `main` run the `Deploy GitHub Pages` workflow. When that deploy
succeeds, the site is at:

`https://samuel-poirier.github.io/github-pages-docs-demo/`

A pull request does not update that URL. The PR runs the validation checks
and uploads the built HTML as an artifact. See the
[FAQ](./reference/faq.md).
