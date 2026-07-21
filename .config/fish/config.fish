set -U fish_greeting



# Added by LM Studio CLI (lms)
set -gx PATH $PATH /home/aqua/.lmstudio/bin
# End of LM Studio CLI section

# Run Fastfetch only on the first Kitty tab
if status is-interactive
    if test "$TERM" = "xterm-kitty"
        if test "$KITTY_WINDOW_ID" = "1"
            neofetch
        end
    end
end
starship init fish | source

# OpenClaw Completion
test -f "/home/aqua/.openclaw/completions/openclaw.fish"; and source "/home/aqua/.openclaw/completions/openclaw.fish"


# Added by Antigravity CLI installer
set -gx PATH "/home/aqua/.local/bin" $PATH
