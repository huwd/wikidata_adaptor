# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

WikidataAdaptor is a Ruby gem that wraps the Wikibase REST API. It extends `ApiAdaptor::Base` and uses a modular mixin pattern — each API resource (Items, Labels, Statements, etc.) is a separate module included into `WikidataAdaptor::RestApi`. Corresponding test helper modules in `lib/wikidata_adaptor/test_helpers/` provide WebMock stubs for consumers of the gem.

## Commands

```bash
# Run all checks (specs + rubocop)
bundle exec rake

# Unit tests only (integration tests excluded by default)
bundle exec rspec

# Single test file
bundle exec rspec spec/wikidata_adaptor/rest_api/items_spec.rb

# Single test by line
bundle exec rspec spec/wikidata_adaptor/rest_api/items_spec.rb:42

# Coverage report in coverage/index.html; CI=1 applies the CI gates
CI=1 bundle exec rspec

# Mutation testing: code changed on this branch, as CI runs it; or everything
bundle exec mutant run --since origin/main
bundle exec mutant run

# Check Gemfile.lock for gems with known advisories
bundle exec bundle-audit check --update

# Lint; .rubocop_todo.yml lists files with existing offences, to shrink
# rather than grow
bundle exec rubocop

# Integration tests (requires running Wikibase instance)
./script/integration-up      # start Docker Compose stack
./script/integration-test    # run integration specs
./script/integration-down    # tear down
```

## Architecture

- **`lib/wikidata_adaptor/rest_api.rb`** — Main client class, inherits `ApiAdaptor::Base`, includes all resource modules
- **`lib/wikidata_adaptor/rest_api/`** — One module per API resource (items, labels, descriptions, aliases, statements, sitelinks, properties, search_item, search_property, property_data_types, open_api_document)
- **`lib/wikidata_adaptor/test_helpers/`** — Mirrors `rest_api/` structure, providing `stub_*` methods for WebMock-based testing
- **`spec/wikidata_adaptor/rest_api/`** — Unit tests using WebMock stubs
- **`spec/integration/`** — Integration tests against a real Wikibase instance via Docker Compose

## Testing Conventions

- Unit tests use `include WikidataAdaptor::TestHelpers::RestApi` for stubbing
- Integration tests use `include WikidataAdaptor::Integration::Helpers` and are tagged `:integration`
- Integration tests use `before(:context)` with instance variables (not `let`) to seed data once per group
- Integration tests are excluded by default; enabled with `INTEGRATION=1`
- CI fails below 99% line coverage overall or 95% in any file, or below 100% branch coverage. Every `if`, `case` and ternary in `lib` needs a spec for each outcome

## Mutation testing

CI fails a pull request with any surviving mutation in the code it
changes. Kill a survivor with a spec, or rewrite code whose mutation
makes no difference. mutant runs only the specs of the most specific
matching `describe`: specs under `describe "#get_item"` in `Items`'
spec file are the only ones it runs against `Items#get_item`, so they
must cover it fully. Use `# mutant:disable - <reason>` above a method
only for a truly equivalent mutation. The test helpers are not mutated:
they are mostly literal response payloads.

Build every request URL with `api_url("/v1/.../%s", value)`, which
escapes each value as one path segment; never interpolate a caller's
value into a path.

## Property-based tests

```bash
bundle exec rspec spec/properties                                           # Fixed seed, as CI runs them
RANTLY_COUNT=1000 PROPERTY_SEED=$RANDOM bundle exec rspec spec/properties   # More, new cases
```

`spec/properties` generates inputs with Rantly for request URL
building: IDs in path segments, search parameters and the statement
property filter. Each example seeds Ruby's random number generator from
`PROPERTY_SEED` and its own description, so a failure is repeatable:
rerun with the seed it prints. Give any bug a property finds its own
example-based regression spec as well.

## Code quality reports

```bash
gem install debride -v 1.15.2   # Once; it runs outside the bundle
bundle exec rake quality         # RubyCritic smells and score, then debride
```

RubyCritic writes an HTML report to `tmp/rubycritic`. The advisory
`quality` CI job compares a pull request's score with the base branch
and lists debride's findings in the job summary; it never blocks a
merge. Add public API that only the gem's users call to
`.debride-allowlist`, and delete anything else debride finds.

## Environment Variables

- `WIKIBASE_REST_ENDPOINT` — API base URL (default: `https://www.wikidata.org/w/rest.php/wikibase`)
- `WIKIBASE_BEARER_TOKEN` — Optional OAuth token for write operations
- `INTEGRATION` — Set to `1` to include integration tests

## Git Standards

Never commit to main branch,
Always create a new branch with a sensible descriptive name and expect a Pull Request process.

You'll need to provide a good PR description that sums up any collected change.

## Commit Standards

Follows [GDS Git conventions](https://gds-way.digital.cabinet-office.gov.uk/standards/source-code/working-with-git.html#commits), informed by [chris.beams.io/posts/git-commit](https://chris.beams.io/posts/git-commit), [thoughtbot](https://thoughtbot.com/blog/5-useful-tips-for-a-better-commit-message), [mislav.net](https://mislav.net/2014/02/hidden-documentation/), and [Joel Chippindale's "Telling Stories Through Your Commits"](https://blog.mocoso.co.uk/posts/talks/telling-stories-through-your-commits/).

### Formatting

- **[Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/)** — subject line format: `<type>[optional scope]: <description>`
- **Types**: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`
- **Scope** — optional parenthetical context, e.g. `feat(labels):` or `fix(integration):`
- **Breaking changes** — indicated with `!` before the colon, e.g. `feat!:`, or a `BREAKING CHANGE:` footer
- **Subject line** — max 50 characters, no trailing period, imperative mood ("Add feature" not "Added feature")
- **Body** — separated from subject by a blank line, wrapped at 72 characters
- **Links supplement, not replace** — issue/PR links may go stale, so the message must stand on its own

### Content

- **Answer three questions**: Why is this change necessary? How does it address the issue? What side effects does it have?
- **Explain the "why"** — the code shows _how_; the commit message must capture _why_. Rationale and context are hard to reconstruct later
- **Note alternatives considered** — if you chose approach A over B, say so and why

### Structure

- **Atomic commits** — each commit is a self-contained, logical unit of work; avoid needing "and" in your subject line
- **Tell a story** — commits should be logically ordered so the history reads as a coherent narrative, not a jumbled log
- **Clean up before sharing** — revise commit history on feature branches before opening a PR

## Development Workflow (TDD)

When adding new API endpoints, follow this test-driven approach.
You are expected to pause and commit between each step, once we are ready for PR you may soft reset and re-commit if the audit history does not properly represent the above rules.

A good flow might look like:

1. **Write unit tests (red)** — Add `describe` blocks to the relevant spec file calling `stub_*` and API methods that don't exist yet. Verify `bundle exec rubocop` passes and `bundle exec rspec` fails. Then commit and push.
2. **Add test helpers + implementation (green)** — Add `stub_*` helpers and implement the API methods. Verify `bundle exec rake` passes (rspec + rubocop). Then commit and push.
3. **Add integration tests** — Add tests to `spec/integration/` that exercise the real API. Then commit and push.
4. **Update TODO** — Move endpoints from "Uncovered" to "Covered" in `TODO.md` and update counts. Then commit and push.

## Style

- Double quotes for strings
- Ruby >= 3.3

## Release Process

Merging a version bump to `main` releases it, after every check passes
and a maintainer approves the `release` environment. Nothing is tagged
or published by hand.

### Prerequisites (One-time Setup)

1. **Create the `release` environment** (Settings → Environments), with
   a maintainer as a required reviewer. Optionally limit it to `main`.
2. **Configure RubyGems Trusted Publishing**:
   - Go to [RubyGems.org](https://rubygems.org) → the gem → Trusted publishers
   - Add trusted publisher:
     - Repository: `huwd/wikidata_adaptor`
     - Workflow: `ci.yml`
     - Environment: `release`

### Release Checklist

1. **Open a release pull request** on a branch, changing only:
   - `VERSION` in `lib/wikidata_adaptor/version.rb`
   - `Gemfile.lock`, refreshed with `bundle install` so it records the
     new version of the gem itself
   - `CHANGELOG.md`: a `## [1.0.0] - YYYY-MM-DD` heading below an empty
     `## [Unreleased]`, with the unreleased entries moved under it

   Commit it as `chore: prepare v1.0.0 release`.
2. **Merge it.** CI runs every check on the merged commit on `main`.
3. **Approve the waiting Release job** in the `release` environment.
4. **Verify** the version on [RubyGems](https://rubygems.org/gems/wikidata_adaptor)
   and its [GitHub Release](https://github.com/huwd/wikidata_adaptor/releases).

### Automated Release

The `release-check` and `release` jobs in `.github/workflows/ci.yml` run
`.github/scripts/release.rb` on a push to `main` that changes the
version, once "Required checks" passes:

- Check the changelog has the version's section and that its tag is free
  or already on this commit
- Draft a GitHub Release with the built gem and the changelog notes
- Sign that gem with Sigstore and publish it, with the attestation, to
  RubyGems using Trusted Publishing (OIDC). sigstore-cli is pinned in
  `.github/release/Gemfile.lock`; if signing fails, nothing is pushed
- Publish the GitHub Release, which tags the commit

A merge that does not change the version publishes nothing. Every step
can be rerun after a failure: a rerun pushes the gem attached to the
draft rather than rebuilding it, skips a push RubyGems already has, and
refuses to continue if RubyGems has a different file for the version.
When a rerun cannot succeed, merge a fix: a push to `main` that leaves
the version unchanged resumes its release while the version has a
changelog section but no tag, reusing the draft and tagging the draft's
commit.

### Dry Run (Testing Without Publishing)

Run the [Release dry run](https://github.com/huwd/wikidata_adaptor/actions/workflows/release.yml)
workflow by hand from any branch. It builds, installs and loads the gem
and shows the release notes its version would get. It never publishes.

### Version Numbering

Follow [Semantic Versioning](https://semver.org/):
- **MAJOR** (e.g., `1.0.0` → `2.0.0`): Incompatible API changes
- **MINOR** (e.g., `1.0.0` → `1.1.0`): Backwards-compatible new features
- **PATCH** (e.g., `1.1.0` → `1.1.1`, or `1.0.0` → `1.0.1`): Backwards-compatible bug fixes
- **Pre-release** (e.g., `1.1.0-beta.1`): Alpha, beta, or release candidate
- **Note**: During initial development (`0.y.z`), breaking changes may be introduced in minor versions; treat `0.y.z` as unstable.

### Troubleshooting

**Release check fails on the tag**: `vX.Y.Z` already exists on another commit, so that version is already released. Never move a published tag; release a new version instead.

**CHANGELOG error**: The release check needs a section for the version in CHANGELOG.md, in the format:
```markdown
## [1.0.0] - YYYY-MM-DD
```

**Tests fail**: Fix failing tests before releasing. The release will not proceed if tests fail.

**RuboCop errors**: Fix linting errors before releasing.
