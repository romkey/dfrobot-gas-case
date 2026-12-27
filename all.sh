#!/bin/sh
# Build every printable file. The Makefile knows how; this is a shortcut.
cd "$(dirname "$0")" && exec make -j4 "$@"
