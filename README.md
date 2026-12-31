# Nix Configuration

Make sure this repo exists at /etc/nixos

## New machine

```bash
/etc/nixos/scripts/install.sh {SystemHostname}
```

It asks for the 1Password service account token once, saves it to `/etc/opnix-token`, stages the eval-time identifiers, then builds. opnix fetches the credentials on first boot.

## Secrets

- Credentials are fetched by opnix at activation. Refresh with `sudo systemctl restart opnix-secrets` (system) or a Home Manager switch (user files).
- Eval-time identifiers (work name, SSIDs, public keys, structural JSON) are written by `scripts/secrets.sh` (alias `nix-secrets`) straight from 1Password into one `identity.json` in the locked input, then it runs `nix flake update secrets`.
- SSH private keys, kube config and the Reaper licence are written by opnix too.
- New credentials are declared in `modules/features/system/opnix [Nn]/opnix.nix`.
