# YubiKey SSH auth + Git signing

Authentication and signing keys are resident FIDO2 credentials on the YubiKey.
The host ssh-agent holds them; VMs reach them over agent forwarding, so no
private key ever lands on a VM or in this repo.

```
YubiKey <-> host ssh-agent <-> ssh -A <-> VM
```

`config.fish` runs `ensure_ssh_agent`, pinning `SSH_AUTH_SOCK` to a fixed socket
backed by Homebrew's `ssh-agent` - the stock macOS agent is stale. `brew bundle` installs that OpenSSH; everything below
assumes `which ssh ssh-add ssh-keygen` resolves under `/opt/homebrew/bin`.

## New keys

Two resident keys — one for auth, one for signing:

```fish
set email "your_email@example.com"
ssh-keygen -t ed25519-sk -O resident -O application=ssh:dev-auth \
    -C "$email auth" -f ~/.ssh/id_ed25519_sk_auth
ssh-keygen -t ed25519-sk -O resident -O application=ssh:git-sign \
    -C "$email sign" -f ~/.ssh/id_ed25519_sk_sign
```

Each prompts for the YubiKey PIN and a touch. Both require a touch on every use;
add `-O verify-required` to also require the PIN on every use.

## Recover keys on a new machine

Resident keys are recoverable from the YubiKey, so the new-laptop flow needs no
key backup. This requires an OpenSSH that supports security keys — the Homebrew
build from `brew bundle`, since the stock macOS `ssh-keygen` may lack `-K`. With
the YubiKey plugged in:

```fish
cd ~/.ssh
ssh-keygen -K        # PIN + touch; writes id_ed25519_sk_rk_<app> pairs
mv id_ed25519_sk_rk_dev-auth     id_ed25519_sk_auth
mv id_ed25519_sk_rk_dev-auth.pub id_ed25519_sk_auth.pub
mv id_ed25519_sk_rk_git-sign     id_ed25519_sk_sign
mv id_ed25519_sk_rk_git-sign.pub id_ed25519_sk_sign.pub
```

`ssh-add -K` instead loads the resident keys straight into the agent without
writing files.

## Load and register

```fish
ssh-add ~/.ssh/id_ed25519_sk_auth
ssh-add ~/.ssh/id_ed25519_sk_sign
ssh-add -l            # two ED25519-SK identities
```

Register the public keys with your forge — `id_ed25519_sk_auth.pub` as an
authentication key, `id_ed25519_sk_sign.pub` as a signing key:

```fish
cat ~/.ssh/id_ed25519_sk_auth.pub
cat ~/.ssh/id_ed25519_sk_sign.pub
```

## Forward into a VM

`ssh/config.example` defines the `debian` host with `ForwardAgent yes` and
`IdentityFile id_ed25519_sk_auth`. Copy it and set `User`:

```fish
cp ssh/config.example ~/.ssh/config
```

Keep `ForwardAgent` scoped to trusted hosts — the remote can use the agent for
the life of the session. Seed the auth key on first login, then reconnect:

```fish
ssh-copy-id -p 2222 -i ~/.ssh/id_ed25519_sk_auth.pub <user>@127.0.0.1
ssh debian
```

Inside the VM, confirm forwarding works and reaches GitHub:

```fish
echo "$SSH_AUTH_SOCK"
ssh-add -l
ssh -T git@github.com
```

## Git commit signing

Sign commits with the signing key over the forwarded agent. Needs Git 2.34+. On
the dev VM, copy the public key from the host first:

```fish
scp ~/.ssh/id_ed25519_sk_sign.pub debian:~/.ssh/
```

Then, where you commit (VM):

```bash
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/id_ed25519_sk_sign.pub
git config --global commit.gpgsign true
git config --global tag.gpgSign true
```

Local verification (optional):

```bash
mkdir -p ~/.config/git
echo "$(git config --global user.email) $(cat ~/.ssh/id_ed25519_sk_sign.pub)" \
    > ~/.config/git/allowed_signers
git config --global gpg.ssh.allowedSignersFile ~/.config/git/allowed_signers
```

Test — touch the YubiKey on the host when prompted, even when committing in the VM:

```bash
cd "$(mktemp -d)" && git init
git commit --allow-empty -S -m "signing test"
git log --show-signature -1
```