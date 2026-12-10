# sp_vcr, vendored

SelfPrivacy's `sp_vcr` 0.2.0 (GPL-3.0, see LICENSE and NOTICE), commit `053e3d35b40d0f71c75d372326f05c57307d7eab`, the
revision upstream's `pubspec.lock` pins. Only its `lib/`, `pubspec.yaml` and documents are copied.

Upstream's `pubspec.yaml` takes it as a git dev dependency from git.selfprivacy.org. This fork overrides it with this copy
(`dependency_overrides` in `pubspec.yaml`), so that a build or a test run never fetches from SelfPrivacy's server: dash's L3
runs start every time with an empty pub cache. Only upstream's tests of the cloud providers' APIs use it.

When upstream moves to another `sp_vcr` version, replace this copy with that revision.
