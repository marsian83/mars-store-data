#!/usr/bin/env bash
set -euo pipefail

repo=marsian83/dotfiles
branch=store/curated-fixes
folder=mars/.local/share/mars/store/curated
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
  close_existing "The last catalog build found nothing broken in curated/."
  exit 0
fi

cp -r "$checkout/$folder" "$work/curated"
python3 -I "$GITHUB_WORKSPACE/data/.github/scripts/drop_broken.py" \
  "$work/curated" "$report" "$work/body.md"

changed=()
for file in "$work"/curated/*.toml; do
  name=$(basename "$file")
  cmp -s "$file" "$checkout/$folder/$name" || changed+=("$name")
done

if [ "${#changed[@]}" = 0 ]; then
  echo "broken.txt names nothing curated/ can drop (screenshots only):"
  cat "$report"
  close_existing "The last catalog build found no curated line to drop."
  exit 0
fi

base=$(git -C "$checkout" rev-parse HEAD)
if gh api "repos/$repo/git/ref/heads/$branch" >/dev/null 2>&1; then
  gh api -X PATCH "repos/$repo/git/refs/heads/$branch" -f sha="$base" -F force=true >/dev/null
else
  gh api -X POST "repos/$repo/git/refs" -f ref="refs/heads/$branch" -f sha="$base" >/dev/null
fi
for name in "${changed[@]}"; do
  gh api -X PUT "repos/$repo/contents/$folder/$name" \
    -f message="chore(store): drop curated lines that broke in $name" \
    -f branch="$branch" \
    -f sha="$(git hash-object "$checkout/$folder/$name")" \
    -f content="$(base64 -w0 "$work/curated/$name")" >/dev/null
done

if [ -n "$existing" ]; then
  gh pr edit -R "$repo" "$existing" --body-file "$work/body.md"
else
  gh pr create -R "$repo" --base main --head "$branch" --title "$title" --body-file "$work/body.md"
fi
