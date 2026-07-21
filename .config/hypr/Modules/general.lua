hl.config({
    general = {
        allow_tearing = true,
        border_size = 1,
        ["col.active_border"] = {
            colors = {"0xff646464"},
            angle = 9
        },
        ["col.inactive_border"] = {
            colors = {"0xff646464"},
            angle = 0
        },
        extend_border_grab_area = false,
        gaps_in = 0,
        gaps_out = 1,
        resize_on_border = true,
        snap = {
            enabled = false
        }
    }
})