# SelfPrivacy app, over Tor and other networks

[![ahead of upstream](https://img.shields.io/github/commits-difference/selfprivacy-over-alternative-nets/selfprivacy.org.app?base=upstream-master&head=main&label=ahead%20of%20upstream)](https://github.com/selfprivacy-over-alternative-nets/selfprivacy.org.app/compare/upstream-master...main)
[![behind upstream](https://img.shields.io/github/commits-difference/selfprivacy-over-alternative-nets/selfprivacy.org.app?base=main&head=upstream-master&label=behind%20upstream)](https://github.com/selfprivacy-over-alternative-nets/selfprivacy.org.app/compare/main...upstream-master)

A fork of [SelfPrivacy's app](https://git.selfprivacy.org/SelfPrivacy/selfprivacy.org.app) (Flutter: Linux desktop and
Android), changed so that it can reach a SelfPrivacy server over Tor (.onion addresses), HTTPS tunnels and other networks.
[Manager-Ubuntu-SelfPrivacy-over-alternative-nets](https://github.com/selfprivacy-over-alternative-nets/Manager-Ubuntu-SelfPrivacy-over-alternative-nets)
builds the server and this app together and includes this repository as a git submodule.

## Compared with upstream

The branch [`upstream-master`](https://github.com/selfprivacy-over-alternative-nets/selfprivacy.org.app/tree/upstream-master)
holds SelfPrivacy's `master`. A [workflow](.github/workflows/upstream-master.yml) copies it from their GitHub mirror,
[SelfPrivacy/selfprivacy](https://github.com/SelfPrivacy/selfprivacy), on every push to `main`, once a week, and on demand
(Actions → upstream-master → Run workflow).

- [Our commits and file changes](https://github.com/selfprivacy-over-alternative-nets/selfprivacy.org.app/compare/upstream-master...main):
  this fork starts at upstream commit `8b0aa795` (0.13.3); upstream's 0.14.0 (`6bfd3a1c`) was merged in on 2026-12-10.
- [Upstream commits not in this fork yet](https://github.com/selfprivacy-over-alternative-nets/selfprivacy.org.app/compare/main...upstream-master).

Most of the changed lines are two vendored packages: `packages/ionicons` (patched for Dart 3) and `packages/sp_vcr`
(SelfPrivacy's test recorder, copied so that no build or test run fetches from their server; see its `VENDORED.md`).
GitHub folds those large diffs. Our own changes are small and marked `This fork:` in the code; most live in
`lib/logic/api_maps/fork_transport.dart` (Tor and development HTTPS), `lib/config/fork_dev_setup.dart` (a debug build
connects to a test server by itself) and `flake-parts/fork.nix` (Flutter 3.44 and the development shells). The app
builds with Flutter 3.44, upstream with 3.35.

The same on your own computer:

```sh
git remote add upstream https://git.selfprivacy.org/SelfPrivacy/selfprivacy.org.app.git   # once
git remote set-url --push upstream no-push                                                 # once: fetch only
git fetch upstream
git rev-list --left-right --count main...upstream/master   # ahead, behind
git log --oneline upstream/master..main                    # our commits
git diff --stat upstream/master...main                     # our file changes
```

If the copy fails, the run says why. For example, upstream rewrote its history, or it changed a workflow file, which
the workflow's token may not push. Then update the branch by hand:
`git fetch upstream && git push origin upstream/master:upstream-master`.
