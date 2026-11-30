# SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com>
# SPDX-License-Identifier: MIT
#
# A front door, not a build system: every recipe runs one command that works without `just`.

# list the recipes
default:
    @just --list

# run every test suite (needs `just setup` once)
test:
    tests/run.sh

# install the test-only npm dependency (Pele, for the diagram check)
setup:
    npm ci --ignore-scripts --prefix tests/diagrams

# regenerate the script reference from the scripts' header comments
reference:
    tests/gen-script-reference.sh > docs/reference/scripts.md

# build a slide deck to HTML; set THROUGHLINE to a checkout of the theme project
deck file:
    node docs/presentation/build.mjs {{file}}
