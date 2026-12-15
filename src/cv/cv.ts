import { z } from "astro/zod";
import { parse } from "yaml";
import source from "./cv.yaml?raw";

// YAML reads unquoted years such as `start: 2018` as numbers; both renderers
// print dates as written, so they are normalised to strings here.
const text = z.union([z.string(), z.number()]).transform(String);

const cvSchema = z.strictObject({
  name: z.string(),
  title: z.string(),
  location: z.string(),
  email: z.email(),
  links: z.array(z.strictObject({ label: z.string(), url: z.url() })),
  summary: z.string().optional(),
  experience: z.array(
    z.strictObject({
      role: z.string(),
      company: z.string(),
      start: text,
      end: text,
      highlights: z.array(z.string()),
    }),
  ),
  skills: z.array(
    z.strictObject({
      label: z.string(),
      items: z.array(z.string()),
    }),
  ),
  education: z.array(
    z.strictObject({
      degree: z.string(),
      school: z.string(),
      start: text,
      end: text,
    }),
  ),
});

export type Cv = z.infer<typeof cvSchema>;

const result = cvSchema.safeParse(parse(source));
if (!result.success) {
  throw new Error(`src/cv/cv.yaml does not match the CV schema:\n${z.prettifyError(result.error)}`);
}

export const cv: Cv = result.data;
