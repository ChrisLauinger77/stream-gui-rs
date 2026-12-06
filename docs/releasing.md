# Maintainer release process

Feature work is reviewed and accepted on a branch before merge. The merged commit is the implementation baseline. Follow [testing policy](testing.md) for focused native acceptance; a metadata-only release preparation does not repeat the complete feature matrix.

The **Release** workflow is dispatched manually on `main` and builds a candidate from GitHub's captured commit. After the builds and artifact verification succeed, the run pauses at the `release` environment. Approving that deployment creates the annotated release tag and publishes the same run's files without rebuilding. No release, tag, package-repository update or publication occurs before approval.

## Prepare the release commit

1. Start from a clean, current `main` containing the accepted feature work. Check the intended version, previous release and merge/PR history. Do not prepare from a dirty tree or unexpected branch.
2. Draft user-facing notes from GitHub's **Generate release notes** for PRs merged since the previous release tag. Replace `docs/release-notes.md` during every release preparation; keep only the latest notes in the working tree, with previous notes available on GitHub Releases. Begin with `# Stream GUI RS X.Y.Z`, explicitly name the previous release (for example, `Changes since Stream GUI RS 1.5.1`), and describe the changes since that release. Review, correct and commit the result; the workflow checks that the heading matches the prepared version and publishes this file with `--notes-file`. GitHub generation is an editorial starting point. There is no configured release-note category file yet; useful editorial sections are Features, Fixes, Platform, Security, Documentation and Dependencies. Do not add labels retroactively to old PRs. A major release may add a short handwritten Highlights section. Keep `CHANGELOG.md` concise instead of duplicating the full notes.
3. Run `npm run release:version -- X.Y.Z`. It synchronizes Cargo, npm, both lockfiles and Tauri version metadata and moves the changelog's Unreleased section into a dated heading. The heading uses the preparation date until publication. Review every changed file and run `node scripts/set-version.mjs --check X.Y.Z` before committing.
4. Keep the preparation commit limited to version fields, corresponding lockfile/version metadata, release notes, changelog, release-facing documentation and required generated release metadata. Do not slip in a runtime feature, unrelated fix, dependency upgrade, native integration or packaging architecture change. If one is necessary, review and validate it as a real code change under [testing policy](testing.md), then prepare a new candidate baseline.
5. Commit and push the preparation to `main`. For metadata-only preparation, reuse the accepted implementation baseline's passing CI; do not dispatch `ci.yml` as part of the release request. Wait for CodeQL on the preparation commit. If preparation includes code, dependency, toolchain or packaging changes, complete the required CI and affected acceptance under [testing policy](testing.md) before building a candidate. Resolve any required check failure.

## Candidate and release gate

6. Dispatch **Release** (`release.yml`) manually on `main` after the applicable checks above pass. This is the workflow to dispatch for a metadata-only release request. Record its first-attempt run ID and captured full SHA. Every platform job verifies that same SHA and frozen dependency lockfiles. A rerun of the preparation or any build job is rejected because it does not create a new candidate identity; use a fresh dispatch if necessary. A run awaiting approval holds the release concurrency group, so reject or cancel it before dispatching a replacement. Candidates are retained for 30 days and excluded from the weekly one-day artifact cleanup. Expired candidates need a rebuild and renewed package checks.
7. Download the three artifact groups and audit the complete set against [the artifact contract](#artifact-contract). Verify each SHA-256 manifest and the Scoop ZIP hash, version and seven-character build identity in package metadata/About, Linux launcher/protocol metadata where applicable, Windows installer/portable identity, macOS minimum version, universal `arm64` and `x86_64` slices, and the macOS complete ad-hoc bundle signature. Check the actual signing/notarization state; never describe unsigned packages as trusted-signed. Preserve a record mapping each audited file to the run and SHA.
8. Perform the small, release-specific [exact-package smoke](testing.md#exact-package-smoke) on Linux, Windows and macOS, including at least one real previous-release profile upgrade. If the preparation was metadata-only and the merged branch already passed focused native feature acceptance, reuse that evidence. Repeat full native acceptance only under the triggers in [testing policy](testing.md#release-preparation). Record any untested format/architecture or accepted limitation explicitly; automated package inspection does not prove native execution.
9. If the source, configuration, dependencies or packaging must change, commit the reviewed fix, rerun required CI, dispatch a **new complete candidate**, and repeat the affected audit and acceptance. Do not combine candidate revisions, replace tested files or retag a different commit.

## Tag, publish and verify

10. After the release gate passes, open the waiting candidate run and choose **Review deployments → Approve** for the `release` environment. Reject the deployment instead if any gate failed. Approval runs as `github-actions[bot]`: it creates an annotated `vMAJOR.MINOR.PATCH` tag on the run's captured commit with the message `Stream GUI RS X.Y.Z`, a blank line and `Candidate-Run: <run-id>`, and pushes only that tag. An existing local or remote tag is accepted only if it is annotated, resolves to that exact source commit and has exactly one matching `Candidate-Run` trailer; conflicting tags fail without replacement. A tag pushed with the workflow token does not start another workflow run.
11. The same run then creates a draft release, uploads the run's verified candidate bytes, downloads and byte-compares them, and publishes. If tagging or publication fails after the tag exists, resolve the cause and re-run the failed jobs of that run; tagging validates and reuses its existing tag, and publication reuses the same artifacts without rebuilding. Do not move tags, silently replace artifacts or publish manually around a failed promotion.
12. Verify the public release tag and latest-release page, all expected assets, downloaded checksums and equality with the approved candidate. Check Scoop, Homebrew and WinGet installation/update after publication. Record package-repository lag separately; the release itself does not depend on immediate package-repository updates.

`PACKAGE_REPOSITORIES_TOKEN`, when configured, permits the workflow to request immediate Scoop and Homebrew repository updates. It must be a fine-grained token limited to `ChrisLauinger77/scoop-bucket` and `ChrisLauinger77/homebrew-cask` with the repository permission required for `repository_dispatch`. Without it, their daily updater jobs are the existing fallback.

`WINGET_TOKEN`, when configured, lets the workflow submit a `ChrisLauinger77.Stream-GUI-RS` manifest pull request to `microsoft/winget-pkgs` for the published `Stream-GUI-RS_X.Y.Z_windows_x86_64-setup.exe`. It must be a classic token with `public_repo` scope for an account that owns a `winget-pkgs` fork. Without it, the job is skipped and the WinGet update is submitted manually.

## Artifact contract

For version `X.Y.Z`, the candidate and published release contain:

- `Stream-GUI-RS_X.Y.Z_windows_x86_64-setup.exe`
- `Stream-GUI-RS_X.Y.Z_windows_x86_64.zip`
- `stream-gui-rs.json`
- `Stream-GUI-RS_X.Y.Z_x86_64.AppImage`
- `Stream-GUI-RS_X.Y.Z_x86_64.AppImage.zsync`
- `Stream-GUI-RS_X.Y.Z_linux_amd64.deb`
- `Stream-GUI-RS_X.Y.Z_linux_x86_64.rpm`
- `Stream-GUI-RS_X.Y.Z_macos_universal.dmg`
- one SHA-256 file for each platform group

The Windows manifest hashes the portable ZIP and carries Scoop `checkver` and `autoupdate` metadata. The macOS job verifies both executable slices with `lipo`, macOS 11.0 minimum, bundle version and identity, then strictly verifies its complete ad-hoc signature before upload. Linux builds in an Ubuntu 22.04 container and verifies package architectures. AppImage repacking removes incompatible copies of Wayland/GLib host libraries, checks bundled ELF files for glibc requirements beyond 2.35, and verifies that directories in the final SquashFS are traversable by unprivileged users. Release packaging requires the public Twitch client ID from `TWITCH_CLIENT_ID_BUILD` and uses no client secret.

AppImage repacking uses the plugin that Tauri CLI 2.13 stages in `tools/` beside the resolved input AppImage. Keep the bundle and its `tools/` directory together. Repacking embeds a GitHub Releases update locator that selects the latest stable release's x86_64 `.zsync` asset. The repacker checks the embedded locator and verifies that the `.zsync` header names and hashes the final AppImage and targets its versioned download URL. The Linux SHA-256 manifest covers both files. See the [AppImage update specification](https://github.com/AppImage/AppImageSpec/blob/master/draft.md#github-releases).

For a downloaded candidate, make the AppImage executable and use `--appimage-updateinformation` to inspect its locator. To smoke-test a live update after publication, run AppImageUpdate on a copy of an older AppImage that carries the locator and verify the updated file against the new release's SHA-256 manifest.

Release and Desktop checks pass `${{ github.sha }}` as `STREAM_GUI_RS_COMMIT` to each build. The build script validates and embeds its first seven hexadecimal characters; branch names and working-tree state do not supply release identity. See [building from source](../README.md#building-from-source) for local/source-archive fallback. Windows packages remain unsigned. macOS packages have an ad-hoc bundle signature but no Developer ID signature or notarization. Checksums establish file integrity, not trusted platform signing.
