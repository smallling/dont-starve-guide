-- Keep optional engine integrations independent. Never print an exception payload
-- (other mods sometimes include player or server details in their errors).
local reported = {}
local M = {}

function M.problem(area)
    if not reported[area] then
        reported[area] = true
        if type(print) == "function" then
            print("[smallling_guide] Skipping unavailable " .. area)
        end
    end
end

function M.call(area, fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if ok then return a, b, c end
    M.problem(area)
    return nil
end

function M.read(obj, name, ...)
    if not obj then return nil end
    return M.call(name, obj[name], obj, ...)
end

-- Mod entry environments need not expose Lua's standard globals.
function M.global(G, name)
    return M.call(name, rawget(G, name))
end

function M.season(manager)
    local season = M.read(manager, "GetSeasonString")
    if type(season) == "string" then return string.lower(season) end
end

function M.number(n)
    return type(n) == "number" and n > -math.huge and n < math.huge
end

function M.amount(n)
    return M.number(n) and n >= 0 and n % 1 == 0
end

return M
