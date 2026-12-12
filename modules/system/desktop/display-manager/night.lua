-- Goddess of Night. Stable positions, independent twinkle periods.
-- Ly's eight-colour indices: black 1, magenta 6, cyan 7, white 8.
local stars = {}
local w, h
local start = ly.clock()

local function rebuildStars()
    w, h = ly.width, ly.height
    stars = {}
    for i = 1, math.floor(w * h / 78) do
        local x, y = math.random(0, w - 1), math.random(0, h - 1)
        if y >= 3 and y < h - 3 and
           (math.abs(x - w / 2) > 24 or math.abs(y - h / 2) > 6) then
            stars[#stars + 1] = {
                x = x, y = y, phase = math.random() * 6.283,
                speed = 0.4 + math.random() * 0.7,
                color = i % 3 == 0 and 7 or 6
            }
        end
    end
end

function draw()
    if w ~= ly.width or h ~= ly.height then
        rebuildStars()
    end

    local t = (ly.clock() - start) / 1000000
    for _, s in ipairs(stars) do
        local light = math.sin(s.phase + t * s.speed)
        local glyph = light > 0.96 and "+" or (light > 0.65 and "*" or ".")
        ly.putCell(string.byte(glyph), light > 0.96 and 8 or s.color, 1, s.x, s.y)
    end
end
