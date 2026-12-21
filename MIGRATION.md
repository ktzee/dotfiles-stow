# Move the desktop to the new Stow layout

**Do not pull on the desktop yet.** The desktop may have local commits,
staged edits, unstaged edits and new files. Its current checkout also backs
the live symlinks. Keep it in place while you prepare a separate clone.
Only step 6 changes the live links.

Use Bash for these commands (run `bash` first if you use Fish). Run one
block at a time, read the output, and stop on unexpected errors. A
`diff` showing differences returns status 1 by design. Keep this guide
open on GitHub or on the laptop throughout the switch.

## 1. Publish the new layout from the laptop

Skip this step if the migration is already on GitHub's main branch.
On the **laptop**, review what will be published, especially new scripts,
Fish variables, application settings and any credentials. The large set of
old-path deletions is expected. Check that the replacements are present.

```bash
cd ~/.dotfiles
git status -sb
git add -A
git diff --cached --stat
git diff --cached
```

If something private is staged, unstage it with `git restore --staged -- PATH`
and resolve how to keep it local before continuing. On branch `main`, run

```bash
git commit -m "Split dotfiles into common, desktop and laptop Stow packages"
git push origin main
```

If the push is rejected, stop and inspect the remote changes. Never force
push. On the desktop, you can still make the backup in step 2.

## 2. Capture the old desktop before touching its links

From here through step 7, work on the **desktop**. Close editors and apps
that rewrite settings. Keep a terminal open. Check that the current
directory is the old single-package checkout and record its branch.

```bash
cd ~/.dotfiles
pwd
git status -sb --untracked-files=all
git branch -vv
git diff --cached
git diff
git ls-files --others --ignored --exclude-standard
ls -ld ~/.config/hypr ~/.config/fish ~/.scripts
```

If an app replaced a symlink with a regular file outside the repository,
copy that file separately into the backup below. A repository backup
cannot capture independent files in your home directory.

```bash
backup=$(mktemp -d "$HOME/.dotfiles-backup-desktop-XXXXXXXX")
echo "$backup"
cp -a "$HOME/.dotfiles" "$backup/.dotfiles"
diff -qr --no-dereference "$HOME/.dotfiles" "$backup/.dotfiles"
```

**Write down the printed backup path.** The comparison should print
nothing. Investigate any differences before proceeding. This private copy
includes Git history, the index, ignored and untracked files, and symlinks.
Keep it even if you also push a safety branch. If you reopen Bash, set
`backup` to that exact directory again.

### Optional second copy on GitHub

The filesystem backup is sufficient for the rest of this guide. For an
additional Git checkpoint, create a fresh branch on the old checkout.
Switching to a new branch at the same commit keeps the working files.
Skip this if you want to preserve the original staging state in place.

```bash
git switch -c desktop-pre-migration
git add -u
git status --short
git diff --cached
```

Add individual new files you want to keep with `git add -- PATH`.
Review the staged diff again. Skip the commit if nothing is staged.

```bash
git commit -m "Save desktop edits before Stow migration"
```

Only push if the files and **all unpushed commits** are safe to publish.
Ignored files and anything left unstaged are still in your local backup.

```bash
git log --oneline origin/main..HEAD
git push -u origin desktop-pre-migration
```

Leave this checkout on its current branch. Do not merge the safety branch
wholesale into the restructured tree.

## 3. Find every desktop change and clone the new main separately

```bash
cd ~/.dotfiles
git fetch origin
git show origin/main:MIGRATION.md | head
git log --oneline origin/main..HEAD
base=$(git merge-base HEAD origin/main)
git show -s --oneline "$base"
```

Confirm the remote has the migration and the base is the last shared
old-layout commit (expected `68f7eb7`). If the history differs, inspect
`git log --graph --oneline --all` and identify the correct old base before
continuing. A comparison directly against the new main would bury your
edits under hundreds of moved files.

```bash
git diff --no-renames --name-status "$base" -- > "$backup/changes.txt"
git ls-files --others --exclude-standard > "$backup/new-files.txt"
git ls-files --others --ignored --exclude-standard > "$backup/ignored.txt"
cat "$backup"/{changes,new-files,ignored}.txt
git diff "$base" -- > "$backup/desktop.patch"
test ! -e "$HOME/.dotfiles-next" &&
    git clone --branch main "$(git remote get-url origin)" "$HOME/.dotfiles-next"
```

The diff includes local commits and the current contents of tracked files.
The two extra lists cover untracked and ignored files. Check the original
staged diff from step 2 as well if a later edit undid part of a staged
change. The patch is for reference only. Its paths belong to the old layout.
If `~/.dotfiles-next` already exists, stop and inspect it before proceeding.

## 4. Port the changes file by file

Use the three lists as a checklist. For each path, compare the old base,
the actual desktop file, and the new destination. For example, to review
a keyboard shortcut, run

```bash
cd ~/.dotfiles
git diff "$base" -- .config/hypr/modules/binds.lua
diff -u ~/.dotfiles-next/common/.config/hypr/modules/binds.lua .config/hypr/modules/binds.lua
```

Edit the file **inside ~/.dotfiles-next**. Editing `~/.config` still
changes the original desktop. Copy only the intended lines into refactored
files. For a whole file that belongs exclusively to the desktop, you can
compare and then copy it if the new version has no other changes to keep.

```bash
cd ~/.dotfiles-next
diff -u desktop/.config/brave-flags.conf ~/.dotfiles/.config/brave-flags.conf
# Only if you want the complete old desktop version
cp -ip ~/.dotfiles/.config/brave-flags.conf desktop/.config/brave-flags.conf
```

| Old desktop change | Destination under ~/.dotfiles-next |
| --- | --- |
| Shared shortcuts or window rules | `common/.config/hypr/modules/binds.lua` or `rules.lua` |
| Output names, resolution, scale, position | `desktop/.config/hypr/modules/monitors.lua` |
| Direct scanout, cycle layout, monocle scratchpad | `desktop/.config/hypr/modules/machine.lua` |
| Workspace placement formerly in rules.lua | Review `common/.config/hypr/modules/workspaces.lua` and the output roles returned by desktop monitors.lua |
| Fish config, Bob startup, Brave flags, GTK colors/settings, Neovim lockfile, Shelly settings | Corresponding path under `desktop/` |
| Shared aliases, scripts and other unchanged files | Corresponding path under `common/` |

- Preserve the new Lua module return values and shared entry point.
  For a desktop-only change to shared logic, add a machine setting or
  conditional. A change in `common` reaches the laptop too.
- For a new desktop-only file, recreate its home-relative path under
  `desktop/`. Check both other packages first. If a shared file must
  diverge, preserve its existing laptop version under `laptop/` and move
  the desktop version under `desktop/`. Remove the common copy. Stow
  cannot install two files at the same path.
- Review deletions too. If only the desktop should lose a shared file,
  move it from common to laptop. Keep generated font UUIDs ignored.
- Keep secrets out of Git. Account for needed ignored files and local
  state separately before switching. Never overwrite a conflicting home
  file just to get Stow to run.

## 5. Test without changing the running desktop

```bash
cd ~/.dotfiles-next
git status --short --untracked-files=all
git diff
mkdir -p "$backup"/test-{desktop,laptop}/{.config,.local/share}
for profile in desktop laptop; do
    target="$backup/test-$profile"
    stow -t "$target" common "$profile" || break
    XDG_CONFIG_HOME="$target/.config" Hyprland --verify-config || break
done
```

Look for **config ok** twice and confirm the printed config paths point
inside the test directories. Check the desktop outputs match your hardware.
This tests parsing, not physical monitor behavior. Resolve any conflicts
before continuing. For a fresh test after moving files, use new empty
test directories. The test links point to the clone and will become stale
when you rename it. The backup copy under `$backup/.dotfiles` is independent.

```bash
git add -A
git diff --cached --stat
git diff --cached
git diff --cached --check
```

Check every item from step 3 against the staged changes. If you have edits
to commit, run

```bash
git commit -m "Port local desktop settings to the new Stow layout"
```

## 6. Switch the live desktop

Close apps that might save settings. Check for changes since the backup
and preview unlinking. If any files changed, reconcile them first. If
`~/.dotfiles-old` exists, stop and choose an unused name throughout.

```bash
cd ~/.dotfiles
diff -qr --no-dereference --exclude=.git "$backup/.dotfiles" .
stow -nvD .
ls -ld ~/.dotfiles-old
```

Only the last command should report a missing directory. Expect Stow to
list links from the old checkout. If the preview looks right, run the
following chain. **Stop if any command fails** and use the recovery notes.

```bash
cd ~/.dotfiles &&
test ! -e "$HOME/.dotfiles-old" &&
test ! -L "$HOME/.dotfiles-old" &&
test -f "$HOME/.dotfiles-next/common/.config/hypr/hyprland.lua" &&
stow -D . &&
cd "$HOME" &&
mv -T .dotfiles .dotfiles-old &&
mv -T .dotfiles-next .dotfiles &&
cd .dotfiles &&
stow -nv common desktop &&
stow common desktop
```

Keep the terminal open. A transient missing config warning during the
switch can occur. Verify the installed files before reloading.

```bash
readlink -f ~/.config/hypr/hyprland.lua
readlink -f ~/.config/hypr/modules/monitors.lua
Hyprland --verify-config
```

Expect the entry point under `common`, the monitors under `desktop`, and
`config ok`. In a running Hyprland session, run

```bash
hyprctl reload
hyprctl configerrors
hyprctl monitors
```

Expect no config errors. Check monitor placement, shortcuts, workspaces,
a new shell, and your desktop-specific apps before pushing.

## 7. Publish the reconciled desktop changes

```bash
cd ~/.dotfiles
git status -sb
git fetch origin
git log --oneline HEAD..origin/main
git diff --stat origin/main...HEAD
git diff origin/main...HEAD
```

If the log lists newer remote commits, reconcile those changes and retest
before pushing. Review unexpected working-tree edits separately. When
satisfied, publish the new main branch normally.

```bash
git push origin main
```

Keep the original checkout, backup and any safety branch until both
machines have been tested. On the laptop, review the incoming diff before
pulling. If tracked files moved between packages, unstow the current
packages **before** pulling, then stow `common laptop` again.

## Recovery

If you have not run step 6, the original desktop links are still live.
If you only unstowed the original checkout, run `cd ~/.dotfiles && stow .`.
If the original moved to `~/.dotfiles-old` but the new clone never took
its place, move the original back to `~/.dotfiles` first.

After the new clone has taken the name `~/.dotfiles`, use the commands
below to restore the original checkout. They preserve the new work in a
separate directory. If Stow reports a conflict, stop and inspect the
paths. Avoid `--adopt` and forced overwrites.

```bash
cd ~/.dotfiles &&
test -d "$HOME/.dotfiles-old/.git" &&
test ! -e "$HOME/.dotfiles-failed" &&
test ! -L "$HOME/.dotfiles-failed" &&
stow -D common desktop &&
cd "$HOME" &&
mv -T .dotfiles .dotfiles-failed &&
mv -T .dotfiles-old .dotfiles &&
cd .dotfiles &&
stow .
```

If the original checkout is unavailable, you can recreate it from the
verified backup with `cp -aT "$backup/.dotfiles" "$HOME/.dotfiles-old"`
**only when that destination is absent**, then use the rollback above.
Verify with `Hyprland --verify-config` and reload if valid. This restores
the local machine. It leaves GitHub unchanged.

## Emergency rollback of main to the old desktop layout

Use this section if you want to **abandon the package layout on GitHub**
and return to managing the desktop with `stow .`. If you only need the
desktop working again, stop after [local recovery](#recovery).

**Save this guide outside the checkout first.** The old tree does not
contain it. Keep the GitHub version open at the migration commit, or
copy it to a new file in your home directory. Use Bash. Stop on errors.
Do not pull the package layout into the old desktop checkout.

### A. Choose the most complete old desktop copy

1. **Original desktop still running:** leave its links alone. Make the
   verified backup in step 2 if you haven't already.
2. **Already switched:** use [local recovery](#recovery) above. Prefer
   `~/.dotfiles-old` or the verified desktop backup. Both can contain
   work that was never committed. Compare any later desktop edits in
   `~/.dotfiles-failed` and port the ones you want by hand.
3. **No usable local copy:** follow the fallback below. Check for the
   `desktop-pre-migration` safety branch before using the older commit.

If the migration was **never pushed** and GitHub still has the old layout,
there is no remote migration to undo. Save your desktop changes on its
old-layout main branch and push normally if it is a fast-forward. Check
the remote tree with `git fetch origin && git ls-tree --name-only origin/main`.

#### Fallback only when the original and backup are unavailable

First preserve the failed checkout. If it is the active package layout,
preview `stow -nvD common desktop` from it. Then run the following only
if the preview is correct and the destination is unused. Skip this block
if there is no checkout at `~/.dotfiles`.

```bash
cd ~/.dotfiles &&
test ! -e "$HOME/.dotfiles-failed" &&
test ! -L "$HOME/.dotfiles-failed" &&
stow -D common desktop &&
cd "$HOME" &&
mv -T .dotfiles .dotfiles-failed
```

With `~/.dotfiles` now absent, fetch the history without installing any
files. Check the branch list and inspect the old commit.

```bash
git clone --no-checkout git@github.com:ktzee/dotfiles-stow.git ~/.dotfiles
cd ~/.dotfiles
git branch -r
git show -s --oneline 68f7eb7
```

Choose **one** source. The safety branch includes only what you committed
and pushed there. The last known original shared commit is
`68f7eb7816784ed8f4b74b5c53eb5c46609b5c5c`. It predates the restructuring
and **cannot restore desktop changes absent from Git**.

```bash
source_ref=origin/desktop-pre-migration
# If no safety branch exists, use this instead
# source_ref=68f7eb7
git ls-tree --name-only "$source_ref"
```

Look for top-level `.config`, `.scripts` and `.profile`, without the three
package directories. Then install that version.

```bash
git switch -c recovered-desktop "$source_ref" &&
stow -nv . &&
stow .
```

### B. Verify and save the working desktop

From the restored checkout, check that real files live in the old paths.
Inspect any home files that Stow reports as conflicts. Back them up before
resolving them. Never use `--adopt` to silence a conflict.

```bash
cd ~/.dotfiles
git status -sb --untracked-files=all
realpath -e ~/.config/hypr/hyprland.lua
Hyprland --verify-config
```

Expect `~/.dotfiles/.config/hypr/hyprland.lua` and `config ok`. In a
running session, run `hyprctl reload`, then `hyprctl configerrors` and
`hyprctl monitors`. Test your shortcuts, display layout and shell before
publishing. If Hyprland will not start, use a text console to restore the
links and verify the config before logging back in.

Create a local checkpoint branch with a fresh name. Review staged and
unstaged changes, including generated settings. Stage only desktop files
you intend to publish with `git add -- PATH`. Review any files already
staged and keep secrets and machine-local state out of the commit.

```bash
git switch -c desktop-rollback-snapshot
git diff
git status --short --untracked-files=all
# Stage the desired paths here, then review
git diff --cached
```

If there are staged changes, run `git commit -m "Save working desktop before rollback"`.
Otherwise skip the commit. Keep the backup for ignored or private files.
Check `git status --short` before proceeding. Resolve outstanding tracked
changes first. The next step publishes exactly the **committed** tree.

### C. Restore that tree on top of current GitHub main

This creates one new commit whose files match the desktop snapshot.
The migration remains in history, so a normal push works without a
force push. All tracked files added since the snapshot, including the
laptop packages and migration docs, disappear from the tip of main.
Check for unrelated remote changes worth preserving before continuing.

```bash
git fetch origin
git log --oneline desktop-rollback-snapshot..origin/main
git diff --stat origin/main desktop-rollback-snapshot
git ls-tree --name-only desktop-rollback-snapshot
```

Confirm this is the intended old tree. Run the following as **one block**.
It creates a separate branch before moving its base to the remote tip.
The soft reset leaves the index, working files and live links in place.
The snapshot branch still points to the saved desktop commit.

```bash
git diff --quiet &&
git diff --cached --quiet &&
git switch -c restore-desktop-main desktop-rollback-snapshot &&
git reset --soft origin/main &&
git diff --cached --stat
```

If any command fails, stop. Check `git branch --show-current` shows
`restore-desktop-main`. Review `git diff --cached`. If there are no
staged differences, main already has the desired files. Otherwise run

```bash
git commit -m "Restore original desktop dotfiles and single-package Stow layout"
```

The following comparison must produce **no differences**. The push
only runs if the committed trees match and the branch is correct.

```bash
test "$(git branch --show-current)" = restore-desktop-main &&
git diff --exit-code desktop-rollback-snapshot HEAD &&
git push origin HEAD:main
```

If rejected because main advanced, fetch and review the new commits.
Repeat section C using a fresh restore branch name throughout. If main
requires review, push the restore branch and open a PR targeting main.
Do not force push.

### D. Return to normal maintenance

After a successful direct push, confirm the remote matches your snapshot.

```bash
git fetch origin
git diff --exit-code desktop-rollback-snapshot origin/main
git branch -vv
```

If the comparison is clean and a local `main` exists, preserve it with
`git branch -m main main-before-rollback` (choose an unused name). Then
rename the current restore branch and set its upstream.

```bash
git branch -m main &&
git branch --set-upstream-to=origin/main main &&
git status -sb
```

You can now edit the old paths, use `stow .` for new links, and commit
and push normally. Keep the desktop backup and snapshot branch until
you have tested a fresh login.

**On the laptop**, avoid pulling this rollback into a live package
installation. Back up laptop changes, run `stow -D common laptop` from
the package checkout, and move that checkout to an unused backup path.
Clone the restored main into `~/.dotfiles`. Review the desktop monitor
settings before using `stow -nv .` and `stow .` there. The restored
repository has no laptop profile.
