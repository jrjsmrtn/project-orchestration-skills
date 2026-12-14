<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

# Slide theme

`throughline-dark.css` is the Marp theme the decks use. It is a generated file from a separate, unpublished
project, copied here unchanged so the decks build without that project.

- **Licence of the file**: it is derived from the Carbon Design System, Apache-2.0, Copyright IBM Corp. This
  directory is its only copy in this repository, and the repository's MIT licence does not cover it. The header
  inside the file says so.
- **Not an IBM product**, and not endorsed by IBM.
- **Fonts are not bundled.** The file names IBM Plex, which is OFL-1.1. Without it installed, the browser falls
  back to another font.
- **Copied from throughline `v0.1.4`**, SHA-256 `268587767c4ac8e7ab297e3063d93223db14986da3601db28fadcbdf032ce91d`.
  [`tests/theme.test.sh`](../../../tests/theme.test.sh) checks that the file still has that hash and, with
  `THROUGHLINE=/path/to/a/checkout`, that it is that tag's file and that no later tag changed it.
- **Do not edit it here.** Replace the whole file from a throughline tag, then update the tag and the hash above:
  `git -C "$THROUGHLINE" show vX.Y.Z:dist/marp/throughline-dark.css > throughline-dark.css`.
