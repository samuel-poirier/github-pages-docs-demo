import { defineConfig } from "vitepress";

// Project site: https://samuel-poirier.github.io/github-pages-docs-demo/
// VitePress prefixes every root-absolute URL with `base`. Sidebar and nav
// links stay root-absolute (`/getting-started`) and must not repeat `base`.
const base = "/github-pages-docs-demo/";

export default defineConfig({
  title: "GitHub Pages docs demo",
  description: "A static documentation site hosted for free with GitHub Pages.",
  lang: "en-US",
  base,
  // GitHub Pages serves files as they were uploaded. It does not rewrite
  // `/getting-started` to `getting-started.html`, so clean URLs would 404.
  cleanUrls: false,
  // Default, set explicitly: a missing internal link fails `vitepress build`.
  ignoreDeadLinks: false,
  // `head` links are not prefixed with `base` (unlike nav `link`s).
  head: [["link", { rel: "icon", href: `${base}favicon.svg` }]],
  themeConfig: {
    nav: [
      { text: "Getting started", link: "/getting-started" },
      { text: "Guides", link: "/guides/" },
      { text: "FAQ", link: "/reference/faq" },
    ],
    sidebar: [
      {
        text: "Pages",
        items: [
          { text: "Home", link: "/" },
          { text: "Getting started", link: "/getting-started" },
          { text: "Guides", link: "/guides/" },
          { text: "Writing pages", link: "/guides/writing-pages" },
          { text: "Navigation", link: "/guides/navigation" },
          { text: "FAQ", link: "/reference/faq" },
        ],
      },
    ],
    socialLinks: [
      {
        icon: "github",
        link: "https://github.com/samuel-poirier/github-pages-docs-demo",
      },
    ],
    search: {
      provider: "local",
    },
    footer: {
      message: "Static HTML, published with GitHub Actions.",
      copyright: "Copyright (c) 2026 Samuel Poirier",
    },
    outline: {
      level: [2, 3],
    },
  },
});
