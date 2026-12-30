#!/bin/sh
set -eu

config=${XDG_CONFIG_HOME:-"$HOME/.config"}/ghostty
state=$config/active-theme.conf
socket=$1
mode=${2:-toggle}
current() {
    if [ -f "$state" ] && [ "$(head -n 1 "$state")" = 'theme = bit-mage' ]; then
        printf '%s\n' bit-mage
    else
        printf '%s\n' solarized-light
    fi
}

preset=$(current)
if [ "$mode" = toggle ]; then
    umask 077
    file=$(mktemp "$config/.active-theme.XXXXXXXX")
    trap 'rm -f "$file"' EXIT
    if [ "$preset" = bit-mage ]; then
        preset=solarized-light
        printf '%s\n' '# Use the default theme from config.' > "$file"
    else
        preset=bit-mage
        printf '%s\n' 'theme = bit-mage' 'custom-shader = shaders/green-border.glsl' 'custom-shader-animation = false' > "$file"
    fi
    mv -f "$file" "$state"
    # Ghostty 1.2+ handles USR2 as a configuration reload.
    pkill -USR2 -u "$(id -u)" -x ghostty || :
fi

if [ "$preset" = bit-mage ]; then
    bg='#000000' fg='#22dd22' accent='#00ff00' muted='#7b68ee'
    normal='#00b300' bright='#39ff14' activity='#006600'
    warning='#b6ff00' bell='#ffffff' border='#4b4268' selection='#2a0040'
    selection_fg=$fg
else
    # Match the paper, ink and accents in themes/solarized-light-high-contrast.
    bg='#fdf6e3' fg='#002b36' accent='#004b87' muted='#16434f'
    normal='#002b36' bright='#005955' activity='#eee8d5'
    warning='#694600' bell='#a42020' border='#16434f' selection='#402064'
    selection_fg=$bg
fi

tmux -S "$socket" \
    set -g status-style "bg=$bg,fg=$fg" \; \
    set -g status-left "#[bold,bg=$accent,fg=$bg] #S #[nobold,bg=$bg,fg=$muted]│" \; \
    set -g status-right "#[fg=$muted]│ #[bold,fg=$accent]%H:%M #[fg=$muted]// #[fg=$bright]%Y-%m-%d " \; \
    set -g window-status-style "bg=$bg,fg=$normal" \; \
    set -g window-status-current-style "bold,bg=$accent,fg=$bg" \; \
    set -g window-status-last-style "bg=$bg,fg=$bright" \; \
    set -g window-status-activity-style "bold,bg=$activity,fg=$warning" \; \
    set -g window-status-bell-style "bold,bg=$bell,fg=$bg" \; \
    set -g pane-border-style "fg=$border" \; \
    set -g pane-active-border-style "fg=$bright" \; \
    set -g message-style "bg=$accent,fg=$bg" \; \
    set -g message-command-style "bold,bg=$bg,fg=$bright" \; \
    set -g mode-style "bold,bg=$selection,fg=$selection_fg" \; \
    set -g clock-mode-colour "$warning" \; \
    set -g display-panes-colour "$normal" \; \
    set -g display-panes-active-colour "$bell"
