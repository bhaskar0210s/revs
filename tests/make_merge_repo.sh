#!/bin/sh
# Builds a small repository where two branches both changed f.txt before a merge:
#
#   * Shout four        ONE two three FOUR five six seven EIGHT   (HEAD)
#   *   Merge feature   ONE two three four five six seven EIGHT
#   |\
#   | * Shout eight     one two three four five six seven EIGHT   (feature)
#   * | Shout one       ONE two three four five six seven eight
#   |/
#   * Add f             one two three four five six seven eight
set -e
repo="$1"
rm -rf "$repo"
mkdir -p "$repo"
cd "$repo"
git init -q -b main
git config user.name "Test User"
git config user.email "test@example.com"
git config commit.gpgsign false

at() { # epoch, then the git command
    epoch="$1"
    shift
    env GIT_AUTHOR_DATE="@$epoch +0000" GIT_COMMITTER_DATE="@$epoch +0000" git "$@"
}

printf 'one\ntwo\nthree\nfour\nfive\nsix\nseven\neight\n' > f.txt
git add . && at 1600000000 commit -q -m "Add f"

git checkout -q -b feature
printf 'one\ntwo\nthree\nfour\nfive\nsix\nseven\nEIGHT\n' > f.txt
git add . && at 1610000000 commit -q -m "Shout eight"

git checkout -q main
printf 'ONE\ntwo\nthree\nfour\nfive\nsix\nseven\neight\n' > f.txt
git add . && at 1620000000 commit -q -m "Shout one"

at 1630000000 merge -q --no-ff -m "Merge feature" feature

printf 'ONE\ntwo\nthree\nFOUR\nfive\nsix\nseven\nEIGHT\n' > f.txt
git add . && at 1640000000 commit -q -m "Shout four"
