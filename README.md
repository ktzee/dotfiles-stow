# Dotfiles

On workstations, GNU Stow links two packages from `~/.dotfiles` into your home directory.
Use `common` plus **exactly one** of `laptop` or `desktop`. Both machines
use the same Git branch, `main`. You choose the profile when installing.
Stow does not detect hardware.

**Already using the original single-package layout?** Read
[MIGRATION.md](MIGRATION.md) **before pulling**. It covers local edits,
unpushed commits, testing and rollback. The instructions below assume
a fresh installation or an existing installation of the new layout.

If the desktop migration fails, see [local recovery](MIGRATION.md#recovery) or
[restore the old layout on GitHub](MIGRATION.md#emergency-rollback-of-main-to-the-old-desktop-layout).

## Set up a server

The standalone `server` package provides Fish, tmux and Neovim. With Fish,
tmux, Neovim 0.13 and GNU Stow available, clone the repository as described below. Skip
the workstation packages. Run these commands from Bash as your regular
user. Creating the directories first keeps Fish universal variables and
new functions out of the checkout even when Fish creates new files.

```bash
cd ~/.dotfiles
mkdir -p ~/.config/fish/functions
stow -nv server
```

If you see conflicts, compare and back up existing files before moving
them aside. Once the preview is clean, run `stow server`, then launch
`fish` in your existing SSH session. Keep your login shell unchanged
until you have tested a second connection. Run `exit` to leave Fish.
Use `stow -D server` to unlink the package.

The prompt shows user, hostname, current directory, Git branch when
available and nonzero exit status. Root uses a red identity and `#`.
Interactive shortcuts include `disks` and `usage PATH`. When the
corresponding tools are installed, use `svc UNIT`, `logs UNIT`, `dps`
and `ports`. Fish inherits the SSH agent socket.

Put host-only aliases and preferences in `~/.config/server-local.fish`
outside the checkout. The interactive shell sources it after the shared
aliases. Keep shared changes in `server/` and use `stow server` after
adding files. Unstow before pulling changes that move or delete files.

### Server Neovim

The single `server/.config/nvim/init.lua` uses built-in features, tested
with Bob's Neovim 0.13. No plugin installation or startup downloads.
Check `nvim --version` on each server. If you already run the server
package, preview with `stow -nv server` and apply with `stow server`.
Review any existing Neovim config before replacing it.

| Keys | Action |
| --- | --- |
| Visual selection, then `Space y` | Copy selection to your local clipboard |
| `Space yy` or `Space yiw` | Copy the current line or word |
| `Space Y` | Copy the whole file |
| `Ctrl+s` | Save in normal or insert mode |
| `Space e` | Browse files |
| `Esc` in normal mode | Clear search highlights |

Normal `y`, `d` and `p` use Neovim's own registers. To paste from
your local clipboard, enter insert mode and use your terminal's paste
shortcut. Clipboard read access is unnecessary.

Over SSH, explicit copies use OSC 52. Inside tmux, Neovim uses the tmux
clipboard provider (use tmux 3.2 or newer). Your local terminal must
allow OSC 52 writes. Test by copying a harmless line with `Space yy`
and pasting into a local editor. Try SSH outside tmux first. If only
tmux fails, check `tmux show-options -s set-clipboard` (expect
`external` or `on`) and `tmux info | grep Ms` for terminal support.
Copies through tmux also land in its paste buffer.

### Server tmux shortcuts

Run `tmux new -As ops` to create or reattach to a session named ops.
The status bar shows the short hostname, session name and time. Sessions
can survive an SSH disconnect while the tmux server stays running.
For an already running server, load the config with
`tmux source-file ~/.tmux.conf`.

Press **Ctrl+a**, release it, then use one of these keys.

| Key | Action |
| --- | --- |
| `c` | New window in the current directory |
| pipe or `-` | Split side by side or top to bottom |
| `h j k l` | Select left, down, up or right |
| `H J K L` | Resize by five cells |
| `[` | Enter vi copy mode with 50,000 lines of scrollback |
| `d` | Detach |
| `r` | Reload the configuration |
| `Ctrl+a` | Send a literal Ctrl+a to the shell |

## Workstation Neovim

Laptop and desktop share `common/.config/nvim/lazy-lock.json`. When moving
from the old profile-specific lockfiles, unstow before pulling and restow
afterward as described below. Run `:Lazy restore` to match the shared revisions.

Use Neovim 0.13 with a C compiler, curl, tar and `tree-sitter-cli` 0.26.1 or
newer. With the CLI on PATH, Neovim installs missing Bash, GDScript, Go, HTML,
Odin and Rust parsers at startup. Reopen the buffer after the first install.
Run `:checkhealth dotfiles` on each workstation to check build tools, parsers,
enabled language servers and formatters. It prints installation hints for Arch
and CachyOS. Install only the tools for languages you use. For project-specific
issues, open the target file and run `:checkhealth vim.lsp` or `:ConformInfo`.

### Completion and shortcut help

In Normal mode, press **Space ?** to open the Telescope shortcut guide.
Choose Autocompletion, Tree-sitter, Search files and text, Language servers,
Diagnostics, Editing, or Windows and buffers. Type to filter the current list.
Press **Enter** to open a section or read help for a shortcut. **Ctrl-O** returns
to the section list. **Space f k** still searches active mappings directly.

Suggestions appear after an 80 ms pause. A completion-capable language server
provides candidates when attached. Otherwise Neovim suggests words from open
buffers. Select a suggestion to see any documentation the server provides.

| Insert-mode keys | Action |
| --- | --- |
| Ctrl-Space | Request suggestions |
| Ctrl-N / Ctrl-P | Select next / previous suggestion |
| Ctrl-Y / Ctrl-E | Accept selected or first suggestion / dismiss menu |
| Tab / Shift-Tab | Move between fields in an active snippet |
| Ctrl-X Ctrl-F | Complete a file path |
| Ctrl-X Ctrl-L | Complete a whole line |
| Ctrl-X Ctrl-O | Request completion from the buffer's omnifunc |

In Normal mode, press **K** for documentation about the symbol under the cursor.

## Set up a new workstation

### 1. Clone and choose a profile

Install Git and GNU Stow with your distribution's package manager.
Use Bash for the commands below (run `bash` first in Fish). Run Stow as
your regular user. It links configuration files only. Install the programs,
fonts, themes and services you use separately.

After the new layout has been pushed to GitHub, clone it using your GitHub
SSH key. If `~/.dotfiles` exists, inspect it first and skip cloning if
it is already the correct checkout.

```bash
git clone --branch main git@github.com:ktzee/dotfiles-stow.git ~/.dotfiles
cd ~/.dotfiles
ls -d common desktop laptop
```

Choose **one** line for this shell. Repeat it in a new terminal before
running commands that use `$profile`.

```bash
profile=laptop
# profile=desktop
```

### 2. Check hardware and existing files

Review `common/.profile`, the shell configuration and Hyprland autostart
before enabling them. Check the [Hyprland settings](#hyprland) against
the machine's display connectors. A second laptop may have different
outputs even though it uses the same profile.

Preview the links. The explicit target is your home directory.

```bash
cd ~/.dotfiles
mkdir -p ~/.config ~/.local/share
stow -nv -t "$HOME" common "${profile:?Choose laptop or desktop first}"
```

If Stow reports a conflict, **stop and compare the files**. Close the app
that owns the settings. Keep a backup of anything you replace. For example,
if the conflict is an existing regular `~/.config/fish/config.fish` file,
compare it and move it aside only after deciding what to keep.

```bash
diff -u ~/.config/fish/config.fish "$profile/.config/fish/config.fish"
# Run the following only for this specific conflict
backup=$(mktemp -d "$HOME/.dotfiles-before-stow-XXXXXXXX")
echo "$backup"
mkdir -p "$backup/.config/fish" && mv -i ~/.config/fish/config.fish "$backup/.config/fish/"
```

A diff showing differences is expected. Record the backup path. For a
symlink, inspect its target with `readlink -f` before moving it. Moving a
link alone does not back up its target. Avoid `--adopt`, which can replace
repository files with the existing home-directory versions. Repeat the
preview until it reports no conflicts.

### 3. Install and verify

```bash
stow -t "$HOME" common "${profile:?Choose laptop or desktop first}"
readlink -f ~/.config/hypr/hyprland.lua
readlink -f ~/.config/hypr/modules/monitors.lua
stow -nv -t "$HOME" common "$profile"
```

The first path should resolve under `common/`, the second under your
selected package. The last preview should have no pending link changes.
Verify Hyprland below before reloading. Open a new shell and test your
apps before discarding any backups.

## Maintain the configuration

Run the following examples from `~/.dotfiles` with `profile` set as above.
Use `readlink -f ~/.config/hypr/modules/monitors.lua` to identify the active
profile if you forget. Avoid `stow .` and `stow *` in this layout.

| Intended scope | Where to edit |
| --- | --- |
| Both machines | `common/`, e.g. `common/.config/hypr/modules/binds.lua` |
| Laptop only | `laptop/`, e.g. `laptop/.config/fish/conf.d/fnm.fish` |
| Desktop only | `desktop/`, e.g. `desktop/.config/fish/conf.d/bob.fish` |
| Different versions on each | Same relative path in both machine packages, e.g. `.config/brave-flags.conf` |

A home-relative file path can belong to common **or** the machine
packages. Stow merges directories, but a machine file cannot override a
common file at the same path.

### Edit or add a file

- **Existing file:** edit its source in the checkout. The live link reflects
  the edit immediately. Reload the affected app if necessary.
- **New file:** create it under the right package, mirroring its home path.
  For example, a shared Fish function belongs in
  `common/.config/fish/functions/`. Preview and install new links with
  `stow -nv common "$profile"` followed by `stow common "$profile"`.
- **Settings saved by apps:** some apps replace symlinks with regular
  files. Check `readlink -f` and `git status --short`. If a file is now
  outside the checkout, compare it and back it up before restoring the link.
- **GTK 4:** keep the directory intact in each profile. The absolute theme
  links require the Catppuccin Macchiato Maroon theme under
  `/usr/share/themes/catppuccin-macchiato-maroon-standard+default/`.

### Move, split or remove files

Unstow while the old paths still exist. Keep a terminal open and close
apps that might regenerate missing files. For example, to give each
machine its own version of a previously shared Fish alias file, first
verify the two destinations are unused.

```bash
file=.config/fish/alias.fish
ls -l "common/$file" "desktop/$file" "laptop/$file"
```

Only the common file should exist. Then run

```bash
stow -D common "${profile:?Choose the active profile}" &&
cp -p "common/$file" "desktop/$file" &&
mv "common/$file" "laptop/$file"
```

Edit the two versions independently. To share them again, compare both,
merge the settings you want into one common copy and remove the two
redundant package copies after saving your work. For a deletion or rename,
use the same unstow-first sequence. Finish with

```bash
stow -nv common "$profile" && stow common "$profile"
```

### Publish and sync changes

On the machine where you edited files, review new files, deletions and
generated settings before committing. Stage only intended paths. For
example, after editing shared keybindings, run

```bash
git status --short --untracked-files=all
git diff
git add -- common/.config/hypr/modules/binds.lua
git diff --cached
git commit -m "Update shared Hyprland keybindings"
git push origin main
```

For moves, stage both old and new paths. Keep secrets out of Git. On
the **other machine**, check for local work and inspect incoming changes.

```bash
cd ~/.dotfiles
git status -sb
git fetch origin
git log --oneline origin/main..HEAD
git diff --name-status HEAD origin/main
```

If you have local edits or unpushed commits, preserve and reconcile them
first. Do not force a pull. With a clean, up-to-date or behind-only main
branch, choose one of these paths.

- **Edits and additions only:** run `git pull --ff-only`, then preview
  and install any new links with `stow -nv common "$profile"` and
  `stow common "$profile"`.
- **Renames, deletions or changes in package ownership:** unlink before
  updating, then install from the new layout.

```bash
stow -D common "${profile:?Choose the active profile}" &&
git pull --ff-only &&
stow -nv common "$profile" &&
stow common "$profile"
```

If the pull fails, inspect `git status`. If the checkout is unchanged,
run `stow common "$profile"` to restore the previous links. After syncing,
verify the links and reload affected apps.

### Switch profiles or uninstall

To switch from laptop to desktop, preview first, then apply. Reverse
the names for the opposite direction. Keep common installed.

```bash
stow -nv -D laptop -S desktop
stow -D laptop -S desktop && profile=desktop
```

To uninstall, run `stow -nvD common "$profile"`, then
`stow -D common "$profile"` **before** moving or deleting the checkout.
Restore any original files from the backup you made during installation.

## Hyprland

Shared startup, keybindings, window rules and workspace logic live in
`common/.config/hypr/`. Each machine supplies two modules under
`<profile>/.config/hypr/modules/`.

| Setting | Laptop | Desktop |
| --- | --- | --- |
| Primary, secondary, tertiary outputs | HDMI-A-1, eDP-1 | DP-1, DP-2, HDMI-A-2 |
| Direct scanout | 0 | 2 |
| Super+T and monocle scratchpad | Enabled | Disabled |

Edit `monitors.lua` for connector names, modes, positions and scale.
Preserve the returned output roles. Workspaces E and R use the tertiary
output when present and the secondary otherwise. Edit `machine.lua` for
direct scanout and the two feature switches. Changes affect every machine
using that profile.

Run `Hyprland --verify-config` and look for `config ok`. In a running
session, use `hyprctl monitors` to check connector names. After a successful
validation, run `hyprctl reload` and then `hyprctl configerrors`. A clean
session reports no errors. A reload can also clear a stale warning after
links were temporarily absent during a package change.
