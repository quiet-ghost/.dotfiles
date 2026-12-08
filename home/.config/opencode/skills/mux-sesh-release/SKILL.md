---
name: mux-sesh-release
description: Release a new mux-sesh version to npm. Use when the user asks to release mux-sesh, run its release script, or publish a patch/minor version.
---

# Releasing mux-sesh

Repo: `~/dev/projects/mux-sesh` (Bun). The release workflow runs on GitHub; nothing publishes from the laptop.

## Before releasing

1. Work must be merged to `master` via PRs, with CI green. Use worktrees under `~/dev/worktrees/projects/mux-sesh/<type>/dev-NNN`.
2. Update `CHANGELOG.md` yourself. The workflow only bumps `package.json` and `bun.lock`; it never edits the changelog. Move `[Unreleased]` notes into a dated `[x.y.z]` section and keep prior versions intact.
3. Ensure the main checkout is clean and `master` matches `origin/master`.

## Release

```sh
cd ~/dev/projects/mux-sesh
bun run release patch     # or minor / major / explicit version
```

The script starts the "Publish to npm" workflow and follows it. On success it pulls the release commit and tag.

## If it reports failure

`tools/release.sh` can 404 right after starting the run, before GitHub registers it, and falsely say the release failed. Do not rerun blindly:

```sh
gh run list --workflow publish.yml
gh run view <run-id>
```

If the run is going or succeeded, let it finish, then fast-forward local `master` and fetch the tag. The workflow refuses a version that is already tagged, so a retry cannot double-publish, but it can run a pointless job.

## After releasing

- Confirm `npm view mux-sesh version`, the GitHub release/tag, and that local `master` has the release commit.
- Comment on fixed GitHub issues and close them only with the user's approval.
