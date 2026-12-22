import { getCollection, type CollectionEntry } from 'astro:content';

export const siteTitle = 'Blogging by Heath™';
export type Post = CollectionEntry<'posts'>;
type Entry = Post | CollectionEntry<'pages' | 'books' | 'notes'>;

export function url(entry: Entry) {
  return entry.collection === 'pages' ? `/${entry.id}/` : `/${entry.collection}/${entry.id}/`;
}

export function byDate(a: Entry, b: Entry) {
  return (
    (b.data.date?.getTime() ?? 0) - (a.data.date?.getTime() ?? 0) ||
    a.data.title.localeCompare(b.data.title, 'en')
  );
}

export function published({ data }: Entry) {
  return import.meta.env.DEV || (!data.draft && (!data.date || data.date.getTime() <= Date.now()));
}

export async function posts() {
  return (await getCollection('posts', published)).sort(byDate);
}

export function termPath(group: string, term: string) {
  return `${group}/${term.toLowerCase().replaceAll("'", '').replaceAll(' ', '-')}`;
}

export function topics(entries: Post[]) {
  return (['tags', 'categories'] as const).map((group) => {
    const terms = new Map<string, { path: string; title: string; posts: Post[] }>();
    for (const post of entries) {
      for (const title of post.data[group]) {
        const path = termPath(group, title);
        const term = terms.get(path) ?? { path, title, posts: [] as Post[] };
        // Hugo merges labels like “software engineering” and “software-engineering”.
        if (title === path.slice(group.length + 1)) term.title = title;
        term.posts.push(post);
        terms.set(path, term);
      }
    }
    return { group, title: group === 'tags' ? 'Tags' : 'Categories', terms: [...terms.values()] };
  });
}
