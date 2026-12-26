#!/bin/bash

# Builds the website and uploads it to the web hosting. The upload is done via SSH (rsync) by default,
# or via FTP (lftp) if the parameter "--ftp" is given.

usage() {
    echo "Usage: $(basename "$0") [--ftp]"
    echo "  --ftp   upload via FTP instead of SSH (needs the file .ftp-config with HOST, USER and PASS)"
}

# get the directory in which this script is located (the website source dir)
SOURCE_DIR=$(cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd)

USE_FTP=false
for arg in "$@"; do
    case "$arg" in
        --ftp) USE_FTP=true ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown parameter: $arg" >&2; usage >&2; exit 1 ;;
    esac
done

# check the requirements for the FTP upload before starting the build
if [ "$USE_FTP" = true ]; then
    if ! command -v lftp >/dev/null 2>&1; then
        echo "The program 'lftp' is needed for the FTP upload." >&2
        exit 1
    fi

    # import the FTP configuration (the file must set HOST, USER and PASS)
    unset HOST USER PASS
    # shellcheck source=/dev/null
    [ -f "$SOURCE_DIR/.ftp-config" ] && source "$SOURCE_DIR/.ftp-config"
    if [ -z "$HOST" ] || [ -z "$USER" ] || [ -z "$PASS" ]; then
        echo "The file .ftp-config must exist and set HOST, USER and PASS." >&2
        exit 1
    fi
fi

# build the website first (and do not deploy anything, if that failed)
"$SOURCE_DIR/build.sh" || exit 1

# sync the files to the web hosting (files that are not part of the website anymore are deleted there)
if [ "$USE_FTP" = true ]; then
    # the password is given as environment variable, so that it does not show up in the list of processes
    LFTP_PASSWORD="$PASS" lftp <<EOF
set cmd:fail-exit yes
open --user "$USER" --env-password "$HOST"
mirror --continue --reverse --delete --verbose "$SOURCE_DIR/public/" /
bye
EOF
else
    rsync -r --delete "$SOURCE_DIR/public/" dividuus.cerritus.eu:/home/sites/site100040730/web/winterstein.biz/
fi
