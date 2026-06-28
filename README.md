# Dotfiles

macOS (Apple Silicon) setup: Fish shell, a QEMU/HVF VM launcher (`qvm`), and the
YubiKey-backed SSH auth + Git signing those VMs forward through.

## Install

```fish
git clone git@github.com:vovacha/dotfiles.git ~/src/dotfiles
cd ~/src/dotfiles
brew bundle
fish_add_path /opt/homebrew/bin /opt/homebrew/sbin

ln -sf ~/src/dotfiles/fish/config.fish ~/.config/fish/config.fish
ln -sf ~/src/dotfiles/fish/functions/qvm.fish ~/.config/fish/functions/qvm.fish
ln -sf ~/src/dotfiles/fish/functions/ensure_ssh_agent.fish ~/.config/fish/functions/ensure_ssh_agent.fish

cp ~/src/dotfiles/fish/conf.d/qemu-env.fish.example ~/.config/fish/conf.d/qemu-env.fish
cp ssh/config.example ~/.ssh/config
```

## Guides

- QEMU: [`qemu/README.md`](qemu/README.md)
- YubiKey SSH auth, recovery, signing: [`yubikey.md`](yubikey.md)
