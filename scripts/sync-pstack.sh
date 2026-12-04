#!/usr/bin/env bash
# Vendor cursor/plugins/pstack, unmodified, into vendor/pstack/.
# Usage: scripts/sync-pstack.sh [<commit-sha>|main]   (default: main)
#        scripts/sync-pstack.sh --check                 (offline: vendor/pstack matches the recorded tree)
# Records the commit, the upstream tree id of pstack/, and the plugin version in vendor/pstack.lock.
# Never edit vendor/pstack by hand: put overrides in rules/ or harness/ instead.
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
dest="$repo/vendor/pstack"
lock="$repo/vendor/pstack.lock"
mode_manifest="$repo/vendor/pstack.modes"
upstream="https://github.com/cursor/plugins.git"

tree_of_vendor() {
  # Rebuild upstream file modes because Windows does not report executable bits for new files.
  local idx mode path
  idx="$(mktemp)"; rm -f "$idx"
  GIT_INDEX_FILE="$idx" git -C "$repo" add -f -A -- vendor/pstack
  GIT_INDEX_FILE="$idx" git -C "$repo" ls-files -z -- vendor/pstack |
    GIT_INDEX_FILE="$idx" xargs -0 -n 100 git --literal-pathspecs -C "$repo" update-index --chmod=-x --
  if [[ ! -f "$mode_manifest" ]]; then
    echo "Missing pstack mode manifest: $mode_manifest" >&2
    rm -f "$idx"; return 1
  fi
  while IFS=$'\t' read -r mode path; do
    [[ -n "$mode" ]] || continue
    case "$mode" in
      100755)
        case "$path" in
          skills/*) ;;
          *) echo "Invalid pstack executable path: $path" >&2; rm -f "$idx"; return 1 ;;
        esac
        GIT_INDEX_FILE="$idx" git --literal-pathspecs -C "$repo" update-index --chmod=+x -- "vendor/pstack/$path"
        ;;
      *)
        echo "Unsupported pstack mode $mode for $path." >&2
        rm -f "$idx"; return 1
        ;;
    esac
  done < "$mode_manifest"
  GIT_INDEX_FILE="$idx" git -C "$repo" write-tree --prefix=vendor/pstack/
  rm -f "$idx"
}

if [ "${1:-}" = "--check" ]; then
  want="$(sed -n 's/^tree=//p' "$lock")"
  have="$(tree_of_vendor)"
  if [ "$want" != "$have" ]; then
    echo "vendor/pstack differs from upstream tree $want (got $have). Re-run scripts/sync-pstack.sh $(sed -n 's/^commit=//p' "$lock")." >&2
    exit 1
  fi
  echo "vendor/pstack matches upstream $(sed -n 's/^commit=//p' "$lock") (pstack $(sed -n 's/^version=//p' "$lock"))."
  exit 0
fi

ref="${1:-main}"
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
git -C "$work" init -q
git -C "$work" remote add origin "$upstream"
git -C "$work" sparse-checkout set --no-cone /pstack/ >/dev/null
git -C "$work" fetch -q --depth 1 --filter=blob:none origin "$ref"
git -C "$work" checkout -q FETCH_HEAD
sha="$(git -C "$work" rev-parse HEAD)"
tree="$(git -C "$work" rev-parse HEAD:pstack)"
version="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["version"])' "$work/pstack/plugin.json")"
mkdir -p "$dest"
if command -v rsync >/dev/null; then
  rsync -a --delete --exclude .git "$work/pstack/" "$dest/"
else
  rm -rf "$dest" && cp -a "$work/pstack" "$dest"
fi
python3 - "$work" "$sha" "$mode_manifest" <<'PY'
import subprocess, sys
work, sha, output = sys.argv[1:]
records = subprocess.check_output(["git", "-C", work, "ls-tree", "-r", "-z", f"{sha}:pstack"]).split(b"\0")
rows = []
for record in records:
    if not record:
        continue
    header, path = record.split(b"\t", 1)
    mode, _kind, _oid = header.split(b" ", 2)
    path = path.decode("utf-8")
    if mode == b"100644":
        continue
    if mode != b"100755" or not path.startswith("skills/"):
        raise SystemExit(f"Unsupported pstack mode {mode.decode()} for {path}")
    rows.append(f"100755\t{path}\n")
with open(output, "w", encoding="utf-8", newline="\n") as f:
    f.writelines(rows)
PY
printf 'source=%s\npath=pstack\ncommit=%s\ntree=%s\nversion=%s\n' "$upstream" "$sha" "$tree" "$version" > "$lock"
# Keep the UPSTREAM.md pstack row in sync with the lock.
python3 - "$repo/UPSTREAM.md" "$sha" "$version" <<'PY'
import re, sys
path, sha, version = sys.argv[1:]
text = open(path, encoding='utf-8').read()
text = re.sub(r'(<!-- pstack-pin -->).*?(<!-- /pstack-pin -->)', r'\g<1>%s, pstack %s\g<2>' % (sha[:7], version), text)
open(path, 'w', encoding='utf-8').write(text)
PY
"$0" --check
echo "Vendored pstack $version at $sha. Review with: git -C \"$repo\" status vendor/"
