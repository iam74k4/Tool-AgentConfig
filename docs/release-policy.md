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

1. On `develop`, set the version and the changelog heading to the release.
2. Open a pull request from `develop` to `main`. `auto-release.yml` shows the tag that the merge creates. It fails when the version is already released, skips a number, or does not match the changelog.
3. Merge it with a merge commit. A squash gives `main` a commit that `develop` does not have, and the next release then conflicts.
4. `auto-release.yml` tags the merge commit and starts the workflows in `RELEASE_WORKFLOWS` on `main`, with the tag as input. Each of them runs `version.sh verify` first, then builds, submits, or publishes the tagged commit.
5. Create the GitHub Release once the version is actually out. The release workflow does this, or `auto-release.yml` when `version.conf` has `GITHUB_RELEASE=yes`.
6. Move the version on `develop` to the next one.

Merging `develop` into `main` can start a review or a public release that cannot be taken back. Only the owner of the repository merges it, or someone the owner asked.

- **Releases built by hand.** Where signing keys stay on the owner's machine, `RELEASE_WORKFLOWS` is empty and the merge only creates the tag. Check out the tag and run `version.sh at-tag` before building.
- **Hotfixes.** A merge into `main` from any other branch creates no tag. Run `scripts/version.sh check`, then `scripts/version.sh tag`. Pushing the tag takes the same path from step 4.
- **Before the first release.** `AUTO_RELEASE=no` in `version.conf` stops the merge from tagging. Remove it in the pull request that prepares the release.
- **After a failure.** Re-run the failed run. The tag is not pushed twice. If the fix changes the code, release the next version.

## CI

- Run checks on pull requests, and by hand when needed. Do not repeat them on the push that a merge makes, unless a deployment waits for that run.
- Start release workflows with `workflow_dispatch` and a `tag` input. A tag pushed with `GITHUB_TOKEN` starts no other workflow.
- Send test builds by hand from the development branch.
- Pin actions to a commit SHA with the version in a comment, and let Dependabot update both.
- Give every workflow `permissions`, every job `timeout-minutes`, and every pull request check a `concurrency` group.

## Protecting releases

1. In **Settings → Rules → Rulesets**, protect `main` and `develop`: require a pull request and the checks, and block deletions and force pushes. Allow only merge commits into `main`.
2. In a tag ruleset, block updates and deletions of `v*` tags with no bypass. Do not restrict their creation, which would stop `auto-release.yml`.
3. In the environment that holds the release secrets, allow only the branches that need them: `main`, and `develop` where it sends test builds. Do not allow tags, because a tag can point at any commit.

## Adding a repository

1. Copy `templates/version.sh` and `templates/version.conf` into `scripts/`, and keep `version.sh` executable. Copy `templates/auto-release.yml` into `.github/workflows/`.
2. Edit `version.conf` only. Its options are listed at the top of `version.sh`.
3. Run `scripts/version.sh files`, then `scripts/version.sh check`.
4. In each workflow named in `RELEASE_WORKFLOWS`, add the `tag` input, check out `${{ inputs.tag }}` with `fetch-depth: 0`, and run `./scripts/version.sh verify "$TAG"` before anything else.

`templates/version.sh` and `templates/auto-release.yml` are the originals. Fix them here, run `scripts/test-version.sh templates/version.sh`, then copy them to the other repositories unchanged.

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
