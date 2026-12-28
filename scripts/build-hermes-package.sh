#!/bin/bash
# Builds hermes/moneycoach, the package that the Hermes Plugin Catalog installs, and validates it with Hermes.
#
#   scripts/build-hermes-package.sh          copy the shared skill, write mcp.json, validate
#   scripts/build-hermes-package.sh --check  change nothing; fail if the package is out of date or invalid
#   scripts/build-hermes-package.sh --entry  also print the catalog entry, pinned to HEAD (must be pushed to main)
#
# Edit by hand: hermes/moneycoach/{plugin.json,README.md,LICENSE,catalog.yaml} and agent-skills/moneycoach-finance.
# Never edit by hand: hermes/moneycoach/{mcp.json,skills}.
set -euo pipefail
cd "$(dirname "$0")/.."

mode="${1:-build}"
case "$mode" in build|--check|--entry) ;; *) echo "usage: $0 [--check|--entry]" >&2; exit 2 ;; esac
command -v hermes >/dev/null || { echo "Hermes Agent is not installed, so the package can't be validated." >&2; exit 1; }

package=hermes/moneycoach
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

untracked="$(git ls-files --others agent-skills/moneycoach-finance)"
[ -z "$untracked" ] || { echo "Untracked files would go into the package: $untracked" >&2; exit 1; }

mkdir -p "$work/skills"
cp -R agent-skills/moneycoach-finance "$work/skills/moneycoach-finance"
python3 -I - "$package" "$work/mcp.json" <<'PY'
import json, re, sys
package, out = sys.argv[1:]
url = json.load(open(".mcp.json"))["mcpServers"]["moneycoach"]["url"]
manifest = json.load(open(f"{package}/plugin.json"))
entry = open(f"{package}/catalog.yaml").read()
version = re.search(r'^version: "(.+)"$', entry, re.M)
if not version or version.group(1) != manifest["version"]:
    sys.exit("plugin.json and catalog.yaml must have the same version")
with open(out, "w") as file:
    json.dump({"$schema": "https://agent-plugins.org/schemas/1.0.0/mcp.schema.json",
               "mcpServers": {"moneycoach": {"type": "streamable-http", "url": url}}}, file, indent=2)
    file.write("\n")
PY

if [ "$mode" = build ]; then
  rm -rf "$package/skills"
  cp -R "$work/skills" "$package/skills"
  cp "$work/mcp.json" "$package/mcp.json"
elif ! { diff -r "$work/skills" "$package/skills" && diff "$work/mcp.json" "$package/mcp.json"; }; then
  echo "The package is out of date. Run scripts/build-hermes-package.sh and commit the result." >&2
  exit 1
fi

# A throwaway profile: the check never reads or changes the user's own Hermes setup.
report="$work/validate.txt"
if ! HERMES_HOME="$work/home" hermes plugins validate "$package" --install-deps >"$report" 2>&1; then
  cat "$report" >&2
  exit 1
fi
cat "$report" >&2
if ! grep -q "security scan — safe" "$report"; then
  echo "The Hermes security scan has findings. Reword the text it names." >&2
  exit 1
fi

if [ "$mode" = --entry ]; then
  [ -z "$(git status --porcelain)" ] || { echo "Commit all changes first." >&2; exit 1; }
  sha="$(git rev-parse HEAD)"
  git fetch -q origin main
  git merge-base --is-ancestor "$sha" origin/main || { echo "$sha is not on origin/main yet." >&2; exit 1; }
  sed "s/@SHA@/$sha/g" "$package/catalog.yaml"
fi
