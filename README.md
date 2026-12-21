# dotfiles

Personal macOS setup, managed with [chezmoi](https://chezmoi.io). Source lives at `~/dev/dotfiles`.

## What's here

| Path | What |
|---|---|
| `dot_zprofile`, `dot_zshrc` | zsh: Homebrew env, PATH, `EDITOR=cot -w`, history, completion |
| `private_dot_config/private_git/` | git identity (GitHub noreply), SSH commit signing via 1Password, global ignore |
| `private_dot_ssh/` | SSH config; keys live in 1Password, only `.pub` files here |
| `dot_claude/`, `dot_codex/` | Claude Code and Codex settings (`create_` = seeded once, then the app owns it) |
| `Brewfile` | every app and CLI tool; installed by `run_onchange_after_20-brew-bundle.sh.tmpl` |
| `run_onchange_after_10-macos-defaults.sh` | Dock, trackpad, typing, Finder, save-dialog preferences, display scaling |

## Fresh Mac

**Before:** sign in to iCloud and the App Store app (the Brewfile installs two App Store apps).

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
brew install chezmoi
chezmoi init --apply --source ~/dev/dotfiles js-reid/dotfiles
```

The last step writes the configs, applies the macOS defaults, then runs `brew bundle` (long). If anything fails, fix it and run `chezmoi apply` again.

**After:**

- [ ] Open 1Password, sign in, then Settings → Developer → **Use the SSH Agent** (SSH and commit signing depend on it)
- [ ] Restore the Codex key: in 1Password, export the "scrambler-codex" private key to `~/.ssh/codex_scrambler_ed25519`, then `chmod 600` it
- [ ] `gh auth login`
- [ ] Sign in to Tailscale (`ssh smoky` / `ssh scrambler` need it)
- [ ] Log out and back in (some macOS defaults apply only then)
- [ ] Grant privacy permissions as apps ask (Screen Recording, Accessibility, etc.)
- [ ] Pin apps to the Dock
- [ ] Restore projects into `~/dev`

## Day to day

```sh
chezmoi edit ~/.zshrc     # edit the source copy
chezmoi diff              # preview
chezmoi apply             # write to $HOME
chezmoi add ~/.config/x   # start tracking a file
chezmoi cd                # jump to ~/dev/dotfiles to commit and push
```

Add an app: put it in `Brewfile`, then `chezmoi apply`.
