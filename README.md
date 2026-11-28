# GitHub Pages docs demo

A static documentation site for [samuel-poirier/github-pages-docs-demo](https://github.com/samuel-poirier/github-pages-docs-demo). GitHub Pages hosts the HTML. GitHub Actions builds it, checks pull requests, and deploys `main`. No paid host and no third-party token.

Published URL, once Pages is pointed at GitHub Actions and `main` has been deployed:

`https://samuel-poirier.github.io/github-pages-docs-demo/`

## What this demonstrates

- A multi-page docs site with a sidebar, a top bar, and in-page links.
- Project Pages under a repository path, via the generator's `base` option.
- A production deploy that uses `actions/upload-pages-artifact` and `actions/deploy-pages` (Pages source: GitHub Actions).
- Pull request checks that fail on a broken build, broken internal links, Markdown issues, spelling, or formatting. The built HTML is uploaded as the `site` artifact.
- Dependabot for the Actions and npm ecosystems.

## Generator

**VitePress 1.6.4** (the current `latest` release, not the 2.0 alpha). Config: `docs/.vitepress/config.mts`.

Why this one:

- Project Pages is served from `/github-pages-docs-demo/`. VitePress `base` is that path. The dev server uses it too, so local links and production links match.
- Missing internal links and missing anchors fail `vitepress build`. `ignoreDeadLinks` is `false`.
- The site, Markdown lint, spelling, and formatting are all npm packages. Dependabot covers `npm` and `github-actions` and nothing else.
- Navigation is `themeConfig.nav` and `themeConfig.sidebar`. Adding a page is a Markdown file plus those entries.

Tradeoffs:

- **Material for MkDocs** has a stricter gate: `mkdocs build --strict` turns every warning into an error, including a page that exists but is missing from `nav`. The theme is in maintenance; upstream support ends on 5 May 2027. Its successor, Zensical, has `zensical build --strict` and a Pages recipe, and it is still pre-1.0. This repo does not start on either.
- **Docusaurus** fits MDX and app-like docs. It is a larger React app than a handful of Markdown pages, and the builds are slower.
- **Astro Starlight** is the closer alternative when you want content collections or Astro components. For an explicit sidebar and a few Markdown files, VitePress is the smaller tool. Starlight does not fail on broken links unless you add a validator. VitePress does it in the build.
- VitePress does not fail the build when a file is missing from the sidebar. Broken links fail; an unlisted page does not. That gap is called out in [Navigation](docs/guides/navigation.md).
- VitePress has no global "warnings are errors" switch. Dead links, missing local assets, and a config that does not load fail the build. Lychee on the built HTML is the second link check.

`cleanUrls` is off. GitHub Pages does not rewrite `/getting-started` to `getting-started.html`. The build emits `getting-started.html`, which Pages can serve.

## Stack

| Piece            | Choice                                                                                      |
| ---------------- | ------------------------------------------------------------------------------------------- |
| Site             | VitePress 1.6.4                                                                             |
| Runtime          | Node.js 24.22.3 (`.node-version`)                                                           |
| Markdown         | `markdownlint-cli2`                                                                         |
| Spelling         | `cspell`, word list in `.cspell/project-words.txt`                                          |
| Formatting       | Prettier, plus EditorConfig (`.editorconfig`) checked by `editorconfig-checker`             |
| Built-site links | lychee 0.24.2 via `lycheeverse/lychee-action@v2`                                            |
| Deploy           | `actions/configure-pages@v6`, `actions/upload-pages-artifact@v5`, `actions/deploy-pages@v5` |
| Updates          | Dependabot, weekly, `github-actions` and `npm`                                              |

Actions are pinned to the current major tag (`@v7`, not a commit SHA) so patch releases apply and Dependabot can open a pull request for the next major. Node is pinned to an exact 24.x release because `editorconfig-checker` 7 requires Node `>= 24.14`.

## Local development

```bash
npm ci
npm run dev
```

Open `http://127.0.0.1:5173/github-pages-docs-demo/`. The path is required. `http://127.0.0.1:5173/` is not the site.

```bash
npm run build          # docs/.vitepress/dist
npm run preview        # http://127.0.0.1:4173/github-pages-docs-demo/
npm run check          # markdown, spelling, formatting, then the build
```

Lychee is a separate binary (CI installs 0.24.2). After a build:

```bash
bash scripts/check-links.sh
```

`scripts/check-links.sh` copies the build to `site-root/github-pages-docs-demo/` and points lychee `--root-dir` at `site-root`, so the root-absolute URLs in the HTML resolve to files. The same flags are in the `links` job. The check is offline: it does not fetch the public internet. GitHub "edit" URLs are not validated, because they point at `main` and a new page is not there until merge.

## Add a page

1. Add `docs/<path>.md` with one top-level `#` heading. See [Writing pages](docs/guides/writing-pages.md).
2. Link to it with a relative `*.md` link or a root-absolute link (`/guides/example`). Do not prefix `/github-pages-docs-demo` in Markdown or in the sidebar. VitePress adds `base`.
3. Register it in `themeConfig.sidebar` in `docs/.vitepress/config.mts`. Sidebar order is also the previous/next footer. Add a `themeConfig.nav` item only for a top-level section. See [Navigation](docs/guides/navigation.md).
4. Run `npm run check`. `vitepress build` fails on a broken internal link. It does not fail if you forget the sidebar entry, so click the new item in `npm run dev`.

If the repository is renamed, change `base` in `docs/.vitepress/config.mts`, the directory name in `scripts/check-links.sh` and in `.github/workflows/pr.yml` (the `site-root/<name>` stage), and the URLs in this README and the docs.

## Pull request checks

Workflow: `.github/workflows/pr.yml` (`PR validation`). It runs on every pull request. There are no path filters, so a docs-only change and a workflow-only change run the same jobs. Renaming a job changes the status check name branch protection stores.

| Job        | What it runs                                                                                                                                                                           | How to fix a failure                                                                                                                                                                                                                                                                                                  |
| ---------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `build`    | `npm run build` (`vitepress build`). Broken internal links, missing anchors, and missing local assets fail here. Uploads `docs/.vitepress/dist` as the `site` artifact (kept 14 days). | The log names the source file and the bad link. Fix the link or add the page. Download `site` from this job to review the HTML.                                                                                                                                                                                       |
| `links`    | Downloads `site`, stages it under `site-root/github-pages-docs-demo/`, runs lychee offline with anchor checks.                                                                         | Lychee prints the URL and the file. A root-absolute link that does not match the base path is a staging bug: `base` and the stage directory must match.                                                                                                                                                               |
| `markdown` | `markdownlint-cli2` on `README.md` and `docs/**/*.md`.                                                                                                                                 | The output is `file:line rule MD0xx`. Fix the Markdown. Line length is off (`MD013`) because Prettier wraps prose.                                                                                                                                                                                                    |
| `spelling` | `cspell` on `README.md` and `docs/**/*.md`.                                                                                                                                            | Correct the word, or add a real project term to `.cspell/project-words.txt` (one word per line). Do not add a typo to the list to go green.                                                                                                                                                                           |
| `format`   | `prettier --check .` and `editorconfig-checker`.                                                                                                                                       | `npm run format` writes Prettier's changes. EditorConfig failures name the rule (line endings, final newline, trailing whitespace, indent). `.editorconfig` is the source of truth. `scripts/check-editorconfig.sh` passes tracked and untracked files, because the checker otherwise ignores files git has not seen. |

`links` depends on `build`. If `build` fails, `links` is skipped. A skipped required check does not count as success, so the pull request stays blocked until both have passed.

There is no deployed pull request preview. `actions/deploy-pages` publishes one site per repository into the `github-pages` environment. Its `preview` input is documented as a private alpha and is not available on public repositories. Serving previews from a `gh-pages` branch would require the Pages source to be that branch, which conflicts with the GitHub Actions source this repo uses. A third-party preview host needs an API token. The `site` artifact is the preview.

## Deployment

Workflow: `.github/workflows/deploy.yml` (`Deploy GitHub Pages`). It runs on a push to `main` and from **Run workflow** in the Actions tab.

Jobs, deliberately not named like the pull request checks:

- `pages-build` checks out the repo, installs from the lockfile, runs `actions/configure-pages@v6` (so the first deploy can select the GitHub Actions source when the token is allowed to), builds, and uploads with `actions/upload-pages-artifact@v5`.
- `pages-deploy` runs `actions/deploy-pages@v5` in the `github-pages` environment. That job is the only one with `id-token: write`. The token is the GitHub Actions OIDC token Pages uses to accept the deployment. `pages: write` is on both jobs; `pages-build` needs it for `configure-pages`.

Concurrency group `pages` does not cancel an in-progress deploy. Pull request runs use a separate group and do cancel older runs for the same pull request.

The deploy workflow does not repeat the linters. `main` is expected to receive only commits that already passed them.

## One-time repository settings

Workflow files do not flip these switches by themselves. `configure-pages` tries to set the Pages source when the workflow token can. Branch protection is a separate API and needs administration on the repository.

### Pages source

1. Open **Settings → Pages**.
2. Under **Build and deployment**, set **Source** to **GitHub Actions**.
3. Save if GitHub asks you to.

Leave the `github-pages` environment without required reviewers. A reviewer rule pauses every production deploy until someone approves it.

If **GitHub Actions** is missing from the source list, the deploy workflow has to exist on the default branch first. Merge the pull request, then set the source, then re-run **Deploy GitHub Pages** if that first push did not publish.

### Branch protection on `main`

Require a pull request, require these status checks to pass, and block force pushes. Do not require an approving review (zero approvals). The check names are the job names, exactly:

- `build`
- `links`
- `markdown`
- `spelling`
- `format`

They show up in the list only after **PR validation** has run once on this repository.

**Ruleset** (current Settings UI):

1. **Settings → Rules → Rulesets → New ruleset → New branch ruleset**.
2. Name: `main`. Enforcement: **Active**.
3. Target branches: include `main` (or the default branch).
4. Enable **Block force pushes**.
5. Enable **Require a pull request before merging**. Required approvals: **0**. Leave "require review from Code Owners" and "require approval of the most recent push" off.
6. Enable **Require status checks to pass**. Add `build`, `links`, `markdown`, `spelling`, and `format`. Leave "require branches to be up to date" off unless you want it.
7. Create the ruleset.

**Classic branch protection**, if you use that screen instead:

1. **Settings → Branches → Add classic branch protection rule** (some accounts still label the button **Add branch protection rule**).
2. Branch name pattern: `main`.
3. Enable **Require a pull request before merging**. Required approvals: **0**.
4. Enable **Require status checks to pass before merging** and add the five job names above.
5. Leave **Allow force pushes** disabled.
6. Save.

Do not rename the jobs later without editing the ruleset. GitHub stores the check name as a string.

### Dependabot

`.github/dependabot.yml` is the whole setup. No secret. Weekly updates for `github-actions` and `npm`. Those pull requests have to pass the same five checks.

## Repository layout

```text
docs/
  index.md                 home page
  getting-started.md
  guides/                  overview plus two guides
  reference/faq.md
  .vitepress/config.mts    base, nav, sidebar
  public/favicon.svg
.github/workflows/pr.yml
.github/workflows/deploy.yml
.github/dependabot.yml
scripts/check-links.sh
.cspell/project-words.txt
```

License: MIT.
