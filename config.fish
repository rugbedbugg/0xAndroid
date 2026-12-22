# >>> termux-rice >>>
# Terminal look for Termux. install.sh syncs this block between its markers.
set -g fish_greeting
fish_add_path -g "$HOME/.local/bin" "$HOME/go/bin" "$HOME/.cargo/bin"

bind \ch backward-kill-word

abbr --add -- ll 'ls -lah'
abbr --add -- gs 'git status'

# The transient prompt keeps completed commands short when the terminal
# reflows, as on the desktop.
function starship_transient_prompt_func
    starship module character $argv
end

starship init fish | source
enable_transience

# Show fastfetch on new Termux sessions instead of the default MOTD.
if status is-interactive; and status is-login; and not set -q TMUX
    if command -q fastfetch
        fastfetch
    end
end
# <<< termux-rice <<<
