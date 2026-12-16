#!/usr/bin/env zsh
set -eu

source "${0:A:h:h}/zsh/rice.zsh"
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT

git init --bare --initial-branch=main "$fixture/remote"
git clone "$fixture/remote" "$fixture/owner"
cd "$fixture/owner"
git config user.name 'Rice test'
git config user.email 'rice-test@example.com'
print initial > tracked
git add tracked
git commit -m initial
git push -u origin main

for n in 1 2 3 4; do
  git worktree add -b "main_copy_$n" "$fixture/copy $n"
done
git branch main_copy_notes
git worktree add -b topic "$fixture/current"
cd "$fixture/current"

# Occupied copy branches must not impose a limit on parking main.
main
[[ $(git branch --show-current) == main ]]
[[ $(git -C "$fixture/owner" branch --show-current) == main_copy_5 ]]

# An unoccupied copy branch must be reused.
git switch topic
git -C "$fixture/owner" switch main
main
[[ $(git branch --show-current) == main ]]
[[ $(git -C "$fixture/owner" branch --show-current) == main_copy_5 ]]
! git show-ref --verify --quiet refs/heads/main_copy_6

# A remote update must reach every numbered copy, including those beyond three.
git clone "$fixture/remote" "$fixture/publisher"
cd "$fixture/publisher"
git config user.name 'Rice test'
git config user.email 'rice-test@example.com'
print updated > tracked
git commit -am updated
git push
expected=$(git rev-parse HEAD)
cd "$fixture/current"
main
[[ $(git rev-parse HEAD) == "$expected" ]]
for n in 1 2 3 4 5; do
  [[ $(git rev-parse "main_copy_$n") == "$expected" ]]
done
[[ $(git rev-parse main_copy_notes) != "$expected" ]]
print 'PASS: parking, reuse, and updates across all numbered copies'
