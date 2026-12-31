-- Makes parts and guns really yours, for scripts/weapon_loadouts.luau (game build 1.0.2.1).
--
-- A gun is a record in the weapon locker of the character, and its parts are records under it. A part
-- that has such a record stays on the gun: in the trunk, in the locker, after a save. The game's shops
-- make these records with the two functions used here:
--   INVENTORY::_INVENTORY_ADD_ITEM_BY_GUID     (inventory, block) -> id    a new record under another one
--   INVENTORY::_INVENTORY_MOVE_INVENTORY_ITEM  (inventory, block) -> id    a record to another slot
-- The block is one the game's scripts would make: first the address of its type, then the fields. The
-- game compares the type's number before it reads anything, and does its own checks on the fields.
-- The layout of the fields: Kerosene's src/wallet.cpp (addItemAt, by Maxello1), MIT licence,
-- Copyright (c) 2026 ACDevkit and the Kerosene contributors, checked against the game's code.
--
-- A part cannot be taken out of its gun again, only a gun as a whole can be deleted. So a gun this mod
-- gave is remembered by its id, and those are the only owned guns it ever deletes.
--
-- Everything here calls the game, so only from vise.on_tick.

local Own = {}

Own.LOCKER_SLOT = 0x7A78C04D   -- a gun in this slot is kept by the game
Own.BODY_SLOT = 0x1D2757A5     -- a gun in this one is gone once it leaves the body
Own.TRUNK_SLOT = 0xB0D77466    -- a gun in a vehicle's trunk

local REASON = 0xE4DF46D5      -- joaat("default")
local COVERAGE = 0xE52C5697    -- what a wrap covers: its choices are not all in the data file
local MAX_KEPT = 200           -- guns remembered, the oldest go first

-- Where the game's own code holds the number of each type (it compares with it). Read before the
-- first use: on any other build something else is there, and nothing is called.
local ADD = { at = 0x3EAE9ED, low = 0xDF027728, high = 0xD21B3990 }
local MOVE = { at = 0x3EA6665, low = 0xBAF47087, high = 0x9D558BED }

local reported = {}
local function call(name, sig, ...)
    local ok, a = pcall(vise.native.call, name, sig, ...)
    if not ok then
        if not reported[name] then
            reported[name] = true
            vise.log(string.sub("weapon_loadouts: " .. name .. " failed: " .. tostring(a), 1, 250))
        end
        return nil
    end
    return a
end

local base, checked = nil, nil

-- True when this is the game build the numbers above were read from.
function Own.ready()
    if checked == nil then
        checked = false
        base = tonumber(call("VISE::_GAME_IMAGE_BASE", "->u64") or 0)
        if base ~= nil and base > 0 then
            checked = true
            for _, kind in ipairs({ ADD, MOVE }) do
                local bytes = vise.memory.read(base + kind.at, 8)
                if bytes == nil or buffer.readu32(bytes, 0) ~= kind.low or buffer.readu32(bytes, 4) ~= kind.high then
                    checked = false
                end
            end
        end
        if not checked then
            vise.log("weapon_loadouts: parts cannot be made permanent on this game build")
        end
    end
    return checked
end

-- A block whose type is `kind`: the game looks for the type's number 0x10 behind the address.
local function block(kind, size)
    local b = buffer.create(size)
    local at = base + kind.at - 0x10
    buffer.writeu32(b, 0, at % 4294967296)
    buffer.writeu32(b, 4, math.floor(at / 4294967296))
    return b
end

-- Asks for a new record: `item` in `slot` under the record `parent` (16 bytes, as records hold it).
-- It is there a moment later, when the game agrees. false: it was not even asked.
function Own.add(inv, parent, slot, item)
    if #parent ~= 16 or not Own.ready() then
        return false
    end
    local b = block(ADD, 0x50)
    buffer.writeu32(b, 0x08, REASON)
    buffer.writeu32(b, 0x24, item)
    buffer.writei32(b, 0x28, 1)
    buffer.writestring(b, 0x2C, parent)
    buffer.writeu32(b, 0x3C, slot)
    return call("INVENTORY::_INVENTORY_ADD_ITEM_BY_GUID", "i32,buf->i32", inv, b) ~= nil
end

-- Asks to move the record `id` into `slot` under `parent`. amount: the record's own.
function Own.move(inv, id, parent, slot, amount)
    if #id ~= 16 or #parent ~= 16 or not Own.ready() then
        return false
    end
    local b = block(MOVE, 0x48)
    buffer.writestring(b, 0x14, id)
    buffer.writestring(b, 0x24, parent)
    buffer.writeu32(b, 0x34, slot)
    buffer.writeu32(b, 0x38, math.max(amount or 1, 1))
    return call("INVENTORY::_INVENTORY_MOVE_INVENTORY_ITEM", "i32,buf->i32", inv, b) ~= nil
end

local function equip(inv, id, on, slot)
    local b = buffer.create(32)
    buffer.writestring(b, 0, id)
    call("INVENTORY::_INVENTORY_EQUIP_ITEM_WITH_GUID", "i32,buf,b,u32->i32", inv, b, on, on and slot or 0)
end

---------------------------------------------------------------------------
-- The guns this mod gave
---------------------------------------------------------------------------

local read, children, wait_until = nil, nil, nil -- the readers of the main script
local kept, order, dirty = {}, {}, false         -- id as text -> weapon; oldest first

local function text_of(id)
    return (string.gsub(id, ".", function(c)
        return string.format("%02X", string.byte(c))
    end))
end

-- helpers = { read = read_record, children = read_children, wait_until = wait_until }
function Own.start(helpers)
    read, children, wait_until = helpers.read, helpers.children, helpers.wait_until
    local ok, list = pcall(vise.storage.get, "kept_guns")
    for _, line in ipairs(ok and type(list) == "table" and list or {}) do
        local id, item = string.match(tostring(line), "^(%x+):(%x+)$")
        if id ~= nil and #id == 32 and #item == 8 and kept[id] == nil then
            kept[id] = tonumber(item, 16)
            order[#order + 1] = id
        end
    end
end

function Own.save()
    if not dirty then
        return
    end
    dirty = false
    while #order > MAX_KEPT do
        kept[table.remove(order, 1)] = nil
    end
    local list = {}
    for i, id in ipairs(order) do
        list[i] = string.format("%s:%08X", id, kept[id])
    end
    local ok, saved = pcall(vise.storage.set, "kept_guns", list)
    if not ok or saved ~= true then
        vise.log("weapon_loadouts: could not save the list of kept guns")
    end
end

function Own.any()
    return #order > 0
end

-- True for a gun this mod gave and made yours.
function Own.gave(record)
    return kept[text_of(record.id)] == record.item
end

function Own.forget(id)
    local text = text_of(id)
    if kept[text] ~= nil then
        kept[text], dirty = nil, true
        for i, other in ipairs(order) do
            if other == text then
                table.remove(order, i)
                break
            end
        end
    end
end

local function wait_for_slot(inv, id, slot)
    return wait_until(1, function()
        local now = read(inv, id)
        return now ~= nil and now.slot == slot
    end)
end

-- A gun that is on the body only becomes one you own. It stays where it is, with its parts and its id.
function Own.keep(inv, id)
    local record = read(inv, id)
    if record == nil or record.slot ~= Own.BODY_SLOT or not Own.move(inv, id, record.parent, Own.LOCKER_SLOT, record.amount)
        or not wait_for_slot(inv, id, Own.LOCKER_SLOT) then
        return false
    end
    local text = text_of(id)
    if kept[text] == nil then
        order[#order + 1] = text
    end
    kept[text], dirty = record.item, true
    return true
end

-- The other way round, for a gun this mod gave: after this the game deletes it like any borrowed one.
function Own.release(inv, record)
    return Own.gave(record) and Own.move(inv, record.id, record.parent, Own.BODY_SLOT, record.amount)
        and wait_for_slot(inv, record.id, Own.BODY_SLOT)
end

-- A gun this mod gave that comes back as a borrowed one (out of a trunk) is made yours again. Looks
-- only at the gun in the hands, when that changed, and never waits.
local last_held = nil
function Own.watch(inv, id)
    if id == nil or id == last_held then
        last_held = id
        return
    end
    local record = read(inv, id)
    if record ~= nil and record.slot == Own.BODY_SLOT and Own.gave(record) then
        if call("VISE::_IS_MISSION_ACTIVE", "->b") == true then
            return -- asked again later
        end
        Own.move(inv, id, record.parent, Own.LOCKER_SLOT, record.amount)
    end
    last_held = id
end

---------------------------------------------------------------------------
-- Parts
---------------------------------------------------------------------------

-- Parts only show under the base part of the gun.
local function base_of(inv, gun_id, info)
    for _, record in ipairs(children(inv, gun_id)) do
        if record.slot == info.base_slot and record.fitted then
            return record
        end
    end
    return nil
end

-- A colour, coating or wrap slot takes one finish for good, a second one is refused. True when `parts`
-- ({ [slot] = item }) wants another finish than the gun has.
function Own.clash(inv, gun_id, info, parts)
    local base = base_of(inv, gun_id, info)
    local there, right = {}, {}
    for _, record in ipairs(base ~= nil and children(inv, base.id) or {}) do
        there[record.slot] = true
        right[record.slot] = right[record.slot] or record.item == parts[record.slot]
    end
    for slot in pairs(parts) do
        local entry = info.by_slot[slot]
        if entry ~= nil and entry.finish and there[slot] and not right[slot] then
            return true
        end
    end
    return false
end

local function belongs(entry, item)
    if entry.slot == COVERAGE then
        return true
    end
    for _, option in ipairs(entry.options) do
        if option.item == item then
            return true
        end
    end
    return false
end

-- Gives the gun the parts in `missing` ({ [slot] = item }) for good and fits them. What worked is taken
-- out of `missing`. Gives the ones that worked as { [slot] = item } and how many there are.
function Own.book(inv, gun_id, info, missing)
    local done, count = {}, 0
    if info == nil or next(missing) == nil or not Own.ready() then
        return done, count
    end
    local base = base_of(inv, gun_id, info)
    if base == nil then
        return done, count
    end
    local before, asked = children(inv, base.id), {}
    for slot, item in pairs(missing) do
        local entry = info.by_slot[slot]
        if entry ~= nil and slot ~= info.base_slot and belongs(entry, item) then
            local sure = true
            for _, record in ipairs(before) do
                if record.slot == slot and entry.finish then
                    sure = false
                end
            end
            if Own.add(inv, base.id, slot, item) then
                asked[#asked + 1] = { slot = slot, item = item, sure = sure }
            end
        end
    end
    local function look(everything)
        local now, all = children(inv, base.id), true
        for _, part in ipairs(asked) do
            part.record = nil
            for _, record in ipairs(now) do
                if record.slot == part.slot and record.item == part.item then
                    part.record = record
                end
            end
            if part.record == nil and (part.sure or everything) then
                all = false
            end
        end
        return all
    end
    wait_until(2, function() return look(false) end)
    if not look(true) then
        wait_until(0.25, function() return look(true) end)
    end
    for _, part in ipairs(asked) do
        if part.record ~= nil then
            equip(inv, part.record.id, true, part.slot)
        end
    end
    wait_until(1, function()
        look(true)
        for _, part in ipairs(asked) do
            if part.record ~= nil and not part.record.fitted then
                return false
            end
        end
        return true
    end)
    local off = {}
    for _, part in ipairs(asked) do
        if part.record ~= nil and part.record.fitted then
            done[part.slot], missing[part.slot], count = part.item, nil, count + 1
            for _, record in ipairs(before) do -- one part per slot
                if record.slot == part.slot and record.fitted then
                    equip(inv, record.id, false)
                    off[record.id] = true
                end
            end
        end
    end
    wait_until(0.5, function()
        for _, record in ipairs(next(off) ~= nil and children(inv, base.id) or {}) do
            if off[record.id] and record.fitted then
                return false
            end
        end
        return true
    end)
    return done, count
end

return Own
