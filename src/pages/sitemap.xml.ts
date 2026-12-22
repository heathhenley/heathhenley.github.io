import { getCollection } from 'astro:content';
import type { APIContext } from 'astro';
import { posts, published, topics, url } from '../lib/blog';

export async function GET({ site }: APIContext) {
  const articles = await posts();
  const entries = [
    ...articles,
    ...(await getCollection('pages', published)),
    ...(await getCollection('books', published)),
    ...(await getCollection('notes', published)),
  ];
  const lists = [
    '/',
    '/posts/',
    '/notes/',
    '/books/',
    ...topics(articles).flatMap(({ group, terms }) => [
      `/${group}/`,
      ...terms.map((term) => `/${term.path}/`),
    ]),
  ];
  const location = (path: string, date?: Date) =>
    `<url><loc>${new URL(path, site).href.replaceAll('&', '&amp;')}</loc>${date ? `<lastmod>${date.toISOString()}</lastmod>` : ''}</url>`;
  const urls = [
    ...lists.map((path) => location(path)),
    ...entries.map((entry) => location(url(entry), entry.data.lastmod ?? entry.data.date)),
  ];
  return new Response(
    `<?xml version="1.0" encoding="UTF-8"?><urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">${urls.join('\n')}</urlset>`,
    { headers: { 'Content-Type': 'application/xml' } },
  );
}
