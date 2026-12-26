#! /bin/bash
set -eux
git add --update
git commit --allow-empty-message --message ''
git push
git status
