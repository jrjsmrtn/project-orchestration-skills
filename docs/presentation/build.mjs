// SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com>
// SPDX-License-Identifier: MIT
// usage: node build.mjs DECK.md              uses the theme vendored in ./theme
//        THROUGHLINE=/path/to/throughline node build.mjs DECK.md      uses that checkout's dist/marp instead
// Renders each ```mermaid block in a Marp deck to inline SVG with Pele, then runs Marp with the
// throughline theme named in the deck's front matter. The diagrams take their colours and fonts from throughline's
// Pele theme of the same name, inlined in the deck. Writes DECK.html beside the source.
// Needs: `npm ci --ignore-scripts --prefix tests/diagrams` (Pele) and `marp` on PATH.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const deck = process.argv[2];
const throughline = process.env.THROUGHLINE;
if (!deck) {
  console.error('usage: [THROUGHLINE=/path/to/throughline] node build.mjs DECK.md');
  process.exit(2);
}
const themeDir = throughline ? join(throughline, 'dist/marp') : join(here, 'theme');
const peleDir = throughline ? join(throughline, 'dist/pele') : join(here, 'theme/pele');
const { render } = await import(join(here, '../../tests/diagrams/node_modules/pele/dist/pele.js'));

const text = readFileSync(deck, 'utf8');
const theme = /^theme:\s*(\S+)/m.exec(text)?.[1];
if (!theme) {
  console.error(`FAIL  no "theme:" in the front matter of ${deck}`);
  process.exit(1);
}
const peleCss = join(peleDir, `${theme}.css`);
if (!existsSync(peleCss)) {
  console.error(`FAIL  no Pele theme ${peleCss} for the deck's theme "${theme}"`);
  process.exit(1);
}
let blocks = 0;
const out = text.replace(/```mermaid\n([\s\S]*?)```/g, (_, body) => {
  blocks++;
  // One line per diagram: a blank line inside inline HTML would end the HTML block in Markdown.
  return `<div class="pele ${theme}">${render(body).svg.replace(/\n\s*/g, ' ')}</div>`;
});
// A <style> outside the front matter applies to every slide; Pele's variables then reach each diagram through its class.
const styled = blocks ? `${out}\n<style>\n${readFileSync(peleCss, 'utf8')}</style>\n` : out;
const tmp = mkdtempSync(join(tmpdir(), 'deck-'));
try {
  const md = join(tmp, 'deck.md');
  writeFileSync(md, styled);
  const html = resolve(deck).replace(/\.md$/, '.html');
  execFileSync('marp', ['--no-stdin', '--theme', join(themeDir, `${theme}.css`), '--html', md, '-o', html], { stdio: 'inherit' });
  console.log(`ok    ${html} (${blocks} diagram(s))`);
} finally {
  rmSync(tmp, { recursive: true, force: true });
}
