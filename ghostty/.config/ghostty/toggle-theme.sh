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
        printf '%s\n' gruvbox-light
    fi
}

preset=$(current)
if [ "$mode" = toggle ]; then
    umask 077
    file=$(mktemp "$config/.active-theme.XXXXXXXX")
    trap 'rm -f "$file"' EXIT
    if [ "$preset" = bit-mage ]; then
        preset=gruvbox-light
        printf '%s\n' '# Use the default theme from config.' > "$file"
    else
        preset=bit-mage
        printf '%s\n' 'theme = bit-mage' 'custom-shader = shaders/green-border.glsl' 'custom-shader-animation = false' > "$file"
    fi
    mv -f "$file" "$state"
    # Ghostty 1.2+ handles USR2 as a configuration reload.
    pkill -USR2 -u "$(id -u)" -x ghostty || :
fi

pane_label=' #{pane_index}: #{pane_title} '
if [ "$preset" = bit-mage ]; then
    bg='#000000' fg='#22dd22' accent='#00ff00'
    normal='#00b300' bright='#39ff14' activity='#006600'
    warning='#b6ff00' bell='#ffffff' border='#4b4268' selection='#2a0040'
    selection_fg=$fg
    clock_ink=$accent date_ink=$bright clock_mode=$warning
    pane_number=$normal active_pane_number=$bell active_border=$bright
else
    bg='#1d2021' fg='#f9f5d7' accent='#fabd2f'
    normal=$fg bright=$accent activity='#3c3836'
    warning='#fe8019' bell='#fb4934' border='#504945' selection='#fabd2f'
    clock_ink=$fg date_ink=$fg clock_mode='#755000'
    # These overlays and borders sit on the cream terminal canvas.
    pane_number=$bg active_pane_number='#9d0006' active_border='#755000'
    selection_fg=$bg
    pane_label="#{?pane_active,#[bold fg=$bg bg=$accent],#[fg=$fg bg=$bg]}$pane_label#[default]"
fi

tmux -S "$socket" \
    set -g status-style "bg=$bg,fg=$fg" \; \
    set -g status-justify absolute-centre \; \
    set -g status-left "#[bold,bg=$accent,fg=$bg] #S " \; \
    set -g status-right "#[bold,fg=$clock_ink] %H:%M  #[nobold,fg=$date_ink]%Y-%m-%d " \; \
    set -g window-status-style "bg=$bg,fg=$normal" \; \
    set -g window-status-current-style "bold,bg=$accent,fg=$bg" \; \
    set -g window-status-last-style "bg=$bg,fg=$bright" \; \
    set -g window-status-activity-style "bold,bg=$activity,fg=$warning" \; \
    set -g window-status-bell-style "bold,bg=$bell,fg=$bg" \; \
    set -g pane-border-format "$pane_label" \; \
    set -g pane-border-style "fg=$border,bg=default" \; \
    set -g pane-active-border-style "fg=$active_border,bg=default" \; \
    set -g message-style "bg=$accent,fg=$bg" \; \
    set -g message-command-style "bold,bg=$bg,fg=$bright" \; \
    set -g mode-style "bold,bg=$selection,fg=$selection_fg" \; \
    set -g clock-mode-colour "$clock_mode" \; \
    set -g display-panes-colour "$pane_number" \; \
    set -g display-panes-active-colour "$active_pane_number"
