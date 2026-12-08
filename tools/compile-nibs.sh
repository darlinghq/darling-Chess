#!/bin/sh
# Copyright (C) 2026 Lubos Dolezel
#
# Compiles the Base.lproj .xib sources into the .nib files kept in prebuilt-nibs/Base.lproj/. Run on macOS with
# Xcode installed (ibtool); Darling has no ibtool. The compiled nibs are build output of Apple's sources and are
# checked in so that the Darling build does not need a Mac.
#
#   tools/compile-nibs.sh
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
out="$here/prebuilt-nibs/Base.lproj"
mkdir -p "$out"
for xib in "$here"/Base.lproj/*.xib; do
	name=$(basename "$xib" .xib)
	rm -rf "$out/$name.nib"
	xcrun ibtool --errors --warnings --notices --minimum-deployment-target 10.13 \
		--compile "$out/$name.nib" "$xib" >/dev/null
	echo "compiled $name"
done
