# Agent guide: dotfiles

Read this before changing anything. It records how this repo was built, what was
decided and why, and what was deliberately left out. README.md covers usage.

## Ground rules

- **Lean on purpose.** Every file, setting, and package was agreed one at a time.
  Propose additions individually and let the owner decide; never bulk-add.
- **Nothing is applied to this Mac until the planned wipe.** Do NOT run
  `chezmoi apply`, `brew bundle`, or the scripts here on the current machine, and
  don't uninstall anything. The live `$HOME` intentionally differs from the repo.
  Previewing (`chezmoi diff`, `chezmoi status`) is fine.
- Public repo: no secrets, tokens, private keys, or personal email. Public keys,
  hostnames, and the tailnet name are acceptable.
- Ask before committing or pushing.

## Conventions

- chezmoi source is `~/dev/dotfiles` (recorded by `.chezmoi.toml.tmpl` at
  `chezmoi init --source ~/dev/dotfiles`).
- Files apps rewrite themselves use the **`create_`** prefix: seeded on a fresh
  machine, never overwritten afterwards (Claude `settings.json`, Codex
  `config.toml` and `rules/default.rules`).
- Scripts: `run_onchange_after_NN-*`, numbered so macOS defaults (10) run before
  `brew bundle` (20); a brew failure shouldn't block the defaults.
- Repo-only files (README, Brewfile, AGENTS.md, CLAUDE.md) are listed in
  `.chezmoiignore`.

## Decisions (2026-12-20)

**Overall.** Modeled loosely on github.com/polyrhythmatic/dotfiles but leaner:
no zshrc modify wrapper, no custom CLI, no rulesync, no copied macOS-defaults
script. One laptop (plus future replacements). `~/code` moves to `~/dev` at the wipe.

**Shell.** Stock zsh prompt (starship, pure and vcs_info considered and declined).
No plugins, no aliases; add them only when actually missed. bun and Go dropped.
Environment and PATH in `.zprofile`, interactive settings in `.zshrc`.
`EDITOR="cot -w"`: CotEditor is the only GUI editor.

**Git.** XDG `~/.config/git/config`. Name stays lowercase `john reid`; email is the
GitHub noreply address. Commits and tags signed with SSH key `id_ed25519_github`
via 1Password's `op-ssh-sign` (the key is registered on GitHub as a signing key).
`pull.ff = only`, `push.autoSetupRemote`, `fetch.prune`. Optional extras
(histogram diff, zdiff3, allowed-signers, branch sort) declined.

**SSH.** All keys live in 1Password; the repo holds only per-host `.pub` files
(github, smoky = hetzner-claw key, scrambler = jsr key) with `IdentitiesOnly`.
Tailscale hosts resolve by MagicDNS name (no IPs). `ssh scrambler` = user `jsr`
(replaced the old `scrambler-admin`). `scrambler-codex` uses an on-disk key with
`IdentityAgent none` so unattended Codex works while 1Password is locked; that
key is also stored in 1Password for restoring after the wipe. `Host *` must stay
last (SSH takes the first value it finds). Repo remote stays HTTPS.

**App configs.** In: Claude settings seed (model, thinking, effort, update
channel, TUI, dangerous-mode prompt), the `playwright-cli` skill symlink
(brew-provided), Codex `AGENTS.md`, rules, config seed (model, effort, fast tier,
Home Assistant MCP). Out: Orca hooks, status line, and keybinding (Orca dropped);
the browser-tool-router skill and its `agent-chrome` and `~/.playwright` config
(the owner wants the setup turnkey, with no manual token steps); Codex desktop
theme; `gh` config; TigerVNC profile; everything else in `~/.config`.

**macOS defaults.** Carries over the owner's existing customizations, plus smart
quotes and dashes off, no `.DS_Store` on network or USB drives, no
extension-change warning, and expanded save dialogs that save to disk. Built-in
display set to "More Space" (largest Retina mode) via an inline Swift/CoreGraphics
snippet, since scaling isn't a `defaults` key; chosen over adding displayplacer
(2026-12-21). Declined:
faster key repeat, double-space period change, Finder folders-first and current-folder search, Trash
auto-empty, Spaces order. No Dock app pinning (no dockutil). Ghostty and Orca are
intentionally not reinstalled.

**Brewfile.** Final as agreed; don't add or remove without asking. App Store IDs:
uBlock Origin Lite 6745342698, 1Password for Safari 1569813296.

**Bootstrap.** Four commands in the README instead of a bootstrap script.

## Status

- Steps done: chezmoi init, shell, git, SSH/1Password (all hosts and commit
  signing tested via `ssh -F` against the draft config), app configs, macOS
  defaults, Brewfile, README.
- **Pending: tart VM test** of the full bootstrap, on hold until disk space is
  freed (Mac had ~15 GB free; a full test needs ~50-65 GB, or ~30-35 GB if
  Office, Ableton, Steam, and CrossOver are skipped).
- Pre-wipe quirk: this repo has a local `git config user.email` override (noreply)
  because the current `~/.gitconfig` still has the personal email. It disappears
  naturally at the wipe; don't remove it before then.
