# git-alias-pack

Git aliases as a plain gitconfig include, plus a small guard script for force pushes.

## quick start

```sh
git clone https://github.com/adim-trusov/git-alias-pack.git ~/.gitconfig.d
```

Then add one line to `~/.gitconfig`:

```ini
[include]
	path = ~/.gitconfig.d/.gitconfig
```

## aliases

| alias | does |
| --- | --- |
| `git st` | short status |
| `git lg` | one-line graph log |
| `git last` | show the last commit |
| `git unstage` | drop a file from the index |
| `git wip` | commit everything with a wip message |
| `git undo` | soft reset one commit back |
| `git amend` | amend without editing the message |
| `git branches` | branches by last commit date |
| `git cleanup` | delete merged local branches |
| `git who` | blame with email hidden |

## guard

`bin/git-guard` refuses force pushes to `main`, `master` and `release` unless you opt in.

| flag | meaning |
| --- | --- |
| `--branch NAME` | branch to check, defaults to the current one |
| `--force` | treat the push as a force push |
| `--list` | print the protected branch list |
| `-h`, `--help` | usage text |

| env var | default | meaning |
| --- | --- | --- |
| `GIT_GUARD_PROTECTED` | `main master release` | space separated branch names |
| `GIT_GUARD_ALLOW_FORCE` | `0` | set to `1` to allow the push |

| exit code | meaning |
| --- | --- |
| `0` | push allowed |
| `1` | push blocked |
| `2` | bad usage |

sample run:

```sh
$ bin/git-guard --branch main --force
git-guard: blocked force push to main
git-guard: set GIT_GUARD_ALLOW_FORCE=1 to override
$ echo $?
1
```

wire it into a pre-push hook when you want it on every push. the hook gets the
remote name and url on stdin, which the guard ignores:

```sh
printf '#!/usr/bin/env bash\nexec ~/.gitconfig.d/bin/git-guard --force\n' > .git/hooks/pre-push
chmod +x .git/hooks/pre-push
```

## tests

```sh
bash tests/test_guard.sh
```

cases cover the protected list, the override switch and the usage errors.

MIT licensed, see LICENSE.
