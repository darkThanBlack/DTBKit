#!/bin/bash

# Deploy scripts
git checkout main;
xcodegen;
git add .;
git commit . -m 'daily';
git pull --ff;
git push;
jazzy \
  --clean \
  --author darkThanBlack \
  --author_url https://darkthanblack.github.io \
  --source-host github \
  --source-host-url https://github.com/darkThanBlack/DTBKit \
  --exclude "Sources/Chain/*" \
  --output jazzy_docs \
  --theme apple;
mv jazzy_docs ~/Documents/jazzy_docs;
git checkout gh-pages;
git pull --ff;
mv ~/Documents/jazzy_docs ./;
rm -rf ~/Documents/jazzy_docs;
# git add .;
# git commit . -m 'deploy from jazzy';
# git push;
# git checkout main