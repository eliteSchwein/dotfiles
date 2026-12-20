local mainMod = "SUPER"
local vdesk_count = 10
local monitor_config = {}
local is_switching_vdesk = false

local function refresh_monitor_config()
    local active_mons = {}

    for _, mon in ipairs(hl.get_monitors()) do
        if mon.enabled and not mon.is_mirror then
            table.insert(active_mons, mon)
        end
    end

    table.sort(active_mons, function(a, b)
        if a.x ~= b.x then return a.x < b.x end
        if a.y ~= b.y then return a.y < b.y end
        return a.name < b.name
    end)

    monitor_config = {}
    for i, mon in ipairs(active_mons) do
        table.insert(monitor_config, {
            output = mon,
            offset = (i - 1) * vdesk_count
        })
    end
end

local function set_static_rules()
    for _, mon in ipairs(monitor_config) do
        for j = 1, vdesk_count do
            local ws_id = tostring(mon.offset + j)

            local rule = {
                workspace = ws_id,
                monitor = mon.output.name
            }

            if j == 1 then
                rule.default = true
            end

            hl.workspace_rule(rule)
        end
    end
end

local function fix_startup_workspaces()
    is_switching_vdesk = true
    for _, mon in ipairs(monitor_config) do
        local workspace = mon.output.active_workspace
        local ws_id = workspace and workspace.id
        if ws_id and (ws_id <= mon.offset or ws_id > mon.offset + vdesk_count) then
            for _, client in ipairs(workspace:get_windows()) do
                hl.dispatch(hl.dsp.window.move({
                    window = client,
                    workspace = tostring(mon.offset + 1)
                }))
            end
        end
    end

    for _, mon in ipairs(monitor_config) do
        mon.output:set_workspace(mon.offset + 1)
    end

    if monitor_config[1] then
        hl.dispatch(hl.dsp.focus({ monitor = monitor_config[1].output.name }))
    end
    is_switching_vdesk = false
end

local function cleanup_orphans()
    local max_allowed_ws = #monitor_config * vdesk_count
    if max_allowed_ws == 0 then return end

    for i = max_allowed_ws + 1, 50 do
        local ws_name = tostring(i)
        local windows = hl.get_workspace_windows(ws_name)
        if windows and #windows > 0 then
            local vdesk_id = ((i - 1) % vdesk_count) + 1
            local new_ws = tostring(((#monitor_config - 1) * vdesk_count) + vdesk_id)
            for _, client in ipairs(windows) do
                hl.dispatch(hl.dsp.window.move({
                    window = "address:" .. client.address,
                    workspace = tostring(new_ws)
                }))
            end
        end
    end
end

local function handle_monitor_change()
    refresh_monitor_config()
    set_static_rules()
    cleanup_orphans()
end

local function switch_vdesk(vdesk_id)
    if is_switching_vdesk then return end

    is_switching_vdesk = true

    for _, mon in ipairs(monitor_config) do
        local ws_id = mon.offset + vdesk_id
        local active_ws = mon.output.active_workspace
        if not active_ws or active_ws.id ~= ws_id then
            mon.output:set_workspace(ws_id)
        end
    end

    is_switching_vdesk = false
end

local function handle_workspace_active(event_data)
    if is_switching_vdesk then return end

    local ws = event_data or hl.get_active_workspace()
    if not ws then return end

    local ws_num = ws.id
    if not ws_num then return end

    local vdesk_id = ((ws_num - 1) % vdesk_count) + 1

    switch_vdesk(vdesk_id)
end

local function move_to_vdesk(vdesk_id)
    local window = hl.get_active_window()
    if not window then return end
    local active_mon = hl.get_active_monitor()

    for _, mon in ipairs(monitor_config) do
        if mon.output == active_mon then
            local target_ws = tostring(mon.offset + vdesk_id)
            hl.dispatch(hl.dsp.window.move({ window = window, workspace = target_ws }))
            switch_vdesk(vdesk_id)
            return
        end
    end
end


refresh_monitor_config()
set_static_rules()

-- Only on real startup, not when the config is reloaded (e.g. by matugen).
hl.on("hyprland.start", function()
    refresh_monitor_config()
    fix_startup_workspaces()
end)

hl.on("monitor.added", handle_monitor_change)
hl.on("monitor.removed", handle_monitor_change)
-- hl.on("config.reloaded", handle_monitor_change)
hl.on("workspace.active", handle_workspace_active)

for i = 1, vdesk_count do
    local key = tostring(i)
    if i == 10 then key = "0" end
    hl.bind(mainMod .. " + " .. key, function() switch_vdesk(i) end)
    hl.bind(mainMod .. " + SHIFT + " .. key, function() move_to_vdesk(i) end)
end
