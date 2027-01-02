#!/bin/bash
# Evaluate the NewtonScript cases with a built Newton.framework and compare with expected.txt.
#	run.sh <folder containing Newton.framework> [arm64|x86_64] [case files...]
# Without an architecture, this Mac's own is used. With case files, results are only printed.
export LC_ALL=C
here=$(cd "$(dirname "$0")" && pwd)
fw=$(cd "$1" && pwd) && [ -d "$fw/Newton.framework" ] || { echo "no Newton.framework in '$1'"; exit 2; }
arch=${2:-$(uname -m)}; shift; shift
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
mkdir "$work/bin" "$work/out"; ln -s "$fw" "$work/Frameworks"	# where the framework's install name points
clang++ -arch $arch "$here/evalns.cc" -F"$fw" -framework Newton -o "$work/bin/evalns" || exit 2

one() {	# every case gets its own process and its own home, so its own internal store
	n=$(basename "$1" .ns); mkdir "$work/home-$n"
	CFFIXED_USER_HOME="$work/home-$n" "$work/bin/evalns" "$1" > "$work/out/$n" 2>&1
	rc=$?
	# leave out heap statistics and addresses, which differ from run to run
	echo "$n: $(grep -vE '^$|Welcome|GC!|^#0x|^total|^frames|^arrays|^binar|^OT|scripts: |RefHandle' "$work/out/$n" \
		| tr -s '\n\t ' '   ' | sed -E 's/data: [0-9]+/data: N/; s/ *$//') rc=$rc" > "$work/out/$n.result"
}
[ $# -gt 0 ] && only=1 || set -- "$here"/cases/*.ns
for f in "$@"; do one "$f" & while [ $(jobs -r | wc -l) -ge 6 ]; do sleep 0.05; done; done 2>/dev/null; wait
cat "$work"/out/*.result > "$work/results"
if [ "$only" ]; then cat "$work/results"; exit; fi
if diff "$here/expected.txt" "$work/results"; then echo "PASS: $(wc -l < "$work/results" | tr -d ' ') cases, $arch"
else echo "FAIL ($arch): < is expected, > is this build"; exit 1; fi
