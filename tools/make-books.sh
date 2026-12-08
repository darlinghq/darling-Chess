#!/bin/sh
# Copyright (C) 2026 Lubos Dolezel
#
# Builds the opening books prebuilt/books/nbook.db and zbook.db from sjeng/books/nbook.pgn and zhbook.pgn, as the
# "Opening Books" target of the Xcode project does: the engine, run by hand, reads the games and writes the books
# with the platform's ndbm. The books have to be written by the Darwin ndbm (a Berkeley DB hash file), so run this
# inside Darling with the engine built by this project:
#
#   darling shell /Volumes/SystemRoot/<path>/tools/make-books.sh <path to sjeng.ChessEngine> <output directory>
#
# The files are build output of the GPL sources and are checked in so that the Darling build does not need to run
# the engine.
set -eu
engine=$1
out=$2
here=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$out"
cp "$here/sjeng/books/nbook.pgn" "$here/sjeng/books/zhbook.pgn" "$out/"
cd "$out"
printf 'variant normal\nbook\nnbook.pgn\n10000000\nquit\n' | "$engine"
printf 'variant crazyhouse\nbook\nzhbook.pgn\n10000000\nquit\n' | "$engine"
rm -f nbook.pgn zhbook.pgn
