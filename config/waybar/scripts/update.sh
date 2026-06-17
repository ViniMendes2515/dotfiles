#!/bin/bash
LOCK="/tmp/paru-update.lock"

ICON="${WAYBAR_UPDATE_ICON:-software-update-available}"

UPDATE_ICON="${WAYBAR_UPDATE_ICON:-/home/vini/.config/waybar/assets/mariodetetive.png}"
STOP_ICON="${WAYBAR_STOP_ICON:-/home/vini/.config/waybar/assets/marioStop2.png}"
SUCCESS_ICON="${WAYBAR_SUCCESS_ICON:-/home/vini/.config/waybar/assets/MarioOk2.png}"

[ ! -f "$SUCCESS_ICON" ] && SUCCESS_ICON="$ICON"
[ ! -f "$STOP_ICON" ]    && STOP_ICON="$UPDATE_ICON"

notify_msg() {
    local urgency="$1"
    local title="$2"
    local body="$3"
    local icon="${4:-$UPDATE_ICON}"
    notify-send -u "$urgency" "$title" "$body" -i "$icon"
}

if [ -f "$LOCK" ]; then
    notify_msg normal "Calma irmão" "Já tá rodando..." "$STOP_ICON"
    exit 0
fi

touch "$LOCK"
notify_msg low "Procurando" "Atualizando pacotes..."

before=$(paru -Q 2>/dev/null | sort)

output=$(paru -Syu --noconfirm 2>&1)

after=$(paru -Q 2>/dev/null | sort)

updated=$(diff <(echo "$before") <(echo "$after") | grep '^>' | awk '{print $2 " " $3}')

rm -f "$LOCK"

if [ -n "$updated" ]; then
    count=$(echo "$updated" | wc -l)
    body=$(echo "$updated" | head -20 | sed 's/^/• /')
    [ $count -gt 20 ] && body="$body\n• ... e mais $((count - 20))"
    notify_msg normal "Atualizado ($count pacotes)" "$body" "$SUCCESS_ICON"
else
    notify_msg low "Deu bão" "Nada para atualizar." "$SUCCESS_ICON"
fi

pkill -SIGRTMIN+8 waybar
