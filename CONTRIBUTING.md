# Contributing

## Commit messages

This repo uses [Conventional Commits](https://www.conventionalcommits.org/). Versions and tags are
retired ([argus-config/1504](https://github.com/deanjstone-hl/argus-config/issues/1504)): the `Release`
workflow that read the type is gone ([config/1979](https://github.com/deanjstone-hl/config/issues/1979)),
so the type now only says what a commit does.

Format:

```
type(scope): subject

body (optional)

footer (optional)
```

| Type | Use for | Example |
|---|---|---|
| `fix` | a bug fix | `fix: restore wezterm.lua and correct stale script paths` |
| `feat` | new behaviour | `feat: build Syncthing drift-monitoring poller` |
| `docs`, `chore`, `ci`, `refactor`, `test`, `style` | everything else | `docs: rewrite setup-windows.md for native NSSM-managed Syncthing` |

`scope` is optional and free-form.

Squash-merged PRs should carry a Conventional Commits-style title, since that becomes the commit message on `main`. Past commits predate this convention and are left untouched.
