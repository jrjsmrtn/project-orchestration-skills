<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

# Slide theme

`throughline-dark.css` is the Marp theme the decks use, and `pele/throughline-dark.css` the matching theme for the
diagrams in them, which `build.mjs` inlines into each deck. Both are generated files from a separate, unpublished
project, copied here unchanged so the decks build without that project.

- **Licence of the files**: they are derived from the Carbon Design System, Apache-2.0, Copyright IBM Corp. This
  directory holds their only copies in this repository, and the repository's MIT licence does not cover them. The
  header inside each file says so.
- **Not an IBM product**, and not endorsed by IBM.
- **Fonts are not bundled.** The files name IBM Plex, which is OFL-1.1. Without it installed, the browser falls
  back to another font.
- **Copied from throughline `v0.1.5`**:
  - `throughline-dark.css` from `dist/marp/throughline-dark.css`, SHA-256 `268587767c4ac8e7ab297e3063d93223db14986da3601db28fadcbdf032ce91d`
  - `pele/throughline-dark.css` from `dist/pele/throughline-dark.css`, SHA-256 `bc42ce880dd7054ed65e4548b046df0c4570968dc5df3ea13c730b7b6e48cace`

  [`tests/theme.test.sh`](../../../tests/theme.test.sh) checks that each file still has its hash and, with
  `THROUGHLINE=/path/to/a/checkout`, that it is that tag's file and that no later tag changed it.
- **Do not edit them here.** Replace each whole file from one throughline tag, then update the tag and the hashes
  above: `git -C "$THROUGHLINE" show vX.Y.Z:dist/marp/throughline-dark.css > throughline-dark.css`, and the same for
  `dist/pele/throughline-dark.css` into `pele/`.
