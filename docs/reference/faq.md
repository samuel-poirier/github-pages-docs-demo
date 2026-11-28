# FAQ

## Where is the site published?

`https://samuel-poirier.github.io/github-pages-docs-demo/`

That is a project site. The repository name is the path. It is not a user
site at the domain root.

## Why do asset URLs include the repository name?

`docs/.vitepress/config.mts` sets:

```ts
const base = "/github-pages-docs-demo/";
```

VitePress writes root-absolute links such as
`/github-pages-docs-demo/getting-started.html`. GitHub Pages serves the site
from that path. The local dev server uses the same prefix, so a link that
works locally works in production.

## Why do pages end in `.html`?

`cleanUrls` is `false`. GitHub Pages stores and serves files. A request for
`/getting-started` does not map to `getting-started.html`. Directory URLs
such as `/guides/` work only because the file is `guides/index.html`, which
Pages serves for that directory. Enabling clean URLs would make the in-page
links 404 on Pages.

## What runs on a pull request?

The `PR validation` workflow. Its job names are the required status checks:

- `build`
- `links`
- `markdown`
- `spelling`
- `format`

`build` runs `vitepress build` (broken internal links fail it) and uploads
the HTML as the `site` artifact. `links` downloads that artifact and runs
lychee against it. The other three jobs lint Markdown, spelling, and
formatting. Details and fixes are in the repository
[README](https://github.com/samuel-poirier/github-pages-docs-demo/blob/main/README.md).

## Does a pull request update the live site?

No. Publishing runs only from `Deploy GitHub Pages`, on a push to `main` or a
manual run of that workflow. The pull request uploads the `site` artifact so
you can download the HTML without a second host.

GitHub Pages through `actions/deploy-pages` has one production URL per
repository. The action's preview flag is a private alpha and is not available
on public repositories. A branch-based preview URL would require the Pages
source to be a branch, which this repo does not use.

## What has to be true before the first deploy?

The Pages source has to be GitHub Actions, and `main` has to require the five
pull request jobs above. The repository README has the click-path. The deploy
workflow asks `actions/configure-pages` to select the GitHub Actions source
when the token is allowed to, then uploads the site with
`actions/upload-pages-artifact` and publishes it with `actions/deploy-pages`.
