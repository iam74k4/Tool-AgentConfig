# Release policy

These rules hold in every repository. `scripts/version.sh` enforces them, and what differs between repositories is only in `scripts/version.conf`.

## Three numbers

| Number | Form | Changes when | Example |
|---|---|---|---|
| Version | `X.Y.Z` | Something is released: submitted for review, published, or deployed to production | `1.4.0` |
| Tag | `v` plus the version | Once per release, on the release branch | `v1.4.0` |
| Build number | Minutes since 1970 | Every build, on its own | `29972755` |

- Test builds (TestFlight, internal testing, staging) change only the build number. The version and the tags stay as they are.
- Tags are annotated, sequential, pushed once, and never moved or reused. After `v1.2.3` comes `v1.2.4`, `v1.3.0`, or `v2.0.0`.
- Choose the step by SemVer: breaking changes are major, compatible capabilities are minor, and fixes or maintenance are patch releases.
- A rejected or broken release gets the next version, not a second tag with the same number.
- Move the version on the development branch to the next one as soon as a release is tagged.

## Order of a release

1. Merge the release into the release branch, which is `main` unless `version.conf` says otherwise.
2. Run `scripts/version.sh check`. It shows what would be tagged and changes nothing.
3. Run `scripts/version.sh tag`.
4. Build, submit, or publish from the tagged commit. Where CI does this, the tag starts it and `version.sh verify` runs first. Where it is done by hand, `version.sh at-tag` checks the commit.
5. Create the GitHub Release once the version is actually out.

A tag can start a review or a public release that cannot be taken back, so only the owner of the repository creates it, or someone the owner asked.

## CI

- Run checks on pull requests, and by hand when needed. Do not repeat them on the push that a merge makes, unless a deployment waits for that run.
- Run releases on version tags only.
- Send test builds by hand from the development branch.

## Protecting tags

A tag can point at any commit, so protect `v*` before a workflow with secrets listens to it:

1. In **Settings → Rules → Rulesets**, block updates and deletions of `v*` tags with no bypass.
2. In a second ruleset, restrict the creation of `v*` tags and let only repository admins bypass it.
3. Then allow the tag pattern `v*` in the environment that holds the release secrets.

## Adding a repository

1. Copy `templates/version.sh` and `templates/version.conf` into `scripts/`, and keep `version.sh` executable.
2. Edit `version.conf` only. Its options are listed at the top of `version.sh`.
3. Run `scripts/version.sh files`, then `scripts/version.sh check`.
4. In a release workflow, check out with `fetch-depth: 0` and run `./scripts/version.sh verify "$GITHUB_REF_NAME"` before anything else.

`templates/version.sh` is the original. Fix it here, run `scripts/test-version.sh templates/version.sh`, then copy it to the other repositories unchanged.

## Historical tags in this repository

The repository contains tags created by an older policy that required a tag for every push. Some of those tags are not reachable from `main`, so they must not be treated as release records:

```text
v0.1.0
v0.1.1
v0.1.2
v0.1.3
v1.0.2
v1.1.0
v1.3.0
```

They remain in place to avoid rewriting public history. Numbering continues from the highest of them, so the next release is `v1.4.0`.
