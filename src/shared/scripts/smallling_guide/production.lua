-- A target is the desired final stock. A manual recipe instead previews one
-- additional craft. Each key has one ledger entry even across multiple branches.
local safe = require("smallling_guide/compat")
local list = require("smallling_guide/checklist")
local book = require("smallling_guide/blueprints")
local M = {}

function M.carried(stock, key)
    if stock.present then return stock.present(key) end
    local n = list.have(stock, key)
    if n == 0 and stock.owns and stock.owns(key) then return 1 end
    return n
end

function M.calculate(state, id, quantity, additional)
    if not (state.stock and book.known(id) and safe.amount(quantity) and quantity >= 1 and quantity <= 99) then
        return nil, "invalid"
    end
    local stock = state.stock
    local plan = { id = id, quantity = quantity, nodes = {}, raw = {}, steps = {}, missing = 0 }
    local path, calls = {}, 0
    local function demand(key, amount)
        calls = calls + 1
        if calls > 1024 or not safe.amount(amount) or amount < 1 or amount > 99999 then return "limit" end
        if path[key] then return "cycle" end
        local node = plan.nodes[key]
        if not node then
            local have = 0
            if key ~= id or not additional then
                if book.structure(key) then
                    have = state.nearby and state.nearby[key] and 1 or 0
                else
                    have = M.carried(stock, key)
                end
            end
            if not safe.amount(have) or stock.incomplete then return "inventory" end
            node = { key = key, have = have, need = 0, batches = 0 }
            plan.nodes[key] = node
            if not book.known(key) then plan.raw[#plan.raw + 1] = node end
        end
        node.need = node.need + amount
        if node.need > 99999 then return "limit" end
        local gap = node.need - node.have
        if gap <= 0 or not book.known(key) then return end
        if not node.parts then
            if not book.available(state, key) then return "recipe" end
            if book.buffered(stock, key) then
                if key == id and quantity == 1 then plan.buffered = true; return end
                return "recipe"
            end
            local parts, level, output = book.ingredients(state, key)
            if output == nil then output = 1 end
            if not parts or not safe.amount(output) or output < 1 or output > 99999 then return "recipe" end
            node.output, node.parts, node.level = output, {}, level
            for _, part in ipairs(parts) do
                node.parts[#node.parts + 1] = { key = part[1], cost = list.required(stock, part[2]) }
            end
        end
        -- Apply the discount to a single craft, then round *batches* up once
        -- for all outstanding demand. A surplus from one branch serves another.
        local batches = math.ceil(gap / node.output)
        local extra = batches - node.batches
        if extra <= 0 then return end
        node.batches = batches
        path[key] = true
        for _, part in ipairs(node.parts) do
            local err = demand(part.key, part.cost * extra)
            if err then return err end
        end
        path[key] = nil
    end
    local err = demand(id, quantity)
    if err then return nil, err end

    -- Sort only after all branches have reserved materials. A dependency that
    -- first looked satisfied may need another batch because a sibling uses it.
    local done = {}
    local function order(node)
        if done[node.key] or node.batches == 0 then return end
        done[node.key] = true
        for _, part in ipairs(node.parts) do order(plan.nodes[part.key]) end
        node.station = book.station(stock, node.key, node.level)
        plan.steps[#plan.steps + 1] = node
    end
    local root = plan.nodes[id]
    order(root)
    -- Independent branches can be prepared in any order. Prefer a batch that
    -- is possible right now, keeping every prerequisite ahead of its consumer.
    local best, priority = 1, 0
    for i, node in ipairs(plan.steps) do
        local now = node.batches
        for _, part in ipairs(node.parts) do
            local material = plan.nodes[part.key]
            if material.batches > 0 then now = 0; break end
            now = math.min(now, math.floor(material.have / part.cost))
        end
        local rank = now == node.batches and 2 or now > 0 and 1 or 0
        if not node.station and rank > 0 then rank = rank + 2 end
        if rank > priority then best, priority = i, rank end
        node.possible = now
    end
    if best > 1 then table.insert(plan.steps, 1, table.remove(plan.steps, best)) end
    plan.have, plan.complete = root.have, root.have >= quantity
    for _, raw in ipairs(plan.raw) do
        if raw.have < raw.need then
            plan.missing = plan.missing + raw.need - raw.have
            plan.first = plan.first or raw.key
        end
    end
    return plan
end
return M
