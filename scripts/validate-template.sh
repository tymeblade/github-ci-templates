#!/usr/bin/env bash
set -euo pipefail

required_files=(
  .github/copilot-instructions.md
  .github/dependabot.yml
  .github/workflows/ci.yml
  .github/workflows/reusable-ci.yml
  templates/ci.yml
  templates/copilot-instructions.md
  templates/release.yml
)

for file in "${required_files[@]}"; do
  if [[ ! -s "$file" ]]; then
    printf '::error::Required template file is missing or empty: %s\n' "$file"
    exit 1
  fi
done

grep -Fq 'reusable-ci.yml@v1.0.1' templates/ci.yml
grep -Fq 'validation-command: "TODO: configure repository-specific validation"' templates/ci.yml

ruby -e 'require "yaml"; ARGV.each { |file| YAML.parse_file(file) }' \
  .github/dependabot.yml \
  .github/workflows/ci.yml \
  .github/workflows/reusable-ci.yml \
  templates/ci.yml \
  templates/release.yml
