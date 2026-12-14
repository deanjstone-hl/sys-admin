#!/usr/bin/env bats
# What keeps a patched transitive dependency patched (sys-admin#23, GHSA-8r5x-fm3f-whwj:
# JavaScript injection via AST type confusion in handlebars compile, CVE-2026-106446).
#
# handlebars reaches this repository only through semantic-release's
# conventional-changelog-writer, and no CI job runs `pnpm install` on a pull request, so
# nothing else in the suite would notice a vulnerable version coming back: a regenerated
# lockfile, or a pin pnpm silently ignores, passes every other test. The lockfile and the
# settings file are read as text, as in release-workflow.bats, so no YAML parser is needed.

setup() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../../.." && pwd)"
  LOCKFILE="$REPO_ROOT/pnpm-lock.yaml"
  WORKSPACE="$REPO_ROOT/pnpm-workspace.yaml"
  PACKAGE_JSON="$REPO_ROOT/package.json"

  # first_patched: the first release without the advisory. A bump that removes the pin
  # moves this line.
  FIRST_PATCHED="4.7.10"
}

# versions: every handlebars version the lockfile resolves, one per line, deduplicated
# (a package and its snapshot entry appear twice).
versions() {
  grep -oE '^  handlebars@[0-9]+\.[0-9]+\.[0-9]+' "$LOCKFILE" \
    | sed 's/^  handlebars@//' \
    | sort -u
}

@test "handlebars reaches the lockfile at all" {
  # A lock with no handlebars means this file's premise changed; the pin below would then
  # pass vacuously.
  [ "$(versions | wc -l)" -ge 1 ]
}

@test "no handlebars below the first patched version is locked" {
  local version
  for version in $(versions); do
    if [ "$(printf '%s\n%s\n' "$FIRST_PATCHED" "$version" | sort -V | head -1)" != "$FIRST_PATCHED" ]; then
      echo "handlebars@${version} is below ${FIRST_PATCHED} (GHSA-8r5x-fm3f-whwj)"
      return 1
    fi
  done
}

@test "the pin is declared where pnpm 12 reads it, not in package.json" {
  # pnpm 12 ignores package.json's `pnpm` field: an override left there does nothing and
  # prints only a warning the install does not fail on.
  [ "$(grep -c '"pnpm"' "$PACKAGE_JSON")" -eq 0 ]
  grep -qE "^  \"handlebars@<${FIRST_PATCHED}\": \"${FIRST_PATCHED}\"$" "$WORKSPACE"
}

@test "the lockfile records the pin, so a frozen install keeps it" {
  grep -qE "^  handlebars@<${FIRST_PATCHED}: ${FIRST_PATCHED}$" "$LOCKFILE"
}
