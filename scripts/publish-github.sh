#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_NAME="${HOMELAB_REPO_NAME:-homelab-starter-kit}"
VISIBILITY="${HOMELAB_REPO_VISIBILITY:-private}"

command -v gh >/dev/null 2>&1 || { echo 'GitHub CLI (gh) is required. Install it from https://cli.github.com/ and run gh auth login.' >&2; exit 1; }
gh auth status >/dev/null || { echo 'Not authenticated with GitHub. Run gh auth login first.' >&2; exit 1; }
[[ "$REPO_NAME" =~ ^[A-Za-z0-9_.-]+$ ]] || { echo 'Invalid repository name.' >&2; exit 2; }
[[ "$VISIBILITY" == private || "$VISIBILITY" == public ]] || { echo 'HOMELAB_REPO_VISIBILITY must be private or public.' >&2; exit 2; }

OWNER="$(gh api user --jq .login)"
USER_ID="$(gh api user --jq .id)"
FULL_NAME="$OWNER/$REPO_NAME"

# Initialize locally first so the secret scan also covers fresh ZIP extractions.
if ! git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git -C "$ROOT" init
fi
git -C "$ROOT" branch -M main

# Refuse to publish runtime state or secret files even if the ignore rules were edited.
if git -C "$ROOT" ls-files -co --exclude-standard | grep -E '(^|/)(\.env($|\.)|secrets/|appdata/|data/|backups/|rollback/|locks/.*\.env$|\.restic-env$)' | grep -vE '(^|/)\.env\.example$|^secrets/\.gitkeep$' >/dev/null; then
  echo 'Refusing to publish: possible runtime/secret files are visible to Git. Review .gitignore and remove them from the index.' >&2
  exit 1
fi

# Replace README placeholders before the first commit so badges/clone URLs are correct.
python3 - "$ROOT/README.md" "$FULL_NAME" <<'PYTHON'
from pathlib import Path
import sys
p=Path(sys.argv[1]); text=p.read_text()
repo=sys.argv[2]
name=repo.rsplit('/',1)[1]
text=text.replace('OWNER/REPOSITORY', repo)
text=text.replace('OWNER/homelab-starter-kit', repo)
text=text.replace('cd homelab-starter-kit', f'cd {name}')
p.write_text(text)
PYTHON

if ! git -C "$ROOT" config user.name >/dev/null; then git -C "$ROOT" config user.name "$OWNER"; fi
if ! git -C "$ROOT" config user.email >/dev/null; then git -C "$ROOT" config user.email "${USER_ID}+${OWNER}@users.noreply.github.com"; fi

if ! git -C "$ROOT" remote get-url origin >/dev/null 2>&1; then
  if gh repo view "$FULL_NAME" >/dev/null 2>&1; then
    git -C "$ROOT" remote add origin "https://github.com/$FULL_NAME.git"
  else
    gh repo create "$FULL_NAME" "--$VISIBILITY" --description 'Modular Docker Compose homelab starter kit with guided installation, backups, monitoring and NVIDIA media acceleration.'
    git -C "$ROOT" remote add origin "https://github.com/$FULL_NAME.git"
  fi
else
  remote="$(git -C "$ROOT" remote get-url origin)"
  case "$remote" in *"github.com/$FULL_NAME"*|*"github.com/$FULL_NAME.git"*) ;; *) echo "Existing origin does not match $FULL_NAME: $remote" >&2; exit 1;; esac
fi

git -C "$ROOT" add -A
if ! git -C "$ROOT" diff --cached --quiet; then
  git -C "$ROOT" commit -m "Publish Homelab Starter Kit v2"
fi
git -C "$ROOT" push -u origin main
printf '\nPublished: https://github.com/%s\nVisibility: %s\n' "$FULL_NAME" "$VISIBILITY"
