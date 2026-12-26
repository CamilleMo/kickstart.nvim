# Bringing changes over from Kickstart

This configuration uses separate modules, so an upstream `init.lua` change may
belong in `lua/custom/` here. Review the patch before importing it.

From the repository root, check `git remote -v`. Keep `origin` pointing at this
repository. **Only if `upstream` is missing**, add it:

```sh
git remote add upstream https://github.com/nvim-lua/kickstart.nvim.git
```

Fetch the upstream default branch without switching away from your own work.
There is no need for a local branch named `upstream`.

```sh
git fetch upstream
git remote set-head upstream --auto
git log --oneline --cherry-pick --right-only HEAD...upstream/HEAD
git show upstream/HEAD
```

Use `git show <commit>` to inspect a specific change. With a clean working tree,
create a topic branch from your current branch (`git switch -c sync-kickstart`).
For a self-contained change, run `git cherry-pick -x <commit>` with the actual
commit ID. For a large rewrite, port only the relevant parts instead.

If a cherry-pick conflicts, resolve the files, stage them and run
`git cherry-pick --continue`, or cancel with `git cherry-pick --abort`.
Before merging, run `stylua --check .`, launch Neovim and exercise the affected
feature. See the [setup guide](../README.md) for dependencies.
