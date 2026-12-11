-- Move the focused window to the next/previous display in OmniWM's display order.
-- The order comes from the monitor list, not from physical direction, so it works
-- however the displays are arranged.
local function stepDisplay(step: number)
    return function(ctx)
        local monitors, placement, id = ctx.monitors, ctx.placement, ctx.windowId
        if not monitors or not placement or not id or #monitors < 2 then
            return
        end
        for index, monitor in monitors do
            if monitor.id == placement.display then
                local target = monitors[(index - 1 + step) % #monitors + 1]
                omniwm.dispatch("window", "move-to-workspace", id, { display = target.id })
                return
            end
        end
    end
end

local reads = { "placement", "monitors" }
omniwm.keymap.set("Hyper+N", stepDisplay(1), { reads = reads })
omniwm.keymap.set("Hyper+P", stepDisplay(-1), { reads = reads })
