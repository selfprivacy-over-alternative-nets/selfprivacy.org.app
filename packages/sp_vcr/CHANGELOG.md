# Changelog

## 0.2.0 (unreleased)

- [ADDED] Opt-in `ReplayStrategy.sequential` for FIFO replay of each matching request, with an error after exhaustion.
- [ADDED] Shared replay progress across clients and adapters created by one VCR.
- [CHANGED] In sequential `auto`, live responses count as consumed and exhausted matches never trigger a live fallback.
- [FIXED] URL matching with query-order independence now compares the entire URL outside the query, including scheme, host, and port.
- [ADDED] Flake-defined formatting, analysis, and test checks shared by local runs and Forgejo CI, with a pinned Dart SDK and development dependencies.
- [ADDED] A Nix development shell using the same Dart SDK as the checks.
- [CHANGED] Examples now include sequential replay and close their clients.

## 0.1.0

Fork of dartvcr at upstream commit `f76a01a9`. The dartvcr changelog through
version 0.3.0 stays in the git history of this repository.

- [CHANGED] Renamed the package and the library to `sp_vcr`, and `DartVCRClient` to `SpVcrClient`.
- [CHANGED] Renamed the recording marker header to `X-Via-SpVcr-Recording`.
- [CHANGED] Raised the SDK constraint to `>=3.9.0 <4.0.0`.
- [ADDED] Dio adapter with injected delegates, cancellation, and response stream handling.
- [REMOVED] The pub.dev publishing setup. `publish_to` is now `none`.
- [REMOVED] The `http_parser` and `meta` dependencies, which no code imports.
