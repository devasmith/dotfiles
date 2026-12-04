# Dotfiles
Managed with [chezmoi](https://github.com/twpayne/chezmoi) on Fedora (Sway) and macOS. Secrets come from
Proton Pass via [pass-cli](https://protonpass.github.io/pass-cli/).

## Bootstrap a new machine

### 1. Install chezmoi and clone dotfiles
```bash
sh -c "$(curl -fsLS get.chezmoi.io/lb)" -- init $GITHUB_USERNAME
```
chezmoi and pass-cli are installed to `~/.local/bin`. If it is not on your `PATH` (macOS, until fish is the
login shell):
```bash
export PATH="$HOME/.local/bin:$PATH"
```

### 2. Generate chezmoi config
```bash
mkdir -p ~/.config/chezmoi
chezmoi execute-template < ~/.local/share/chezmoi/.chezmoi.toml.tmpl > ~/.config/chezmoi/chezmoi.toml
```

### 3. Install and log in to Proton Pass
The install script needs `curl` and `jq`. Run it once on a new machine; chezmoi does not run it (on macOS,
Homebrew's pass-cli replaces it later).
```bash
~/.local/share/chezmoi/.install-pass-cli.sh
pass-cli login
```

### 4. Apply dotfiles
```bash
chezmoi diff
chezmoi apply
```

### 5. Commit signing
Commits to this repo are signed with an SSH key. Add the public key to GitHub as a signing key, and to
`~/.config/git/allowed_signers` (kept outside this repo, so nobody can add a key through GitHub):
```bash
git -C ~/.local/share/chezmoi config gpg.format ssh
git -C ~/.local/share/chezmoi config user.signingkey ~/.ssh/<signing key>.pub
git -C ~/.local/share/chezmoi config commit.gpgsign true
printf '%s namespaces="git" %s\n' "$(git -C ~/.local/share/chezmoi config user.email)" \
  "$(cut -d' ' -f1,2 ~/.ssh/<signing key>.pub)" >> ~/.config/git/allowed_signers
```
On macOS the key lives in Secretive; `git-signera` signs through Secretive's agent:
```bash
git -C ~/.local/share/chezmoi config gpg.ssh.program ~/.local/bin/git-signera
```

## Updating
Use `dotfiles-pull` instead of `chezmoi update`: it only fast-forwards to commits signed by a key in
`~/.config/git/allowed_signers`, and lists changes to scripts and chezmoi config before merging.
`dotfiles-pull --check` only fetches and verifies.

## OS-specific files
`home/.chezmoiignore` selects files and scripts per OS.

### Both
- `run_onchange_after_05-fisher.sh.tmpl` installs fisher and syncs fish plugins to
  `~/.config/fish/fish_plugins` with `fisher update`, so plugins removed from the list are uninstalled

### Fedora
- `run_once_00-install-packages.sh.tmpl` installs packages with dnf and Go tools
- the other `run_*` scripts set up sudoers, system settings, keyd and firewalld

### macOS
- `run_onchange_00-darwin-install-packages.sh.tmpl` installs Homebrew if missing and runs `brew bundle` on
  `~/.Brewfile`, then Go tools. It also removes the bootstrap pass-cli in favour of Homebrew's, so update
  it with `brew upgrade`
- `run_onchange_01-darwin-setup-system.sh` makes fish the login shell and enables the application firewall
- `run_onchange_02-darwin-defaults.sh` sets system preferences with `defaults`; log out to apply the keyboard
  settings

## Secrets from Proton Pass
Templates look up files in Proton Pass through a master item, referenced by ID in `home/.chezmoidata.toml`.
The master item maps names to `pass://` URIs; `home/.chezmoitemplates/pass` fetches one by name:
```
{{ template "pass" dict "master" .pass.master "namn" "<name>" }}
```

## SSH keys
Each OS has its own SSH key, stored as an SSH key item in Proton Pass and listed in the master item as
`ssh_key_<os>`. Both machines deploy the key as `~/.ssh/id_ed25519`, so the shared `~/.ssh/config` works
everywhere.

To add a key for a new machine:
```bash
pass-cli item create ssh-key generate --share-id '<share id>' --title "ssh-key-<machine>" --key-type ed25519 --comment "<machine>"
```
Then add it to the master item, and the public key to GitHub and servers.
