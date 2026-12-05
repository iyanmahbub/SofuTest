# SofuTest release train

SofuTest by Iyan Mahbub. This change configures automation; it does not publish an IPA or demonstrate a successful Xcode build.

## Operation

Manually run **SofuTest Sequential Release Train** on a branch, with a numeric marketing version and `stable`, `nightly`, `dev`, or `test-only`. There are no push or workflow-run triggers on this train. This implementation push uses both `[skip ci]` and `[skip actions]`; no workflow is dispatched by the agent.

| Channel | Display name | Main bundle ID | URL scheme | Artifact |
| --- | --- | --- | --- | --- |
| Stable | SofuTest | ryuk2.anoxclan.com | sofutest | SofuTest.ipa |
| Nightly | SofuTest Nightly | ryuk2.anoxclan.com.nightly | sofutest-nightly | SofuTest-Nightly.ipa |
| Dev | SofuTest Dev | ryuk2.anoxclan.com.dev | sofutest-dev | SofuTest-Dev.ipa |

Widget IDs are nested under their channel's main ID, for example `ryuk2.anoxclan.com.nightly.FeatherWidgetExtension`. iOS requires the containing-app prefix, so merely adding a suffix after the old extension ID would not be valid. Entitlements and both widget snapshot readers use corresponding channel-specific app groups. Signing profiles must authorize those IDs, groups and capabilities; the configurator cannot provision Apple accounts.

The configurator operates in disposable CI checkouts. It normalizes earlier channel suffixes, sets numeric build/version fields, removes competing legacy scheme registrations in nonstable builds, rewrites native SofuTest callback literals, and adapts the existing self-updater to this repository and the installed channel. The original checked-in native implementation and all its methods remain unchanged. Build-only updater adapters fail on unexpected source drift rather than guessing a patch. Legacy stable `RyukSign.ipa` assets remain eligible as a fallback; OTA packages never become self-update candidates.

`test-only` uses Dev identity and completes compilation, bounded repairs, tests and IPA validation. Its later jobs do not publish, sign, sync branches, or deploy Pages.

## Required setup

- GitHub Actions macOS runner with Xcode and the project's dependencies available. Stage 1 recursively checks out the pinned `Zsign` and `IDeviceKitten` gitlinks and validates local `AltSourceKit` / `NimbleKit` packages. The sandbox's structural audit is not compiler/type-check certification.
- Repository variable `GITHUB_MODELS_MODEL` containing a GitHub Models model identifier available to this repository. The token needs `models: read`. No model is hardcoded and no inference request is made during local verification. Access, endpoint support and free-tier quotas depend on GitHub; no unlimited or zero-cost guarantee is made. Missing model configuration or rejected inference leaves deterministic repair only.
- Repository variable `ZSIGN_COMMIT`, a reviewed 40-character commit of `zhlynn/zsign`. CI fetches exactly that revision, not an unpinned executable.
- Secrets `PUBLIC_CERT_P12_BASE64`, `PUBLIC_CERT_PROV_BASE64` and `PUBLIC_CERT_PASSWORD`. No secrets are read by the AI repair job. Missing material, expired/mismatched provisioning or signing failure stops stage 4 and all downstream metadata/deployment stages.
- Pages enabled for GitHub Actions, the `github-pages` environment permitted, and branch protection rules permitting the requested metadata push. Stable fast-forward to main is non-forced and fails on divergence/protection; it does not bypass branch protections.

## Sequence and locks

1. `preflight-and-channel`: inventory, plist/project validation, local package paths, Apple Swift syntax parse, disposable identity patch.
2. `build-and-self-heal`: real `xcodebuild`; at most three repair/rebuild retries after the initial build. Only a green build plus Python tests and structural IPA validation yields a verified-build artifact. A failed stage opens a diagnostic issue linking the run; private source/logs are not posted to the issue.
3. `publish-release`: creates a versioned Stable release or a prerelease for Dev/Nightly with categorized notes, real byte sizes and SHA-256 hashes.
4. `sign-ota-package`: signs and attaches `SofuTest-Signed.ipa`, regenerates integrity notes and publishes an explicitly unverified certificate report. Signing is not an OCSP verification or confirmation of extension entitlements; OTA remains fail-closed until independent verified evidence is available.
5. `sync-feeds-and-main`: verifies the source branch has not advanced, applies validated repair patches, updates channel feed entries and both JSON snapshots, commits with both skip markers, then attempts a non-forced stable fast-forward. No source repair is pushed if compilation failed. A nonempty `repairs.patch` is attached to the release because its original target SHA alone does not describe AI-repaired build bytes; `source-sha.txt` records the starting source. Channel identity commits stay local to build jobs.
6. `deploy-portal`: stages and deploys the exact metadata commit directly, not by dispatching another locked workflow.

All three requested workflows, weekly maintenance and the legacy release/feed workflows share `sofutest-release-pipeline-${{ github.ref }}` with cancellation disabled. This prevents active overlap **for the same ref**, not across different refs. GitHub concurrency is not a durable FIFO: it permits only one pending run per group and can replace a pending run. Do not submit several releases and assume all are retained or ordered. An external queue would be required for that stronger guarantee. The sequential `needs` chain guarantees job order within an accepted run. The legacy repository updater ignores releases marked as owned by this train.

A release can exist if a later signing stage fails: it accurately contains the unsigned build, not a false OTA success. Repair/sign failures do not silently advance to feed sync or Pages. Do not rerun publish stages for an already existing tag without reviewing the failed run; publishing refuses collisions instead of overwriting a release.

## AI repair boundaries

Only compiler error paths inside the two native source directories are eligible. Known missing standard Apple imports are deterministic. At most three source files and three small exact replacements per file can be proposed. Token/password/private-key-like lines are redacted before inference. Arbitrary returned paths, shell instructions, deletion/renaming of declarations, large rewrites and selected bypass patterns are rejected. Balanced delimiters alone are insufficient: an Apple compiler parser must accept a proposal before it is written. AI edits are not semantic proof; the next full Xcode build and tests remain authoritative. Security-sensitive changes still deserve human review.

## Maintenance and feed layout

Weekly maintenance checks that the official OmniSource API returns a nonempty catalog before deleting anything. It retains the newest five published prereleases **per Dev/Nightly channel** and never deletes stable releases, drafts, unrecognized tags or Git tags. The script is dry-run by default; the scheduled workflow explicitly opts into deletion.

`app-repo.json` remains authoritative at the repository root. `update_app_repo.py` also materializes the requested `Docs/website/app-repo.json` snapshot after a real package exists. The portal builder already copies the authoritative root feed to the published root URL. No synthetic version, digest, size or IPA is committed just to populate a placeholder release.

## Local verification

Run `python3 -m unittest discover -s tests -q` in an environment with the existing test dependencies, `python3 scripts/preflight_audit.py`, and `python3 scripts/build_portal.py --output site`. Test fixtures exercise identity switching/idempotency, channel bundle nesting/schemes, checksums, feed preservation, release categorization, repair rejection and retention policies. The source report distinguishes structural checks from actual Xcode compilation. No inference, signing, release, maintenance deletion, branch merge or workflow dispatch is performed by those tests.
