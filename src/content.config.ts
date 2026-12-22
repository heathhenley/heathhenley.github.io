import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { z } from 'astro/zod';

const page = z.object({
  title: z.string(),
  date: z.coerce.date().optional(),
  lastmod: z.coerce.date().optional(),
  draft: z.boolean().default(false),
  hideDate: z.boolean().default(false),
  description: z.string().optional(),
  metathumbnail: z.string().optional(),
});
const terms = z
  .array(z.string())
  .default([])
  .transform((values) => values.filter(Boolean));

export const collections = {
  pages: defineCollection({ loader: glob({ base: './content', pattern: '*.md' }), schema: page }),
  books: defineCollection({
    loader: glob({ base: './content/books', pattern: '**/*.md' }),
    schema: page,
  }),
  notes: defineCollection({
    loader: glob({ base: './content/notes', pattern: '**/*.md' }),
    schema: page.extend({ tags: terms }),
  }),
  posts: defineCollection({
    loader: glob({ base: './content/posts', pattern: '**/*.md' }),
    schema: page.extend({
      date: z.coerce.date(),
      tags: terms,
      categories: terms,
      keywords: terms,
      bluesky_id: z.string().optional(),
    }),
  }),
};
