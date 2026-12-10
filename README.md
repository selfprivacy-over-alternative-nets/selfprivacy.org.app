# SelfPrivacy app, over Tor and other networks

[![ahead of upstream](https://img.shields.io/github/commits-difference/selfprivacy-over-alternative-nets/SelfPrivacy-Flutter-Ubuntu-and-Android-App-Over-Alternative-Nets?base=upstream-master&head=main&label=ahead%20of%20upstream)](https://github.com/selfprivacy-over-alternative-nets/SelfPrivacy-Flutter-Ubuntu-and-Android-App-Over-Alternative-Nets/compare/upstream-master...main)
[![behind upstream](https://img.shields.io/github/commits-difference/selfprivacy-over-alternative-nets/SelfPrivacy-Flutter-Ubuntu-and-Android-App-Over-Alternative-Nets?base=main&head=upstream-master&label=behind%20upstream)](https://github.com/selfprivacy-over-alternative-nets/SelfPrivacy-Flutter-Ubuntu-and-Android-App-Over-Alternative-Nets/compare/main...upstream-master)

A fork of [SelfPrivacy's app](https://git.selfprivacy.org/SelfPrivacy/selfprivacy.org.app) (Flutter: Linux desktop and
Android), changed so that it can reach a SelfPrivacy server over Tor (.onion addresses), HTTPS tunnels and other networks.
[Manager-Ubuntu-SelfPrivacy-over-alternative-nets](https://github.com/selfprivacy-over-alternative-nets/Manager-Ubuntu-SelfPrivacy-over-alternative-nets)
builds the server and this app together and includes this repository as a git submodule.

## Compared with upstream

The branch [`upstream-master`](https://github.com/selfprivacy-over-alternative-nets/SelfPrivacy-Flutter-Ubuntu-and-Android-App-Over-Alternative-Nets/tree/upstream-master)
holds SelfPrivacy's `master`. A [daily workflow](.github/workflows/upstream-master.yml) copies it from their GitHub mirror,
[SelfPrivacy/selfprivacy](https://github.com/SelfPrivacy/selfprivacy).

- [Our commits and file changes](https://github.com/selfprivacy-over-alternative-nets/SelfPrivacy-Flutter-Ubuntu-and-Android-App-Over-Alternative-Nets/compare/upstream-master...main):
  everything on `main` since upstream commit `8b0aa795` (0.13.3), where this fork starts.
- [Upstream commits not in this fork yet](https://github.com/selfprivacy-over-alternative-nets/SelfPrivacy-Flutter-Ubuntu-and-Android-App-Over-Alternative-Nets/compare/main...upstream-master).

Most of the changed lines are generated GraphQL code (`lib/logic/api_maps/graphql_maps/schema/*.graphql.dart`) and the
vendored `packages/ionicons`. GitHub folds those large diffs.

The same on your own computer:

```sh
git remote add upstream https://git.selfprivacy.org/SelfPrivacy/selfprivacy.org.app.git   # once
git remote set-url --push upstream no-push                                                 # once: fetch only
git fetch upstream
git rev-list --left-right --count main...upstream/master   # ahead, behind
git log --oneline upstream/master..main                    # our commits
git diff --stat upstream/master...main                     # our file changes
```

If the daily copy fails, the run says why. For example, upstream rewrote its history, or it changed a workflow file, which
the workflow's token may not push. Then update the branch by hand:
`git fetch upstream && git push origin upstream/master:upstream-master`.
