#!/bin/sh

# Minimal black/white tmux theme that follows the macOS appearance. Override
# with TMUX_APPEARANCE=light or TMUX_APPEARANCE=dark when testing.
mode=${TMUX_APPEARANCE:-}

tmux_bin=$(command -v tmux) || exit 127

if [ -z "$mode" ] && [ "$(uname -s)" = "Darwin" ]; then
    if /usr/bin/defaults read -g AppleInterfaceStyle 2>/dev/null | grep -qi dark; then
        mode=dark
    else
        mode=light
    fi
fi

# Text colors are the same in both modes so they stay readable even if the
# detected mode and Ghostty's theme disagree. Only borders change per mode.
accent="#d65d0e"   # gruvbox orange: selected tab, highlights
muted="#928374"    # gruvbox grey: inactive tabs, time
activity="#b8a060" # muted amber: unread activity dot
fg="default"       # Ghostty's own text color
invert_bg="$accent"
invert_fg="#ffffff"

if [ "$mode" = "light" ]; then
    faint="#d6d6d6"   # borders
else
    faint="#504945"
fi

# bg=default lets the bar blend into whatever background Ghostty uses.
"$tmux_bin" set-option -gq status-style "bg=default,fg=$muted"
"$tmux_bin" set-option -gq status-left "#[fg=$fg,bold] #S #[default]#[fg=$faint]│ "
"$tmux_bin" set-option -gq status-right "#{?client_prefix,#[fg=$accent bold]● ,}#[fg=$muted]%H:%M "
"$tmux_bin" set-option -gq window-status-format "#[fg=$muted] #I #W#{?window_zoomed_flag, ◻,}#{?window_activity_flag,#[fg=$activity] ●#[fg=$muted],} "
"$tmux_bin" set-option -gq window-status-current-format "#[fg=$accent,bold] #I #W#{?window_zoomed_flag, ◻,} "
"$tmux_bin" set-option -gq window-status-style "fg=$muted"
"$tmux_bin" set-option -gq window-status-current-style "fg=$accent"
"$tmux_bin" set-option -gq window-status-bell-style "fg=$accent,bold,reverse"
"$tmux_bin" set-option -gq window-status-activity-style "default"
"$tmux_bin" set-option -gq pane-border-lines single
"$tmux_bin" set-option -gq pane-border-style "fg=$faint"
"$tmux_bin" set-option -gq pane-active-border-style "fg=$accent"
"$tmux_bin" set-option -gq display-panes-colour "$muted"
"$tmux_bin" set-option -gq display-panes-active-colour "$accent"
"$tmux_bin" set-option -gq message-style "bg=default,fg=$fg,bold"
"$tmux_bin" set-option -gq message-command-style "bg=default,fg=$fg"
"$tmux_bin" set-option -gq mode-style "bg=$invert_bg,fg=$invert_fg"
"$tmux_bin" set-option -gq menu-style "bg=default,fg=$fg"
"$tmux_bin" set-option -gq menu-selected-style "bg=$invert_bg,fg=$invert_fg"
"$tmux_bin" set-option -gq menu-border-style "fg=$faint"
"$tmux_bin" set-option -gq menu-border-lines rounded
"$tmux_bin" set-option -gq popup-border-style "fg=$faint"
"$tmux_bin" set-option -gq popup-border-lines rounded
"$tmux_bin" set-option -gq clock-mode-colour "$accent"
"$tmux_bin" set-option -gq copy-mode-match-style "bg=$faint,fg=$fg"
"$tmux_bin" set-option -gq copy-mode-current-match-style "bg=$invert_bg,fg=$invert_fg"
"$tmux_bin" set-option -gq @system_theme "$mode"
