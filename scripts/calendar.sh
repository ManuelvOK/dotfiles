#!/bin/sh
# Calendar for a small terminal, opened by the date block of dwmblocks.
# usage: calendar.sh [month|year]
#   month (default): three months, the current one in the middle
#   year:            the whole year
# keys: Up/k/h/wheel up back, Down/j/l/wheel down forward, t today, q/Esc quit

view=${1:-month}
tday=$(date +%-d)
tmonth=$(date +%-m)
tyear=$(date +%Y)
month=$tmonth
year=$tyear

esc=$(printf '\033')
ctrly=$(printf '\031')	# st sends ^Y for wheel up on the alternate screen
ctrle=$(printf '\005')	# and ^E for wheel down

# cal highlights today only without a month argument, so mark it here.
# The three months are blocks of 22 columns, each day a cell of 3.
threemonths() {
	# block of the current month: 0, 1 or 2, anything else is not shown
	block=$(( (tyear * 12 + tmonth) - (year * 12 + month) + 1 ))
	cal --color=never -3 "$month" "$year" | awk -v b="$block" -v d="$tday" '
		NR > 2 && b >= 0 && b <= 2 {
			for (k = 0; k < 7; k++) {
				pos = b * 22 + k * 3 + 1
				if (substr($0, pos, 2) + 0 == d) {
					$0 = substr($0, 1, pos - 1) "\033[7m" substr($0, pos, 2) \
					    "\033[0m" substr($0, pos + 2)
					break
				}
			}
		}
		{ print }'
}

draw() {
	printf '\033[H\033[2J'
	if [ "$view" = year ]; then
		if [ "$year" = "$tyear" ]; then
			cal --color=always -y "$tday" "$tmonth" "$year"
		else
			cal --color=never -y "$year"
		fi
		printf '\n  Up/Down: year   t: today   q: quit'
	else
		threemonths
		printf '\n  Up/Down: month   t: today   q: quit'
	fi
}

back() {
	if [ "$view" = year ]; then
		year=$((year - 1))
	elif [ "$month" = 1 ]; then
		month=12 year=$((year - 1))
	else
		month=$((month - 1))
	fi
}

forward() {
	if [ "$view" = year ]; then
		year=$((year + 1))
	elif [ "$month" = 12 ]; then
		month=1 year=$((year + 1))
	else
		month=$((month + 1))
	fi
}

byte() {
	dd bs=1 count=1 2>/dev/null
}

# one key press. After Esc, wait briefly for the rest of an arrow key
# sequence. A lone Esc stays as it is.
key() {
	k=$(byte)
	[ "$k" = "$esc" ] || { printf '%s' "$k"; return; }
	stty min 0 time 1
	k=$k$(byte)
	case $k in "$esc["|"$esc"O) k=$k$(byte) ;; esac
	stty min 1 time 0
	printf '%s' "$k"
}

stty=$(stty -g)
trap 'stty "$stty"; printf "\033[?25h\033[?1049l"' EXIT
trap 'exit' INT TERM HUP
stty -icanon -echo min 1 time 0
# alternate screen, so the wheel sends ^Y/^E instead of scrolling back
printf '\033[?1049h\033[?25l'

while :; do
	draw
	k=$(key)
	case $k in
	"$esc") exit ;;
	"$esc[A"|"$esc[D"|"$esc"OA|"$esc"OD|k|h|"$ctrly") back ;;
	"$esc[B"|"$esc[C"|"$esc"OB|"$esc"OC|j|l|"$ctrle") forward ;;
	t) month=$tmonth year=$tyear ;;
	q) exit ;;
	esac
done
