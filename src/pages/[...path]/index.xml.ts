import rss, { type RSSFeedItem } from '@astrojs/rss';
import { getCollection } from 'astro:content';
import type { APIContext } from 'astro';
import { fromMarkdown } from 'mdast-util-from-markdown';
import { toString } from 'mdast-util-to-string';
import { visit } from 'unist-util-visit';
import { byDate, posts, published, siteTitle, topics, url } from '../../lib/blog';

function plainText(markdown: string) {
  const blocks: string[] = [];
  visit(fromMarkdown(markdown), ['heading', 'paragraph'], (node) => {
    blocks.push(toString(node, { includeHtml: false }));
  });
  return blocks.join(' ').replace(/\[\[([^\]]+)\]\]/g, '$1').replace(/\s+/g, ' ').trim();
}

export async function getStaticPaths() {
  const articles = await posts();
  const books = (await getCollection('books', published)).sort(byDate);
  const pages = await getCollection('pages', (page) => published(page) && page.id !== 'llms');
  const all = [...articles, ...books, ...pages].sort(byDate);
  const item = (entry: (typeof all)[number]) => ({
    title: entry.data.title.replace(/\s+/g, ' '),
    link: url(entry),
    pubDate: entry.data.date,
    description: entry.data.description
      ? plainText(entry.data.description)
      : plainText(entry.body ?? '').split(' ').slice(0, 70).join(' '),
  });
  const feed = (path: string | undefined, name: string, items: RSSFeedItem[]) => ({
    params: { path },
    props: { title: name ? `${name} on ${siteTitle}` : siteTitle, items },
  });
  return [
    feed(undefined, '', all.map(item)),
    feed('posts', 'Posts', articles.map(item)),
    feed('books', 'Books', books.map(item)),
    ...topics(articles).flatMap(({ group, title, terms }) => [
      feed(
        group,
        title,
        terms
          .map((term) => ({
            title: term.title,
            link: `/${term.path}/`,
            // Hugo leaves nested terms such as CI/CD undated at the end of the feed.
            pubDate: term.title.includes('/') ? undefined : term.posts[0].data.date,
          }))
          .sort(
            (a, b) =>
              (b.pubDate?.getTime() ?? 0) - (a.pubDate?.getTime() ?? 0) ||
              a.title.localeCompare(b.title, 'en'),
          ),
      ),
      ...terms.map((term) => feed(term.path, term.title, term.posts.map(item))),
    ]),
  ];
}

export function GET({ site, props, params }: APIContext) {
  const { title, items } = props;
  return rss({
    site: new URL(params.path ? `/${params.path}/` : '/', site),
    title,
    description: `Recent content on ${title}`,
    customData: '<language>en-us</language>',
    items,
  });
}
