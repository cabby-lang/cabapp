#!/bin/sh
# CabApp's tests: its window run by a script with no screen, on a
# catalogue of its own (tests/appstream.txt, flatpak.txt, installed.txt,
# updates.txt), nothing installed for real ($CABAPP_DRY: what would be run
# is said instead):
#
#   an app looked for and opened; installed from the system's packages (a
#   wrong password first, then the right one), and from Flatpak (no
#   password); what's installed, and everything updated; one removed; and
#   one of the Cabby suite built.
#
#   tests/run.sh ./cabapp [where-to-put-the-pictures]
set -eu
EXE=${1:-./cabapp}
case $EXE in /*) ;; *) EXE=$PWD/$EXE ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
fail() { echo "FAIL: $*"; echo "--- what it printed"; cat "$WORK/out"; exit 1; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }

export CABBY_LOOK="$HERE/look" CABAPP_MANAGER=apt CABAPP_TELL=1 CABAPP_DRY=1 CABAPP_DRY_PASSWORD=sesame
export CABAPP_APPSTREAM="$HERE/appstream.txt" CABAPP_FLATPAK="$HERE/flatpak.txt"
export CABAPP_INSTALLED="$HERE/installed.txt" CABAPP_UPDATES="$HERE/updates.txt" CABAPP_SHOTS="$HERE/screenshot.png"
export HOME="$WORK/home" XDG_CACHE_HOME="$WORK/cache" XDG_DATA_HOME="$WORK/data"
mkdir -p "$HOME"

# (the window is 1180 by 780: the places clicked are where things are drawn)
SCRIPT="pause 1000; $(shot home)
text gimp; pause 200; press-key Return; pause 200; $(shot app)
press 1 1007 289; pause 300; text nope; press-key Return; pause 600; $(shot wrong-password)
text sesame; press-key Return; pause 600;
press 1 1007 341; pause 600;
press 1 115 116; pause 300; $(shot installed)
press 1 1100 81; pause 900;
press-key Escape; text abiword; press-key Return; pause 200; press 1 1098 289; pause 600;
press-key Escape; press-key Escape; press 1 115 345; pause 200; press 1 400 180; pause 200; press 1 1007 289; pause 600; $(shot suite)
close"
CABBY_GUI_SCRIPT=$(printf '%s' "$SCRIPT" | tr '\n' ' ') timeout 90 "$EXE" >"$WORK/out" 2>&1 || fail "it ran (exit $?)"

has() { grep -qF -- "$1" "$WORK/out" || fail "$2"; }
has "loaded 18 apps; 2 installed;" "the catalogue: 3 of the system's apps (not the library), 2 Flatpaks, 13 of the suite; 2 installed"
has "updates 3" "the updates read"
has "page app GNU Image Manipulation Program" "looked for (gimp) and opened, with Enter"
has "screenshots 1" "its screenshot, fetched and shown"
has "done: Installing GNU Image Manipulation Program failed" "a wrong password: not done"
grep -c "running: Installing GNU Image Manipulation Program" "$WORK/out" | grep -q 3 || fail "asked again, and installed: from the system, then from Flatpak"
has "would run: LC_ALL=C sudo -S -k -p '' DEBIAN_FRONTEND=noninteractive apt-get install -y 'gimp'" "installed from the system's packages, the password on sudo's input"
has "would run: flatpak install --user -y --noninteractive 'flathub' 'org.gimp.GIMP'" "installed from Flatpak, for you alone"
has "page installed" "what's installed, and what's new"
has "would run: LC_ALL=C sudo -S -k -p '' sh -c 'DEBIAN_FRONTEND=noninteractive apt-get upgrade -y'" "Update all: the system's packages, all together"
has "would run: flatpak update -y --noninteractive" "Update all: Flatpak's"
has "would run: LC_ALL=C sudo -S -k -p '' DEBIAN_FRONTEND=noninteractive apt-get remove -y 'abiword'" "AbiWord removed"
has "git clone -q --depth 1 https://github.com/cabby-lang/cabweb" "Cabweb, from the suite: built from its source"
has "install && mkdir -p" "Cabweb: installed (make install), and what it was built from kept"
echo "ok   its window: found, installed (system, a wrong password then the right one; Flatpak), updated, removed, the suite's built"
# a system with nothing listed (no AppStream) and Flatpak with no remote:
# why, on the home page, and the buttons that put them right
: >"$WORK/empty"
CABAPP_APPSTREAM="$WORK/empty" CABAPP_FLATPAK="$WORK/empty" \
	CABBY_GUI_SCRIPT="pause 1000; $(shot unlisted) press 1 1060 112; pause 300; text sesame; press-key Return; pause 600; press 1 1080 220; pause 600; close" \
	timeout 90 "$EXE" >"$WORK/out" 2>&1 || fail "it ran, with nothing listed (exit $?)"
has "unlisted: no appstream no remote" "nothing listed: why (no AppStream, and Flatpak with nowhere to get apps from)"
has "would run: LC_ALL=C sudo -S -k -p '' sh -c 'DEBIAN_FRONTEND=noninteractive apt-get install -y appstream && apt-get update -q'" "Install AppStream: installed, and apt's lists fetched with its"
has "would run: flatpak remote-add --user --if-not-exists flathub" "Add Flathub: for you alone"
echo "ok   nothing listed: why, and Install AppStream, Add Flathub"
echo "all passed"
