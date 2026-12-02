#!/bin/bash

# Deploy scripts
cd ..;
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
rm -rf ./docs;
mv ~/Documents/jazzy_docs ./docs;
rm -rf ~/Documents/jazzy_docs;
git status;
# git add .;
# git commit . -m 'deploy from jazzy';
# git push;
# git checkout main