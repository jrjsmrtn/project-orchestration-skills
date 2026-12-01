# SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com>
# SPDX-License-Identifier: MIT
#
# A front door, not a build system: every recipe runs one command that works without `just`.
#
# Recipes always run. just 1.59.0 has an opt-in `[cache]` attribute that skips a recipe whose inputs
# are unchanged, but it is unstable (`set unstable`), works only on script recipes, and its manual calls
# cached recipes "inherently fragile". A skipped `test` would be a check that did not run, so nothing
# here uses it.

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

# build a slide deck to HTML with the vendored theme (set THROUGHLINE to use another checkout's)
deck file:
    node docs/presentation/build.mjs {{ file }}

# build the whole documentation site into site/_site
site:
    npm ci --ignore-scripts --prefix tests/diagrams
    npm ci --ignore-scripts --prefix site
    node site/build.mjs
