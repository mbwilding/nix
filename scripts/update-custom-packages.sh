#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
search_dir="$root/modules"

for bin in curl jq nix python3; do
  command -v "$bin" >/dev/null || {
    echo "missing dependency: $bin" >&2
    exit 1
  }
done

prefetch_hash() {
  local hash_type="$1" url="$2"
  nix store prefetch-file --hash-type "$hash_type" --json "$url" 2>/dev/null | jq -r '.hash // empty' || true
}

first_match() {
  # first_match <pattern> <file>
  grep -oP "$1" "$2" | head -1 || true
}

# GitHub's unauthenticated API is limited to 60 req/hr; use a token if one is
# available so repeated runs don't exhaust it. Never fatal if none is found.
github_auth_header() {
  local token="${GITHUB_TOKEN:-${GH_TOKEN:-}}"
  if [[ -z "$token" ]] && command -v gh >/dev/null; then
    token=$(gh auth token 2>/dev/null || true)
  fi
  if [[ -n "$token" ]]; then
    echo "Authorization: Bearer $token"
  fi
}

curl_github() {
  local url="$1" auth
  auth=$(github_auth_header)
  if [[ -n "$auth" ]]; then
    curl -sf -H "$auth" "$url" || true
  else
    curl -sf "$url" || true
  fi
}

update_github_release_file() {
  local file="$1" repo cur_version latest

  repo=$(first_match '(?<=github\.com/)[^/]+/[^/]+(?=/releases/download)' "$file")
  if [[ -z "$repo" ]]; then
    echo "  skip: no github release url found"
    return
  fi

  cur_version=$(first_match '(?<=version = ")[^"]+' "$file")
  if [[ -z "$cur_version" ]]; then
    echo "  skip: no version assignment found"
    return
  fi

  latest=$(curl_github "https://api.github.com/repos/$repo/releases/latest" | jq -r '.tag_name // empty' || true)
  latest="${latest#v}"

  if [[ -z "$latest" ]]; then
    echo "  skip: could not resolve latest release for $repo"
    return
  fi

  if [[ "$latest" == "$cur_version" ]]; then
    echo "  up to date ($cur_version) [$repo]"
    return
  fi

  echo "  $repo: $cur_version -> $latest"
  sed -i "s/version = \"$cur_version\"/version = \"$latest\"/g" "$file"

  local line_no url next_line old_val new_val new_sri
  while IFS=: read -r line_no _; do
    url=$(sed -n "${line_no}p" "$file" | sed -E 's/^\s*url = "(.*)";/\1/')
    url=${url//\$\{version\}/$latest}

    next_line=$(sed -n "$((line_no + 1))p" "$file")

    if [[ "$next_line" =~ hash\ =\ \"(.*)\"\; ]]; then
      old_val="${BASH_REMATCH[1]}"
    elif [[ "$next_line" =~ sha256\ =\ \"(.*)\"\; ]]; then
      old_val="${BASH_REMATCH[1]}"
    else
      echo "    FAILED: no hash/sha256 attribute found after $url"
      continue
    fi

    echo "    prefetching: $url"
    new_sri=$(prefetch_hash sha256 "$url")
    if [[ -z "$new_sri" ]]; then
      echo "    FAILED to prefetch $url"
      continue
    fi

    # Legacy `sha256 = "<hex>"` attributes need the SRI hash converted to base16.
    if [[ "$next_line" =~ sha256\ = ]]; then
      new_val=$(nix hash convert --to base16 "$new_sri" 2>/dev/null)
    else
      new_val="$new_sri"
    fi

    if [[ -z "$new_val" ]]; then
      echo "    FAILED to convert hash for $url"
      continue
    fi

    sed -i "s#$old_val#$new_val#" "$file"
  done < <(grep -n 'url = "https://github.com' "$file" | cut -d: -f1,1)
}

update_claude_desktop_file() {
  local file="$1" repo_base cur_version latest

  repo_base=$(first_match '(?<=url = ")https://[^"]+(?=/pool/main)' "$file")
  if [[ -z "$repo_base" ]]; then
    echo "  skip: no apt repo url found"
    return
  fi

  cur_version=$(first_match '(?<=version = ")[^"]+' "$file")
  if [[ -z "$cur_version" ]]; then
    echo "  skip: no version assignment found"
    return
  fi

  latest=$(curl -sf "$repo_base/dists/stable/main/binary-amd64/Packages" |
    awk '/^Package: claude-desktop$/{p=1; next} p && /^Version: /{print $2} /^$/{p=0}' |
    sort -V | tail -1)

  if [[ -z "$latest" ]]; then
    echo "  skip: could not resolve latest version from apt repo"
    return
  fi

  if [[ "$latest" == "$cur_version" ]]; then
    echo "  up to date ($cur_version)"
    return
  fi

  echo "  claude-desktop: $cur_version -> $latest"
  sed -i "s/version = \"$cur_version\"/version = \"$latest\"/g" "$file"

  local line_no url next_line old_val new_sri
  while IFS=: read -r line_no _; do
    url=$(sed -n "${line_no}p" "$file" | sed -E 's/^\s*url = "(.*)";/\1/')
    url=${url//\$\{version\}/$latest}

    next_line=$(sed -n "$((line_no + 1))p" "$file")
    if [[ "$next_line" =~ hash\ =\ \"(.*)\"\; ]]; then
      old_val="${BASH_REMATCH[1]}"
    else
      echo "    FAILED: no hash attribute found after $url"
      continue
    fi

    echo "    prefetching: $url"
    new_sri=$(prefetch_hash sha256 "$url")
    if [[ -z "$new_sri" ]]; then
      echo "    FAILED to prefetch $url"
      continue
    fi

    sed -i "s#$old_val#$new_sri#" "$file"
  done < <(grep -n 'url = "https://downloads\.claude\.ai' "$file" | cut -d: -f1,1)
}

update_fetchfromgithub_file() {
  local file="$1" owner repo cur_rev cur_hash latest_sha new_hash

  owner=$(first_match '(?<=owner = ")[^"]+' "$file")
  repo=$(first_match '(?<=repo = ")[^"]+' "$file")
  cur_rev=$(first_match '(?<=rev = ")[^"]+' "$file")
  cur_hash=$(first_match '(?<=hash = ")[^"]+' "$file")

  if [[ -z "$owner" || -z "$repo" || -z "$cur_rev" ]]; then
    echo "  skip: could not parse fetchFromGitHub fields"
    return
  fi

  latest_sha=$(curl_github "https://api.github.com/repos/$owner/$repo/commits/HEAD" | jq -r '.sha // empty' || true)

  if [[ -z "$latest_sha" ]]; then
    echo "  skip: could not resolve latest commit for $owner/$repo"
    return
  fi

  if [[ "$latest_sha" == "$cur_rev" ]]; then
    echo "  up to date ($cur_rev) [$owner/$repo]"
    return
  fi

  echo "  $owner/$repo: $cur_rev -> $latest_sha"

  new_hash=$(nix flake prefetch "github:$owner/$repo/$latest_sha" --json 2>/dev/null | jq -r '.hash // empty' || true)
  if [[ -z "$new_hash" ]]; then
    echo "    FAILED to prefetch github source"
    return
  fi

  sed -i "s/rev = \"$cur_rev\"/rev = \"$latest_sha\"/" "$file"
  sed -i "s#$cur_hash#$new_hash#" "$file"
}

update_gpu_unlock_file() {
  local file="$1" cur_rev cur_hash latest_sha nv new_hash h_kernel h_run
  local kernel_url run_url

  cur_rev=$(first_match '(?<=rev = ")[^"]+' "$file")
  cur_hash=$(first_match '(?<=hash = ")sha256-[^"]+(?=";\s*$)' "$file")

  latest_sha=$(curl_github "https://api.github.com/repos/Zagitta/gpu-unlock/commits/HEAD" | jq -r '.sha // empty' || true)
  if [[ -z "$latest_sha" ]]; then
    echo "  skip: could not resolve latest commit for Zagitta/gpu-unlock"
    return
  fi

  nv=$(curl -sf "https://raw.githubusercontent.com/Zagitta/gpu-unlock/$latest_sha/Makefile" |
    sed -nE 's/^NV[[:space:]]*:?=[[:space:]]*([0-9.]+).*/\1/p' | head -1 || true)
  if [[ -z "$nv" ]]; then
    echo "  skip: could not read NV driver version from upstream Makefile"
    return
  fi

  if [[ "$latest_sha" == "$cur_rev" ]]; then
    echo "  up to date ($cur_rev, driver $nv) [Zagitta/gpu-unlock]"
    return
  fi

  echo "  Zagitta/gpu-unlock: $cur_rev -> $latest_sha (driver $nv)"

  new_hash=$(nix flake prefetch "github:Zagitta/gpu-unlock/$latest_sha" --json 2>/dev/null | jq -r '.hash // empty' || true)
  kernel_url="https://download.nvidia.com/XFree86/NVIDIA-kernel-module-source/NVIDIA-kernel-module-source-$nv.tar.xz"
  run_url="https://download.nvidia.com/XFree86/Linux-x86_64/$nv/NVIDIA-Linux-x86_64-$nv-no-compat32.run"
  h_kernel=$(prefetch_hash sha256 "$kernel_url")
  h_run=$(prefetch_hash sha256 "$run_url")

  if [[ -z "$new_hash" || -z "$h_kernel" || -z "$h_run" ]]; then
    echo "    FAILED to prefetch one of: source, kernel module source, installer"
    return
  fi

  python3 - "$file" "$cur_rev" "$latest_sha" "$new_hash" "$h_kernel" "$h_run" <<'PY'
import re, sys
f, old_rev, new_rev, h_src, h_kernel, h_run = sys.argv[1:]
s = open(f).read()
s = s.replace(f'rev = "{old_rev}"', f'rev = "{new_rev}"')
hashes = iter([h_src, h_kernel, h_run])
s = re.sub(r'(hash = ")sha256-[^"]+(";)', lambda m: m.group(1) + next(hashes) + m.group(2), s)
open(f, 'w').write(s)
PY
}

update_vscode_marketplace_file() {
  local file="$1" publisher name cur_version cur_hash latest url new_hash query

  publisher=$(first_match '(?<=publisher = ")[^"]+' "$file")
  name=$(first_match '(?<=name = ")[^"]+' "$file")
  cur_version=$(first_match '(?<=version = ")[^"]+' "$file")
  cur_hash=$(first_match '(?<=hash = ")[^"]+' "$file")

  if [[ -z "$publisher" || -z "$name" || -z "$cur_version" ]]; then
    echo "  skip: could not parse marketplace extension fields"
    return
  fi

  query=$(curl -sf -X POST "https://marketplace.visualstudio.com/_apis/public/gallery/extensionquery" \
    -H "Content-Type: application/json" \
    -H "Accept: application/json;api-version=3.0-preview.1" \
    -d "{\"filters\":[{\"criteria\":[{\"filterType\":7,\"value\":\"$publisher.$name\"}]}],\"flags\":950}" || true)

  latest=$(echo "$query" | jq -r '.results[0].extensions[0].versions[0].version // empty' 2>/dev/null || true)

  if [[ -z "$latest" ]]; then
    echo "  skip: could not resolve latest marketplace version for $publisher.$name"
    return
  fi

  if [[ "$latest" == "$cur_version" ]]; then
    echo "  up to date ($cur_version) [$publisher.$name]"
    return
  fi

  echo "  $publisher.$name: $cur_version -> $latest"

  url="https://marketplace.visualstudio.com/_apis/public/gallery/publishers/$publisher/vsextensions/$name/$latest/vspackage"
  new_hash=$(prefetch_hash sha256 "$url")
  if [[ -z "$new_hash" ]]; then
    echo "    FAILED to prefetch vsix"
    return
  fi

  sed -i "s/version = \"$cur_version\"/version = \"$latest\"/g" "$file"
  sed -i "s#$cur_hash#$new_hash#" "$file"
}

prefetch_npm_deps_hash() {
  local lock_file="$1" fetcher_version="$2"
  NPM_FETCHER_VERSION="$fetcher_version" nix run nixpkgs#prefetch-npm-deps -- "$lock_file" 2>/dev/null | tail -1 || true
}

# Downloads the new tarball, runs `npm install --package-lock-only` against its
# package.json to regenerate the bundled lock file, then reprefetches npmDepsHash.
update_npm_lock_and_deps_hash() {
  local file="$1" lock_file="$2" tarball_url="$3"
  local workdir pkgdir cur_deps_hash new_deps_hash status=0 fetcher_version

  fetcher_version=$(first_match '(?<=npmDepsFetcherVersion = )[0-9]+' "$file")
  fetcher_version="${fetcher_version:-1}"

  command -v npm >/dev/null || {
    echo "    skip lock regen: npm not found on PATH"
    return 1
  }

  workdir=$(mktemp -d)

  echo "    downloading tarball to regenerate lock file"
  if curl -sfL "$tarball_url" -o "$workdir/pkg.tgz" && tar -xzf "$workdir/pkg.tgz" -C "$workdir"; then
    pkgdir="$workdir/package"
    [[ -d "$pkgdir" ]] || pkgdir="$workdir"

    echo "    running npm install --package-lock-only"
    if (cd "$pkgdir" && npm install --package-lock-only --ignore-scripts --no-audit --no-fund) >/dev/null &&
      [[ -f "$pkgdir/package-lock.json" ]]; then
      cp "$pkgdir/package-lock.json" "$lock_file"

      cur_deps_hash=$(first_match '(?<=npmDepsHash = ")[^"]+' "$file")
      new_deps_hash=$(prefetch_npm_deps_hash "$lock_file" "$fetcher_version")

      if [[ -n "$new_deps_hash" && -n "$cur_deps_hash" ]]; then
        sed -i "s#$cur_deps_hash#$new_deps_hash#" "$file"
        echo "    regenerated lock file and npmDepsHash"
      elif [[ -z "$cur_deps_hash" ]]; then
        echo "    WARNING: could not find existing npmDepsHash to replace"
        status=1
      else
        status=1
      fi
    else
      status=1
    fi
  else
    status=1
  fi

  rm -rf "$workdir"
  return "$status"
}

update_npm_file() {
  local file="$1" pname cur_version cur_hash lock_rel lock_file latest url new_hash

  pname=$(first_match '(?<=pname = ")[^"]+' "$file")
  cur_version=$(first_match '(?<=version = ")[^"]+' "$file")
  cur_hash=$(first_match '(?<=hash = ")[^"]+' "$file")
  lock_rel=$(first_match '(?<=\$\{\./)[^}]+(?=\})' "$file")

  if [[ -z "$pname" || -z "$cur_version" ]]; then
    echo "  skip: could not parse npm package fields"
    return
  fi

  latest=$(curl -sf "https://registry.npmjs.org/$pname/latest" 2>/dev/null | jq -r '.version // empty' || true)

  if [[ -z "$latest" ]]; then
    echo "  skip: could not resolve latest npm version for $pname"
    return
  fi

  if [[ "$latest" == "$cur_version" ]]; then
    echo "  up to date ($cur_version) [$pname]"
    return
  fi

  echo "  $pname: $cur_version -> $latest"

  url="https://registry.npmjs.org/$pname/-/$pname-$latest.tgz"
  new_hash=$(prefetch_hash sha512 "$url")
  if [[ -z "$new_hash" ]]; then
    echo "    FAILED to prefetch tarball"
    return
  fi

  sed -i "s/version = \"$cur_version\"/version = \"$latest\"/g" "$file"
  sed -i "s#$cur_hash#$new_hash#" "$file"

  if [[ -z "$lock_rel" ]]; then
    echo "    NOTE: no bundled package-lock.json reference found; npmDepsHash left untouched"
    return
  fi

  lock_file="$(dirname "$file")/$lock_rel"
  update_npm_lock_and_deps_hash "$file" "$lock_file" "$url" ||
    echo "    FAILED to regenerate lock file / npmDepsHash for $pname; left as-is"
}

update_dtctl_vendor_hash() {
  local file="$1" cur_hash got fake
  fake="sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="

  cur_hash=$(first_match '(?<=vendorHash = ")sha256-[^"]+' "$file")
  if [[ -z "$cur_hash" ]]; then
    echo "  skip: no dtctl vendorHash found"
    return
  fi

  got=$(nix build --no-link --impure --expr "
    let f = builtins.getFlake \"path:$root\";
    in (f.inputs.dtctl.packages.\${builtins.currentSystem}.default.overrideAttrs (_: { vendorHash = \"$fake\"; })).goModules
  " 2>&1 | sed -nE 's/^[[:space:]]*got:[[:space:]]*(sha256-[^[:space:]]+).*/\1/p' | head -1 || true)

  if [[ -z "$got" ]]; then
    echo "  skip: could not compute dtctl vendorHash"
    return
  fi

  if [[ "$got" == "$cur_hash" ]]; then
    echo "  up to date ($cur_hash) [dtctl vendorHash]"
    return
  fi

  echo "  dtctl vendorHash: $cur_hash -> $got"
  sed -i "s#$cur_hash#$got#" "$file"
}

main() {
  local files file
  mapfile -t files < <(find "$search_dir" -type f \( -name '_*.nix' -o -name 'gpu-unlock.nix' \) | sort)

  for file in "${files[@]}"; do
    echo "==> ${file#"$root"/}"
    if grep -q 'Zagitta' "$file"; then
      update_gpu_unlock_file "$file"
    elif grep -q 'buildVscodeMarketplaceExtension' "$file"; then
      update_vscode_marketplace_file "$file"
    elif grep -q 'registry\.npmjs\.org' "$file"; then
      update_npm_file "$file"
    elif grep -q 'fetchFromGitHub' "$file" && grep -q 'rev = "' "$file"; then
      update_fetchfromgithub_file "$file"
    elif grep -q 'downloads\.claude\.ai/claude-desktop/apt' "$file"; then
      update_claude_desktop_file "$file"
    elif grep -q 'github\.com/.*releases/download' "$file"; then
      update_github_release_file "$file"
    else
      echo "  skip: no recognized updater pattern (likely wraps an existing nixpkgs package)"
    fi
  done

  # Hand-maintained overrides of packages that live inside host/feature modules
  local bazecor_file="$search_dir/hosts/anon/anon.nix"
  echo "==> ${bazecor_file#"$root"/} (bazecor override)"
  update_github_release_file "$bazecor_file"

  local dtctl_file
  dtctl_file=$(find "$search_dir/features/core" -type f -name cli.nix | head -1)
  echo "==> ${dtctl_file#"$root"/} (dtctl vendorHash)"
  update_dtctl_vendor_hash "$dtctl_file"
}

main "$@"
