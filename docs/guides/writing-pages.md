# Writing pages

A page is a Markdown file under `docs/`. The path becomes the URL.

| File                      | URL under the project base |
| ------------------------- | -------------------------- |
| `docs/getting-started.md` | `/getting-started.html`    |
| `docs/guides/index.md`    | `/guides/index.html`       |
| `docs/reference/faq.md`   | `/reference/faq.html`      |

The project base `/github-pages-docs-demo/` is prefixed in the browser. It is
not part of the file path.

## Add a file

Create `docs/guides/example.md`:

```md
# Example

Short page that links back to the [guides overview](./index.md).
```

Rules the build actually enforces:

- The first heading is the page title. Keep it as a single `#` heading.
- Link to another page with a relative path that ends in `.md`, or with a
  root-absolute path such as `/reference/faq`. Both must point at a real
  page.
- `npm run build` fails when an internal link or an anchor does not exist
  (`ignoreDeadLinks` is `false` in `docs/.vitepress/config.mts`).
- Do not turn on clean URLs. GitHub Pages will not rewrite a path with no
  file extension to the `.html` file.
  VitePress still emits `example.html`, which Pages can serve.

A file that exists but is not in the sidebar still builds. The build does
not warn about that. Add the sidebar entry or the page is easy to miss. That
step is in [Navigation](./navigation.md).

## Check it

```bash
npm run build
```

Then open the new page from [Guides](./index.md) or from the sidebar, after
you add the nav entry.
