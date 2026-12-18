#!/usr/bin/env nix-shell
#! nix-shell -i bash -p bash actionlint gitMinimal shellcheck yamllint zizmor
# shellcheck shell=bash

set -o errexit -o nounset -o pipefail

# Run from the repository root, locally or in the flake-locked CI shell.
cd "$(git rev-parse --show-toplevel)"
yamllint .

# actionlint 1.7.12 predates these GitHub.com features. Keep the exceptions
# specific to unsupported syntax and runner labels
# zizmor checks the original workflows too
# https://github.com/actions/runner-images#available-images
# https://github.com/rhysd/actionlint/issues/711
# https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax
actionlint \
  --ignore 'label "ubuntu-26\.04(-arm)?" is unknown' \
  --ignore 'unexpected key "queue" for "concurrency" section' \
  --ignore 'specifying action "\$/.+" in invalid format because ref is missing' \
  --ignore 'reusable workflow call "\$/.+" at "uses" is not following the format' \
  --ignore 'unexpected key "cache-mode" for "(workflow|job)" section'
zizmor --strict-collection --pedantic .github/workflows .github/actions
git ls-files -z -- '*.sh' | xargs -0 shellcheck
