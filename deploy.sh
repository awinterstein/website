#!/bin/bash

# get the directory in which this script is located (the theme source dir)
SOURCE_DIR=$(cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd)

# build the website first (and do not deploy anything, if that failed)
"$SOURCE_DIR/build.sh" || exit 1

# sync the files to the web hosting
rsync -r --delete "$SOURCE_DIR/public/" dividuus.cerritus.eu:/home/sites/site100040730/web/winterstein.biz/
