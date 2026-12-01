#!/usr/bin/env bash
set -euo pipefail

repo=marsian83/dotfiles
branch=store/curated-fixes
file=mars/.local/share/mars/store/curated.toml
title="Store: drop curated lines that broke"
checkout=$1
report=$2
work=$(mktemp -d)

existing=$(gh pr list -R "$repo" --head "$branch" --state open --json number --jq '.[0].number // empty')

close_existing() {
  if [ -n "$existing" ]; then
    gh pr close -R "$repo" "$existing" --delete-branch --comment "$1"
  fi
}

if [ ! -s "$report" ]; then
  close_existing "The last catalog build found nothing broken in curated.toml."
  exit 0
fi

cp "$checkout/$file" "$work/curated.toml"
python3 -I "$GITHUB_WORKSPACE/data/.github/scripts/drop_broken.py" \
  "$work/curated.toml" "$report" "$work/body.md"

if cmp -s "$work/curated.toml" "$checkout/$file"; then
  echo "broken.txt names nothing curated.toml can drop (screenshots only):"
  cat "$report"
  close_existing "The last catalog build found no curated line to drop."
  exit 0
fi

base=$(git -C "$checkout" rev-parse HEAD)
blob=$(git hash-object "$checkout/$file")
if gh api "repos/$repo/git/ref/heads/$branch" >/dev/null 2>&1; then
  gh api -X PATCH "repos/$repo/git/refs/heads/$branch" -f sha="$base" -F force=true >/dev/null
else
  gh api -X POST "repos/$repo/git/refs" -f ref="refs/heads/$branch" -f sha="$base" >/dev/null
fi
gh api -X PUT "repos/$repo/contents/$file" \
  -f message="chore(store): drop curated lines that broke" \
  -f branch="$branch" \
  -f sha="$blob" \
  -f content="$(base64 -w0 "$work/curated.toml")" >/dev/null

if [ -n "$existing" ]; then
  gh pr edit -R "$repo" "$existing" --body-file "$work/body.md"
else
  gh pr create -R "$repo" --base main --head "$branch" --title "$title" --body-file "$work/body.md"
fi
