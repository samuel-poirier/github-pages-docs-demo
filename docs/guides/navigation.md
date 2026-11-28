# Navigation

Navigation is data in `docs/.vitepress/config.mts`. There are two lists:

- `themeConfig.nav` is the top bar. Keep it to the main sections.
- `themeConfig.sidebar` is the list on every page. Order in this list is also
  the previous and next links at the bottom of each page.

## Add an entry

For `docs/guides/example.md`, add a sidebar item:

```ts
{ text: "Example", link: "/guides/example" }
```

The link is root-absolute and has no `.md` and no `.html`. Do not prefix
`/github-pages-docs-demo`. VitePress adds `base` when it renders.

Put the item next to the other guide entries if the previous and next links
should follow reading order.

A top-bar item is the same shape inside `themeConfig.nav`. Most new pages
belong in the sidebar only.

## What the build does not check

VitePress fails the build on a broken link. It does not fail the build when
a Markdown file is missing from `nav` or `sidebar`. After editing the config,
run `npm run dev` and click the new item.

The dev URL includes the base path:
`http://127.0.0.1:5173/github-pages-docs-demo/guides/example.html`.
