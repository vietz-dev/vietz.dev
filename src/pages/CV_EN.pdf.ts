import type { APIRoute } from "astro";
import { execFile } from "node:child_process";
import { resolve } from "node:path";
import { promisify } from "node:util";
import { cv } from "../cv/cv";

const run = promisify(execFile);

// Resolved from the working directory, not from this file: in a build this
// module runs from a bundled copy, so paths relative to it would miss src/.
const cvDir = resolve("src/cv");

// The PDF behind the CV page's "Download PDF" link. `astro build` writes it
// to dist/CV_EN.pdf; `astro dev` compiles it on each request.
export const GET: APIRoute = async () => {
  try {
    const { stdout } = await run(
      "typst",
      [
        "compile",
        "--root", cvDir,
        "--font-path", resolve(cvDir, "fonts"),
        // Only the committed fonts, so every machine renders the same PDF.
        "--ignore-system-fonts",
        // PDF/UA-1: tagged for screen readers. PDF/A-2a: archivable, with
        // the text mapped to Unicode so parsers can read every word.
        "--pdf-standard", "a-2a,ua-1",
        "--input", `cv=${JSON.stringify(cv)}`,
        resolve(cvDir, "cv.typ"),
        "-",
      ],
      { encoding: "buffer", maxBuffer: 16 * 1024 * 1024 },
    );
    return new Response(stdout, { headers: { "Content-Type": "application/pdf" } });
  } catch (error) {
    const { code, stderr } = error as { code?: string; stderr?: Uint8Array };
    if (code === "ENOENT") {
      throw new Error("Building /CV_EN.pdf needs the Typst CLI on PATH. Run `mise install` to get the version pinned in mise.toml.");
    }
    throw new Error(`Typst could not compile src/cv/cv.typ:\n${stderr ? new TextDecoder().decode(stderr) : String(error)}`);
  }
};
