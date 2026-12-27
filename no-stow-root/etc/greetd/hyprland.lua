-- Hyprland session of the login screen. It runs as the user "greeter", which cannot read
-- the home directory, so scripts/install_greetd.sh copies everything it needs.

hl.on("hyprland.start", function()
    hl.exec_cmd("regreet; hyprctl dispatch 'hl.dsp.exit()'")
end)

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})

hl.config({
    input = {
        kb_layout = "eu",
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        disable_hyprland_guiutils_check = true,
        force_default_wallpaper = 0,
        background_color = "rgb(0b0405)",
    },

    ecosystem = {
        no_update_news = true,
        no_donation_nag = true,
    },
})

-- Written by scripts/install_greetd.sh: the monitors, and which one shows the login.
require("outputs")
