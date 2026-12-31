#!/bin/sh
# Rewrites the requirements, inputs and outputs tables of every module,
# composition and blueprint README. Needs terraform-docs 0.20 or Docker.
#
#   scripts/update-docs.sh           update the files
#   scripts/update-docs.sh --check   fail if a file is out of date
set -eu

cd "$(dirname "$0")/.."

if ! command -v terraform-docs >/dev/null; then
  exec docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/library" --entrypoint /bin/sh \
    quay.io/terraform-docs/terraform-docs:0.20.0@sha256:37329e2dc2518e7f719a986a3954b10771c3fe000f50f83fd4d98d489df2eae2 /library/scripts/update-docs.sh "$@"
fi

check=""
[ "${1:-}" = "--check" ] && check="--output-check"

failed=0
for dir in $(find modules compositions blueprints -name versions.tf \
  -not -path '*/tests/*' -not -path '*/.terraform/*' -exec dirname {} \; | sort); do
  # shellcheck disable=SC2086 # empty when not checking
  terraform-docs --config .terraform-docs.yml $check "$dir" || failed=1
done
exit "$failed"
