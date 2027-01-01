#!/usr/bin/env bash
# Gets Remix for a friend on Linux, as remix-starter.exe does on Windows: asks for their name and the invite,
# waits for the host to let them in, fetches the host's own Remix and opens it in the room. Needs no root.
# tools/starter-linux.sh fills in which helper (crates/remix-fetch) it trusts and runs no other.
#   bash remix-join.sh [invite link] [name]
set -euo pipefail

want=a2c9e1b13e287e1d5ee479c6856f7d4b521bfb67d1b3116c98bc3fc3843c9572
site=${REMIX_STARTER_FROM:-https://masc0t.github.io/remix-join/}
data=${XDG_DATA_HOME:-$HOME/.local/share}
app=$data/remix-game/app/remix

fail() { printf '\n%s\n' "$*" >&2; exit 1; }

[ "$(uname -s) $(uname -m)" = "Linux x86_64" ] || fail "This is for an x86-64 Linux PC."

# The room code in an invite: its link, or the code by itself.
code_in() { printf '%s' "$1" | grep -oiE '[0-9a-f]+' | grep -xE '.{64}' | head -1 | tr 'A-F' 'a-f' || true; }

invite=${1-} name=${2-}
code=$(code_in "$invite")
while [ -z "$code" ]; do
	[ -z "$invite" ] || echo "That has no room code in it."
	read -rp "Paste the invite link: " invite </dev/tty || fail "No invite."
	code=$(code_in "$invite")
done

if [ ! -x "$app" ]; then
	# As the host will see it: letters, numbers, spaces, _ and -, and never an option of the helper's.
	tidy() { printf '%s' "$1" | sed -E 's/[^[:alnum:] _-]//g; s/^[ -]+//; s/ +$//'; }
	name=$(tidy "$name")
	while [ -z "$name" ]; do
		read -rp "Your name in the game: " name </dev/tty || fail "No name."
		name=$(tidy "$name")
	done

	mkdir -p "$data/remix-game"
	helper=$(mktemp "$data/remix-game/remix-fetch.XXXXXX")
	trap 'rm -f "$helper"' EXIT
	from="${site}remix-fetch-${want:0:12}-linux"
	if command -v curl >/dev/null; then curl -fsSL -o "$helper" "$from"; else wget -qO "$helper" "$from"; fi ||
		fail "Part of it could not be downloaded. Are you online?"
	[ "$(sha256sum <"$helper" | cut -d' ' -f1)" = "$want" ] || fail "What arrived is not what this needs. Get it from the invite page again."
	chmod 700 "$helper"

	echo "Looking for the room..."
	# The helper leaves the room once its input closes, so it is given one that stays open.
	exec 9<> <(:)
	"$helper" "$code" "$name" --to "$(dirname "$app")" <&9 | while read -r done total; do
		case $done in
			waiting) echo "Waiting for the host to let you in..." ;;
			in) echo "You're in." ;;
			*) [ "${total:-0}" -eq 0 ] || printf '\rGetting Remix: %d%%' $((done * 100 / total)) ;;
		esac
	done || fail "Remix is not here yet: see above, then run this again."
	echo
	chmod 755 "$app"
	kept=$data/remix-game/player.json
	[ -e "$kept" ] || printf '{"name":"%s"}' "$name" >"$kept"
	rm -f "$helper"
	trap - EXIT
fi

missing=$(ldd "$app" 2>/dev/null | sed -n 's/^[[:space:]]*\([^ ]*\) => not found.*/\1/p' || true)
if [ -n "$missing" ]; then
	printf '\nRemix is here, but it needs these first:\n%s\n' "$missing" >&2
	command -v pacman >/dev/null && echo "On Arch: sudo pacman -S --needed alsa-lib libxkbcommon-x11 libxcb" >&2
	fail "Install them, then run this again."
fi

echo "Opening Remix. Next time, find it in your list of programs."
exec "$app" --join "$code"
