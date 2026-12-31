# Agent Notes

## Layout: dendritic pattern

`flake.nix` passes `./modules` to `import-tree`, which loads every `.nix` file as a flake-parts module. Nothing is imported by path. Each file declares the modules it provides under `flake.modules.<class>.<name>`, and other modules pick them up by name.

- Files and directories prefixed with `_` are ignored by `import-tree`. Use them for host or user specific files that are imported explicitly (e.g. `modules/hosts/anon/_audio.nix`).
- New files must be `git add`ed before flake evaluation can see them.
- `modules/nix/flake-parts/lib.nix` defines the helpers in `inputs.self.lib`: `mkNixOS`, `mkHomeManager`, `mkFeatures`, `symlinkDir`, `extraPkgs` and `secrets`.
- `modules/nix/flake-parts/hosts.nix` defines the `hosts` option (see below).
- Secrets are split in two. Credentials (tokens, keys, passwords) use [opnix](https://github.com/brizzbuzz/opnix): the `opnix` feature (`modules/features/system/opnix [Nn]`) declares each `op://Vault/Item/field` reference, and files are rendered at activation into `/var/lib/opnix/secrets` (NixOS) or `$HOME` (Home Manager), never the Nix store. Use `config.programs.onepassword-secrets.placeholder.<name>` in `templates` and `secretPaths.<name>` for file paths. New credentials go in that table.
- Identifiers that Nix needs at eval time (work name, SSIDs, public keys, structural `aws`/`databases`/`packages` JSON) come from `modules/nix/_secrets.nix`, a function of the `secrets` flake input (`path:/home/mbwilding/.local/share/nix-secrets`, `flake = false`) that reads `identity.json`. Evaluation is pure. `scripts/secrets.sh` builds `identity.json` straight from 1Password (no `~/.secrets`) and runs `nix flake update secrets`; add new eval-time values to its `fields` or `json_fields`. A stale lock gives a narHash mismatch.
- First run on a machine: `scripts/install.sh <host>` saves the token to `/etc/opnix-token` (or use `sudo opnix token set`); opnix fixes its ownership on first activation. Refresh credentials with `sudo systemctl restart opnix-secrets` (NixOS) or `home-manager switch` (user files).
- The AWS personal keys (`AWS/personal id`, `AWS/personal secret`) and the lazysql password (`Databases/devl password`) are separate 1Password fields so opnix can render them; the script strips them from the JSON it stages.

## Features

A feature is a directory under `modules/features/<category>/` that defines `flake.modules.nixos.<name>`, `flake.modules.homeManager.<name>`, or both, using the same `<name>`.

The bracket suffix on the directory name shows which classes it provides:

- `[N]` NixOS module
- `[n]` Home Manager module
- `[Nn]` both

`mkFeatures` warns at evaluation time when a tag doesn't match the classes defined in the directory (this also covers `modules/nix/tools`), and throws on feature names that don't exist.

Features can depend on others by importing `inputs.self.modules.<class>.<name>` (e.g. `gaming`, `hyprland`, `system-default`).

Users are features too: `modules/users/<user>/user-<user>.nix` provides `user-<user>`. Shared user config belongs in a feature (e.g. `power-platform-toolbox`), not in a cross import between user directories.

## Hosts

Each host sets `hosts.<name>` in `modules/hosts/<host>/<host>.nix`:

```nix
hosts.vm = {
  system = "x86_64-linux"; # default
  features = [ "podman" "user-mbwilding" ];
  nixos = {
    imports = [ ./_hardware-configuration.nix ];
    system.stateVersion = "26.05";
  };
  home.imports = [ ./_extra-home.nix ];
};
```

`hosts.nix` turns each entry into `flake.modules.nixos.<name>`, `flake.nixosConfigurations.<name>` and a standalone `flake.homeConfigurations.<name>`. It resolves `features` with `mkFeatures`, sets `networking.hostName`, and passes the Home Manager feature modules plus `home` to `home-manager.sharedModules` and to the standalone config.

`nixos` and `home` are deferred modules, so they can be functions taking `pkgs`, `lib`, `secrets` and so on. `modules/hosts/wsl/wsl.nix` uses `lib.genAttrs` to define several hosts from one file.

To enable a feature on a host, add its name to `features`. To add a feature, create a tagged directory with a module defining `flake.modules.<class>.<name>`.

## Home Manager

`flake.modules.homeManager.base` (in `modules/nix/tools/home-manager [Nn]`) is applied to every Home Manager config, both NixOS integrated (via `sharedModules`) and standalone (via `mkHomeManagerFor`). It provides the `secrets`, `pkgsMaster` and `pkgsStable` module args. Settings shared by all Home Manager configs go there.

`pkgsMaster` and `pkgsStable` come from `inputs.self.lib.extraPkgs.<system>` so each nixpkgs variant is imported once per system.

### Release check

`base` sets `home.enableNixpkgsReleaseCheck = false`. Added 2026-11-30 because nixpkgs unstable bumped to 27.05 while Home Manager master still reported 26.11. Remove it once Home Manager's `release.json` on master reports 27.05.

## Users

There is a single user, `mbwilding`, covering both personal and work use. Work identity is selected per repository rather than per user:

- git: personal identity by default, work identity via `includeIf hasconfig:remote.*.url` on work remotes (`modules/users/mbwilding/_git.nix`)
- ssh: `<workName>.github.com` / `<workName>.gitlab.com` host aliases use the work key, reached through git `insteadOf` rewrites
- gh: the `gh` feature wraps the binary and sets `GH_TOKEN` from the work account when the `origin` remote contains `workName`, otherwise personal (port of the Windows `gh.ps1`)
- git over HTTPS: `credential.useHttpPath` is on, so the wrapper's `auth git-credential` path picks the account from the request path (works for clones), falling back to `origin`
- `GITHUB_TOKEN` is not exported; anything needing a GitHub token should use `gh auth token`
- glab: the `glab` feature wraps the binary and sets `GITLAB_TOKEN` per command from `~/.secrets/gitlab-work` or `gitlab-personal` based on `origin`. `GITLAB_TOKEN` is not exported

## Insecure packages

`permittedInsecurePackages` in `modules/nix/flake-parts/lib.nix` allows `rider-2026.2.4` (CVE-2026-111497, CVE-2026-114938). Rider 2026.3 can't land in nixpkgs until its `libsoup_2_4` / `webkitgtk_4_0` dependencies are resolved (nixpkgs#590447). Remove the entry once nixpkgs ships a fixed Rider.

## Verifying refactors

Compare `config.system.build.toplevel.drvPath` and `homeConfigurations.<host>.activationPackage.drvPath` for every host before and after. Reordering modules can change `buildEnv` path order (and so the hash) without changing contents; check with `nix-diff` that only path order differs.
