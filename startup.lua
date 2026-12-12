-- Microsoft Windows 3.1 boot screen for CC:Tweaked
-- Uses an attached monitor when available; otherwise uses the computer.
-- Place startup.lua and bootlogo.lua in the computer's root directory.

local logo = dofile("bootlogo.lua")

local native = term.current()
local screen = native
local monitor = peripheral.find("monitor")

if monitor then
    pcall(function()
        monitor.setTextScale(0.5)
    end)
    screen = monitor
end

term.redirect(screen)
screen.setCursorBlink(false)

local function colorCode(color)
    local names = {
        "0", "1", "2", "3", "4", "5", "6", "7",
        "8", "9", "a", "b", "c", "d", "e", "f"
    }
    for i, name in ipairs(names) do
        if 2 ^ (i - 1) == color then
            return name
        end
    end
    return "0"
end

local function nearestGray(code)
    -- Monochrome fallback for computers/monitors without color support.
    local levels = {
        ["0"] = "0", ["1"] = "8", ["2"] = "8", ["3"] = "8",
        ["4"] = "f", ["5"] = "8", ["6"] = "8", ["7"] = "8",
        ["8"] = "8", ["9"] = "8", ["a"] = "8", ["b"] = "8",
        ["c"] = "8", ["d"] = "8", ["e"] = "8", ["f"] = "f"
    }
    return levels[code] or "0"
end

local function drawLogo()
    local sw, sh = screen.getSize()
    local color = true
    if screen.isColor then
        color = screen.isColor()
    end

    -- Fit the 80x50 source image to the available character grid.
    local scale = math.min(sw / logo.width, sh / logo.height)
    local dw = math.max(1, math.floor(logo.width * scale))
    local dh = math.max(1, math.floor(logo.height * scale))
    local left = math.floor((sw - dw) / 2) + 1
    local top = math.floor((sh - dh) / 2) + 1

    screen.setBackgroundColor(colors.black)
    screen.setTextColor(colors.black)
    screen.clear()

    for dy = 0, dh - 1 do
        local sy = math.floor(dy * logo.height / dh) + 1
        local source = logo.rows[sy]
        local bg = {}

        for dx = 0, dw - 1 do
            local sx = math.floor(dx * logo.width / dw) + 1
            local code = source:sub(sx, sx)
            if not color then
                code = nearestGray(code)
            end
            bg[#bg + 1] = code
        end

        screen.setCursorPos(left, top + dy)
        screen.blit(string.rep(" ", dw), string.rep("0", dw), table.concat(bg))
    end
end

drawLogo()

-- Keep the splash visible for the demonstration.
sleep(5)

-- Leave the boot artwork visible until the next stage is implemented.
screen.setCursorBlink(false)
term.redirect(native)
