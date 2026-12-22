import { defineConfig } from 'astro/config';
import { rehypeHeadingIds, unified } from '@astrojs/markdown-remark';
import remarkMath from 'remark-math';
import rehypeKatex from 'rehype-katex';
import { visit } from 'unist-util-visit';

// Preserve Hugo's video embed and keep links to other posts inside the preview.
function blogMarkdown() {
  return (tree) => {
    visit(tree, 'link', (node) => {
      node.url = node.url
        .replace(/^https:\/\/heathhenley\.dev\/posts\//, '/posts/')
        .replace(/^www\./, 'https://www.');
    });
    visit(tree, 'paragraph', (node) => {
      const [child] = node.children;
      const video = child?.value?.match(/^\{\{< youtube ([\w-]+) >\}\}$/);
      if (video && node.children.length === 1) {
        node.data = {
          hName: 'iframe',
          hProperties: {
            src: `https://www.youtube-nocookie.com/embed/${video[1]}`,
            title: 'YouTube video',
            loading: 'lazy',
            allowFullScreen: true,
          },
        };
        node.children = [];
      }
    });
  };
}

export default defineConfig({
  site: 'https://heathhenley.dev',
  publicDir: './static',
  devToolbar: { enabled: false },
  server: {
    allowedHosts: process.env.PUBLIC_URL ? [new URL(process.env.PUBLIC_URL).hostname] : [],
  },
  markdown: {
    processor: unified({
      remarkPlugins: [blogMarkdown, remarkMath],
      // Generate anchors from the original TeX, before KaTeX adds MathML annotations.
      rehypePlugins: [rehypeHeadingIds, [rehypeKatex, { output: 'mathml' }]],
      smartypants: { dashes: 'oldschool' },
    }),
    syntaxHighlight: { type: 'shiki', excludeLangs: ['math'] },
    shikiConfig: { theme: 'github-dark-default', langAlias: { cmd: 'bat' } },
  },
});
