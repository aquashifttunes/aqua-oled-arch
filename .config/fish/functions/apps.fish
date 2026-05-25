function apps
    set app (cat ~/.config/app-whitelist | fzf)
    if test -n "$app"
        eval $app & disown
    end
end

