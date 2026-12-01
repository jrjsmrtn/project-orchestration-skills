// SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com>
// SPDX-License-Identifier: MIT
// usage: node site/build.mjs [OUTDIR]        run from the repository root; OUTDIR defaults to site/_site
// Renders every Markdown page under docs/ to HTML (Mermaid blocks to inline SVG with Pele), builds each Marp
// deck in docs/presentation/ with docs/presentation/build.mjs, and writes the lot to OUTDIR.
// Needs: `npm ci --ignore-scripts --prefix site` and `npm ci --ignore-scripts --prefix tests/diagrams`.
// Fails, with exit 1, on a relative link or anchor that does not resolve, so a broken page is a failed build.
import { execFileSync } from 'node:child_process';
import { copyFileSync, existsSync, mkdirSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';
import { Marked } from '../site/node_modules/marked/lib/marked.esm.js';
import { render as pele } from '../tests/diagrams/node_modules/pele/dist/pele.js';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const out = resolve(process.argv[2] ?? join(root, 'site/_site'));
const repoBlob = 'https://github.com/jrjsmrtn/project-orchestration-skills/blob/main/';
const docs = join(root, 'docs');
let errors = 0;
const fail = (msg) => {
  console.error(`FAIL  ${msg}`);
  errors++;
};

const walk = (d) =>
  readdirSync(d).flatMap((n) => {
    const p = join(d, n);
    return statSync(p).isDirectory() ? (n === 'theme' ? [] : walk(p)) : [p];
  });
const all = walk(docs).filter((p) => p.endsWith('.md'));
const isDeck = (p) => /^marp:\s*true/m.test(readFileSync(p, 'utf8').split(/\n---\n/)[0] ?? '');
const decks = all.filter(isDeck);
const pages = all.filter((p) => !isDeck(p));

const outPath = (src) => {
  const rel = relative(docs, src);
  if (rel === 'README.md') return 'index.html';
  return rel.replace(/(^|\/)README\.md$/, '$1index.html').replace(/\.md$/, '.html');
};
const slug = (t) =>
  t.toLowerCase().replace(/<[^>]*>/g, '').replace(/&[a-z]+;/g, '').replace(/[^\p{L}\p{N}\s-]/gu, '').trim().replace(/\s/g, '-');

// anchors of every page, to check links against
const anchorsOf = new Map();
for (const p of pages) {
  const s = new Set();
  const seen = new Map();
  let fence = false;
  for (const l of readFileSync(p, 'utf8').split('\n')) {
    if (/^\s*(```|~~~)/.test(l)) fence = !fence;
    const m = !fence && /^#{1,6}\s+(.*?)\s*#*\s*$/.exec(l);
    if (m) {
      const base = slug(m[1].replace(/[`*_]/g, '').replace(/\[([^\]]*)\]\([^)]*\)/g, '$1'));
      const n = seen.get(base) ?? 0;
      seen.set(base, n + 1);
      s.add(n ? `${base}-${n}` : base);
    }
  }
  anchorsOf.set(p, s);
}

const rewrite = (html, src) =>
  html.replace(/href="([^"]*)"/g, (whole, href) => {
    if (/^([a-z][a-z0-9+.-]*:|\/\/)/i.test(href) || href === '') return whole;
    const [path, frag] = href.split('#');
    if (path === '') {
      if (frag && !anchorsOf.get(src)?.has(frag)) fail(`${relative(root, src)}: anchor #${frag} does not exist`);
      return whole;
    }
    const target = resolve(dirname(src), path);
    if (!existsSync(target)) {
      fail(`${relative(root, src)}: link ${href} does not resolve`);
      return whole;
    }
    const f = frag ? `#${frag}` : '';
    if (target.startsWith(docs + sep) && !target.includes(`${sep}theme${sep}`)) {
      if (target.endsWith('.md')) {
        if (frag && anchorsOf.has(target) && !anchorsOf.get(target).has(frag)) fail(`${relative(root, src)}: ${href}: anchor does not exist`);
        const rel = relative(dirname(outPath(src)), outPath(target)) || outPath(target);
        return `href="${rel.startsWith('.') ? rel : rel}${f}"`;
      }
      return whole;
    }
    return `href="${statSync(target).isDirectory() ? repoBlob.replace('/blob/', '/tree/') : repoBlob}${relative(root, target).split(sep).join('/')}${f}"`;
  });

const css = `
:root{--bg:#fff;--fg:#161616;--muted:#525252;--line:#c6c6c6;--surface:#f4f4f4;--accent:#0f62fe}
@media (prefers-color-scheme:dark){:root{--bg:#161616;--fg:#f4f4f4;--muted:#c6c6c6;--line:#525252;--surface:#262626;--accent:#78a9ff}}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--fg);font:16px/1.6 "IBM Plex Sans",system-ui,-apple-system,"Segoe UI",sans-serif}
header,main,footer{max-width:50rem;margin:0 auto;padding:0 1rem}
header{padding-top:1rem;padding-bottom:.75rem;border-bottom:1px solid var(--line)}
header a{margin-right:1rem;font-weight:600}
a{color:var(--accent)}
h1,h2,h3{line-height:1.25}
code,pre{font-family:"IBM Plex Mono",ui-monospace,SFMono-Regular,Menlo,monospace;font-size:.9em}
pre{background:var(--surface);padding:1rem;overflow-x:auto;border-radius:4px}
:not(pre)>code{background:var(--surface);padding:.1em .3em;border-radius:3px}
table{border-collapse:collapse;display:block;overflow-x:auto}
th,td{border:1px solid var(--line);padding:.35rem .6rem;text-align:left}
blockquote{margin-left:0;padding-left:1rem;border-left:4px solid var(--line);color:var(--muted)}
.pele{--pele-bg:var(--bg);--pele-fg:var(--fg);--pele-muted:var(--muted);--pele-line:var(--line);--pele-surface:var(--surface);--pele-surface-alt:var(--surface);--pele-border:var(--line);--pele-accent:var(--accent)}
.pele svg{max-width:100%;height:auto}
footer{padding-top:1rem;padding-bottom:2rem;color:var(--muted);font-size:.85rem;border-top:1px solid var(--line);margin-top:3rem}
`;

const page = (title, body, src) => {
  const here = dirname(outPath(src));
  const up = here === '.' ? '' : here.split('/').map(() => '..').join('/') + '/';
  return `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${title.replace(/</g, '&lt;')} — AI-Assisted Project Orchestration Skills</title>
<style>${css}</style></head><body>
<header><a href="${up}index.html">Documentation</a><a href="${up}presentation/index.html">Slide decks</a><a href="https://github.com/jrjsmrtn/project-orchestration-skills">Source</a></header>
<main>
${body}
</main>
<footer>© 2026 Georges Martin — AI-Assisted Project Orchestration. MIT licence.</footer>
</body></html>
`;
};

rmSync(out, { recursive: true, force: true });
mkdirSync(out, { recursive: true });

for (const src of pages) {
  let text = readFileSync(src, 'utf8').replace(/^---\n[\s\S]*?\n---\n/, '').replace(/<!--[\s\S]*?-->\n?/g, '');
  text = text.replace(/```mermaid\n([\s\S]*?)```/g, (_, body) => `<div class="pele">${pele(body).svg.replace(/\n\s*/g, ' ')}</div>`);
  const seen = new Map();
  const marked = new Marked({
    gfm: true,
    renderer: {
      heading({ tokens, depth }) {
        const inner = this.parser.parseInline(tokens);
        const base = slug(inner.replace(/<[^>]*>/g, ''));
        const n = seen.get(base) ?? 0;
        seen.set(base, n + 1);
        return `<h${depth} id="${n ? `${base}-${n}` : base}">${inner}</h${depth}>\n`;
      },
    },
  });
  const html = rewrite(marked.parse(text), src);
  const title = /<h1[^>]*>(.*?)<\/h1>/.exec(html)?.[1].replace(/<[^>]*>/g, '') ?? relative(docs, src);
  const dest = join(out, outPath(src));
  mkdirSync(dirname(dest), { recursive: true });
  writeFileSync(dest, page(title, html, src));
}

const env = { ...process.env, PATH: `${join(root, 'site/node_modules/.bin')}:${process.env.PATH}` };
for (const deck of decks) {
  execFileSync('node', [join(docs, 'presentation/build.mjs'), deck], { stdio: ['ignore', 'inherit', 'inherit'], env });
  const html = deck.replace(/\.md$/, '.html');
  const dest = join(out, relative(docs, html));
  mkdirSync(dirname(dest), { recursive: true });
  copyFileSync(html, dest);
}
writeFileSync(join(out, '.nojekyll'), '');
console.log(`${errors ? 'FAIL' : 'ok  '}  ${pages.length} pages, ${decks.length} decks, ${errors} error(s) -> ${out}`);
process.exit(errors ? 1 : 0);
