# Changelog

User-facing changes are tracked in this file.

The project uses semantic versioning.

## 0.2.2 - 2026-12-29

Published on [crates.io](https://crates.io/crates/envbind/0.2.2).

- Require `serde_json` 1.0.157 or later in the 1.x series. This patch includes
  upstream fixes for [RUSTSEC-2026-0649](https://rustsec.org/advisories/RUSTSEC-2026-0649.html),
  [RUSTSEC-2026-0650](https://rustsec.org/advisories/RUSTSEC-2026-0650.html)
  and [RUSTSEC-2026-0659](https://rustsec.org/advisories/RUSTSEC-2026-0659.html).
  Existing 0.2 applications can keep their field definitions and validators.
- Audit the dependency lockfiles used to build the CI and release tools.

## 0.2.1 - 2026-11-24

Published on [crates.io](https://crates.io/crates/envbind/0.2.1).

- Require `url` 2.5.9 or later in the compatible 2.x line to pick up the fix
  for [RUSTSEC-2026-0592](https://rustsec.org/advisories/RUSTSEC-2026-0592.html).
  Envbind's URL validators inspect the scheme and host and do not compute origins.
- Compile the email validator's fixed expression once and reuse it across bindings.
- Refresh the fuzz lockfile and update the workflow tests to PyYAML 6.0.4.

## 0.2.0 - 2026-11-16

Prepared on 2026-11-10 and published on 2026-11-16. The immutable release tag
and packaged changelog retain the preparation date; this record gives the
confirmed publication date.

This release uses a new pre-1.0 minor line because URL validation and
process-variable name handling deliberately reject configurations that could
previously succeed. Existing defaults and floating-point parsing stay
permissive; their stronger validation policies remain opt-in. Rust 1.85 is
still supported. See the [migration guide](docs/migrating-to-0.2.md) and
[release-readiness record](docs/release-readiness.md). Version 0.2.0 is
published; these changes are not present in the older 0.1.0 package.

### Changed

Updated cargo-audit to 0.23.0 in both workflows and crates-io-auth-action to
v1.0.6 at its verified commit. Refreshed the fuzz lock to current compatible
dependencies, including ICU 2.4.0. Reviewed all open Dependabot proposals and
documented the stable/MSRV split for proptest 1.12/1.11 without raising Rust
1.85 support. See the [2026-11-10 dependency review](docs/dependencies.md#review-on-2026-11-10).

Updated yoke-derive to 0.8.4 and synchronized the fuzz lockfile, replacing the
0.8.2 workaround for 0.8.3's Rust 1.85 incompatibility. Removed the obsolete
Dependabot exclusion for 0.8.3. Updated serde_json to 1.0.154 in the fuzz
workspace and the artifact actions to upload v7.0.2 and download v8.0.2 with
verified commit pins. Rust 1.85 remains supported. See the
[dependency review](docs/dependencies.md#review-on-2026-10-25).

Synchronized usage and API documentation, contributor checks, and release
instructions. Documented exact length units, whitespace and optional-error
behavior, current validation counts, and outstanding release controls. Routed
public support through issue forms and corrected links for packaged guides.

Refreshed the fuzzing lockfile to cc 1.5.1, find-msvc-tools 0.1.14, and
smallvec 1.16.2. Rechecked all dependency and tooling versions on 2026-09-26;
documented the remaining MSRV and upstream compatibility constraints.

Updated base64 to 0.23.1 while retaining the existing scalar decoder and Rust
1.85 support. Updated cargo-audit to 0.22.2, checkout to v7.0.1, upload-artifact
to v7.0.1, and crates-io-auth-action to v1.0.5 with verified commit pins.
Stable CI now tests the newest permitted dependency graph, the MSRV job tests
the Rust 1.85-compatible graph, and both graphs receive advisory audits.
Dependabot also covers Python workflow test dependencies. See the
[dependency review](docs/dependencies.md) for the dated version inventories
and current constraints. Fixes
[#13](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/13).

### Added

Configured and verified the crates.io Trusted Publisher for
`OneTesseractInMultiverse/envbind-rs`, workflow `publish.yml`, environment
`crates-io`. Recorded the registry scope and rechecked the existing GitHub
approval/ref protections without requesting a publishing token or uploading
a package. Fixes
[#14](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/14).

Enabled repository dependency alerts and automatic security-update pull
requests. Added daily and manual audit-only checks of both fresh root
resolutions and the committed fuzz lock, with read-only permissions, bounded
execution, retained reports, and a documented maintainer response policy.
CI and release audits now reject all warnings as well as vulnerabilities.
Fixes [#22](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/22).

Included README and guide Rust snippets directly in the standard documentation
test gate. Fixed standalone setup for the README's process-loading example and
marked process-loading snippets as compile-only to avoid ambient configuration.
Documented snippet execution rules and added CI checks for guide registration
and documentation-test coverage across the Rust matrix. Fixes
[#20](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/20).

Added `validators::is_finite()` and `validators::all_finite()` for scalar and
list floating-point settings. They reject NaN and infinities, including parsing
overflow, with safe validation errors. Existing permissive parsing and default
behavior remain unchanged; use `.validate_default()` to cover typed fallbacks.
Added timeout/rate examples, regression tests, and property/fuzz checks. Fixes
[#19](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/19).

Added deterministic property tests and five isolated fuzz targets for parser
safety, defensive limits, optional-error propagation, round trips, and redaction.
Added a reviewed synthetic corpus, bounded CI smoke runs, dependency auditing
for the fuzz workspace, and failure-reproduction guidance. Fixes
[#18](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/18).

Added a documented regression matrix for all ten field types, covering optional
error propagation, validation diagnostics, and settings composition. Added exact
byte and item boundaries, parser callback counters, numeric overflow cases,
list parsing policies, and JSON/base64 edge cases. Fixes
[#17](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/17).

Added subprocess integration coverage for production settings loading,
present/absent/empty and Unicode values, invalid-Unicode adapter failures, and
safe error output. Stable CI now runs on Linux, macOS, and Windows, with an
aggregate `Rust stable` gate preserving the existing required check name and
the Linux Rust 1.85 check. Documented the supported target baseline. Fixes
[#16](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/16).

Configured the `crates-io` environment with required maintainer approval,
selected deployment refs, and no administrator bypass. Protected version tags
against updates and deletion. Added a read-only release preflight, regression
tests, and a token-free approval-gate fixture with a recovery runbook. See
[#14](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/14).

Added `.validate_default()` to every field spec to run typed validators on
fallback values during binding. Existing defaults still skip validation unless
this option is enabled. Fallback failures use the normal validation error and
sensitivity policy. Parsing and size limits remain specific to environment
input; typed defaults are never reparsed. Fixes
[#12](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/12).

### Fixed

Replaced the service example's whole-settings dump with a fixed completion
message and removed derived `Debug` from public settings examples. Documented
that sensitivity controls binding diagnostics rather than returned values or
application logging, with an explicitly redacted credential-settings example.
Parsing and validation behavior are unchanged. Fixes
[#21](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/21).

Reject empty process-environment names and names containing `=` or NUL before
lookup. These now return `EnvironmentError::InvalidName` through the existing
`environment_error` binding code, including defaulted and optional fields.
Callers that relied on malformed names selecting defaults must correct their
field names. Valid missing names, Unicode names, and map/custom adapter
namespaces retain their behavior. Fixes
[#15](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/15).

Bound publication to the full commit SHA and dependency resolution that passed
release validation. Release artifacts now retain the audited lockfile, audit
results, package, and provenance metadata. Publishing verifies their checksums,
uses the recorded Rust toolchain, and compares the rebuilt package before
authentication. Moving a tag between jobs cannot substitute source code.
Fixes [#11](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/11).

Prevented shell injection through release tag inputs. The release workflow
validates tags before checkout, passes inputs as environment data, and checks
fully qualified tag refs and manifest versions before publishing. Release tags
now require the documented `v` prefix; manual runs also accept `refs/tags/v...`.
Fixes [#10](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/10).

Redacted adapter diagnostic messages in `EnvironmentError` debug output,
including nested binding errors, error sources, and errors returned from `main`.
The original message remains available through the public field for structured
handling. Fixes [#8](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/8).

Replaced URL string splitting with the `url` parser. Explicit schemes now obey
the allowlist even when the scheme is optional, and missing hosts, malformed
IPv6, and invalid ports fail validation. Error messages never include URL
credentials. Fixes [#9](https://github.com/OneTesseractInMultiverse/envbind-rs/issues/9).

URL validation now requires a `//` prefix for scheme-less ports, credentials,
and IPv6 authorities, such as `//localhost:8080`. Bare hostnames remain valid
when the scheme is optional. Raw whitespace, control characters, backslashes,
and relative path references are rejected. The original bound string is
preserved; see the [URL validation guide](docs/api-guide.md#url-validation).

## 0.1.1 - Unpublished

Prepared on 2026-05-28 but never published to crates.io. Its metadata correction
is included in 0.2.0.

### Fixed

Corrected the crates.io repository metadata to point at
`OneTesseractInMultiverse/envbind-rs`.

## 0.1.0 - 2026-05-28

### Added

Initial Envbind crate with environment adapters, binding traits, typed field
specs, validation helpers, examples, tests, docs, and release files.

The initial field set includes `StringVar`, `OptionalStringVar`, `BoolVar`,
`IntVar`, `FloatVar`, `ListVar`, `JsonVar`, `EnumVar`,
`B64DecodedStringVar`, and `U16Var`.

The initial behavior includes generic optional binding through
`BindingExt::optional`, Python EnvBind-compatible empty and default handling,
sensitivity-aware validation, enum name aliases, enum value aliases, stable
`BindError` codes, and reusable validators for ranges, lengths, membership,
regex, configurable URLs, email addresses, and composed validation.
