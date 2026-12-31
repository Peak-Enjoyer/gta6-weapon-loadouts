-- IVY v3.6: weapon loadouts and clothes in one menu
-- For LMB 0.9.1 + VISE 1.2.1 (game build 1.0.2.1). Offline story mode only.
--
-- Open and close: F6, or RB + D-pad right on the controller. Pick Weapon Loadouts, Clothes or another mod.
--   Up / down, W / S     move              Left / right, A / D   change a part or a colour, next gun
--   A / Enter            choose, wear      B / Backspace / Esc   back
--   X / Space            options, take off Y / F                 standard parts, other style
--   LB, RB / Q, E        tabs, categories  Right stick / J, L, I, K   turn
--   Triggers / Page Up, Page Down   zoom
--
-- Loadouts and outfits are saved in scripts/.data/weapon_loadouts.json (VISE writes it, one file per
-- script, named after the script: keep this file's name or the saved ones are not found).
-- Needs these files in scripts/lib: weapon_loadouts_data, weapon_loadouts_view, weapon_loadouts_screen,
-- weapon_loadouts_own, wardrobe_data, wardrobe_dress, wardrobe_view, wardrobe_pages, wardrobe_keep, wardrobe_more, wardrobe_lenders.
-- To remove the mod, delete this file and those eight.

---------------------------------------------------------------------------
-- Settings you can change
---------------------------------------------------------------------------

local MENU_KEY = "F6"           -- any VISE key name, for example "F9" or "HOME"
-- Controller buttons held together; the menu's own setting picks one. D-pad left opens the emote wheel.
-- Taken by others: LB + right and RB + left (VISE's menu), RB + down (the shared Mods list).
local MENU_PADS = { { "RB", "DPAD_RIGHT" }, { "LB", "DPAD_DOWN" }, { "LB", "DPAD_UP" } }
local MAX_LOADOUTS = 10
local MAX_NAME = 24             -- longest loadout name
local LIMITS = { long = 2, hand = 2, melee = 1 } -- what the game lets you carry
local ALLOW_IN_MISSIONS = true -- missions have an inventory of their own: a gun the mission gave can get lost

---------------------------------------------------------------------------
-- Fixed values
---------------------------------------------------------------------------

local Data = require("weapon_loadouts_data")
local View = require("weapon_loadouts_view")
local Own = require("weapon_loadouts_own")

local FRAME_BUDGET_MS = 1.5     -- most time a job may use per frame
local WEAPON_LOCKER = 0x7A2BBA25
local SLOT_OWNED = 0x7A78C04D   -- a gun the character owns: stays in the weapon locker when put away
local SLOT_BODY = { [0x1D2757A5] = true, [0x2AE8F328] = true } -- a gun that is on the body only
local LOCKER_SLOTS = { 0x1D2757A5, 0x7A78C04D, 0x2AE8F328 }
local UNARMED = 0x5595784F
local REMOVE_REASON = 0x8F86DE4F -- the reason the game's own removals give
local LABEL_TYPES = { 0x73186832, 0x1E32A1BB, 0x00DCA6E6 } -- short name, name, model name

local CATEGORIES = {
    "Melee", "Pistols", "Revolvers", "SMGs", "Assault Rifles", "Rifles", "Shotguns", "Sniper Rifles",
    "Machine Guns", "Launchers", "Special Guns", "Throwables", "Sports & Toys",
}

-- For weapons that are not in the name list (added by the game or by other mods).
local GROUPS = {
    [0xD49321D4] = "Melee", [0x18D5FA97] = "Pistols", [0xBE5B8969] = "Revolvers", [0xC6E9A5C5] = "SMGs",
    [0x39D5C192] = "Rifles", [0x33431399] = "Shotguns", [0xB7BBD827] = "Sniper Rifles",
    [0xA27A4F9F] = "Machine Guns", [0x992827F7] = "Launchers", [0x5C4C5883] = "Throwables",
}

-- The menu kit already blocks walking, shooting, jumping and so on. These are the ones it leaves out.
local EXTRA_BLOCK = {}
for _, name in ipairs({ "VEH_ACCELERATE", "VEH_BRAKE", "VEH_MOVE_LR", "VEH_MOVE_UD", "VEH_ATTACK", "VEH_AIM",
    "VEH_FLY_THROTTLE_UP", "VEH_BOAT_ACCELERATE", "LOOK_LR", "LOOK_UD" }) do
    EXTRA_BLOCK[#EXTRA_BLOCK + 1] = vise.joaat("INPUT_" .. name)
end

---------------------------------------------------------------------------
-- Small helpers
---------------------------------------------------------------------------

local clock = 0
local slice_start = 0
local reported = {}

local function log(text)
    vise.log(string.sub("weapon_loadouts: " .. text, 1, 250))
end

-- Calls the game. Gives nil when the call fails, and logs each failing call once.
local function call(name, sig, ...)
    local ok, a, b = pcall(vise.native.call, name, sig, ...)
    if not ok then
        if not reported[name] then
            reported[name] = true
            log(name .. " failed: " .. tostring(a))
        end
        return nil
    end
    return a, b
end

-- Only inside a job: goes on in the next frame once this frame's time is used up.
local function breathe()
    if vise.perf.now_ms() - slice_start >= FRAME_BUDGET_MS then
        vise.wait(0)
        slice_start = vise.perf.now_ms()
    end
end

local function pause(ms)
    vise.wait(ms)
    slice_start = vise.perf.now_ms()
end

-- Only inside a job: waits until check() is true, at most `seconds`.
local function wait_until(seconds, check)
    local give_up = clock + seconds
    while true do
        if check() then
            return true
        end
        if clock >= give_up then
            return false
        end
        pause(50)
    end
end

local function hex(value)
    return string.format("%08X", value)
end

local function count_keys(t)
    local n = 0
    for _ in pairs(t) do
        n = n + 1
    end
    return n
end

local function plural(n, word)
    return n .. " " .. word .. (n == 1 and "" or "s")
end

local function player()
    if not vise.native.available() then
        return nil
    end
    local ped = call("PLAYER::PLAYER_PED_ID", "->h")
    if ped ~= nil and vise.native.handle_valid(ped) then
        return ped
    end
    return nil
end

---------------------------------------------------------------------------
-- Names
---------------------------------------------------------------------------

-- The game's own text for an item, so renamed guns (Real Guns) show their new name.
local function item_label(item)
    for _, kind in ipairs(LABEL_TYPES) do
        local label = call("ITEMDATABASE::_ITEMDATABASE_LOCALIZATION_GET_VALUE", "u32,u32,i32->u32", item, kind, 0)
        if type(label) == "number" and label ~= 0 then
            local out = buffer.create(256)
            if call("VISE::_GET_TEXT_LABEL", "u32,buf,i32->b", label, out, 256) == true then
                local text = string.match(buffer.tostring(out), "^[^%z]*")
                if text ~= nil and string.match(text, "%S") then
                    return text
                end
            end
        end
    end
    return nil
end

local weapon_names = {}
local function weapon_name(item)
    local name = weapon_names[item]
    if name == nil then
        local _, known = Data.name(item)
        name = item_label(item) or known or ("Weapon " .. hex(item))
        weapon_names[item] = name
    end
    return name
end

-- The name of a part. `slot` is an entry of Data.weapon(...).slots, or nil.
local function part_name(slot, item)
    if slot ~= nil then
        for _, option in ipairs(slot.options) do
            if option.item == item then
                return option.name
            end
        end
    end
    return item_label(item) or ("Part " .. hex(item))
end

---------------------------------------------------------------------------
-- Saved loadouts
---------------------------------------------------------------------------
-- A loadout: { name, weapons = { weapon ... }, hand = item or nil }
-- A weapon:  { item, ammo = number or nil, clip = number or nil, parts = { [slot] = item } }
-- In the file a weapon is one line of text: "ITEM;ammo;clip;SLOT=PART,SLOT=PART".

local loadouts = {}

local function trim(text)
    return (string.gsub(string.gsub(text, "^%s+", ""), "%s+$", ""))
end

local function clean_name(value)
    if type(value) ~= "string" then
        return nil
    end
    local text = trim(string.gsub(string.gsub(value, "%c", " "), "%s+", " "))
    text = trim(string.sub(text, 1, MAX_NAME))
    if text == "" then
        return nil
    end
    return text
end

local function name_taken(name, except)
    for _, loadout in ipairs(loadouts) do
        if loadout ~= except and string.lower(loadout.name) == string.lower(name) then
            return true
        end
    end
    return false
end

local function free_name(wanted)
    if not name_taken(wanted, nil) then
        return wanted
    end
    for i = 2, 99 do
        local name = string.sub(wanted, 1, MAX_NAME - 3) .. " " .. i
        if not name_taken(name, nil) then
            return name
        end
    end
    return wanted
end

local function encode_weapon(weapon)
    local parts = {}
    for slot, item in pairs(weapon.parts) do
        parts[#parts + 1] = hex(slot) .. "=" .. hex(item)
    end
    table.sort(parts)
    return string.format("%s;%d;%d;%s", hex(weapon.item), weapon.ammo or -1, weapon.clip or -1, table.concat(parts, ","))
end

local function decode_weapon(text)
    if type(text) ~= "string" then
        return nil
    end
    local item, ammo, clip, parts = string.match(text, "^(%x%x%x%x%x%x%x%x);(%-?%d+);(%-?%d+);([%x=,]*)$")
    if item == nil or tonumber(item, 16) == 0 then
        return nil
    end
    local weapon = { item = tonumber(item, 16), parts = {} }
    local a, c = tonumber(ammo), tonumber(clip)
    if a >= 0 and a <= 99999 then
        weapon.ammo = a
    end
    if c >= 0 and c <= 99999 then
        weapon.clip = c
    end
    for slot, part in string.gmatch(parts, "(%x%x%x%x%x%x%x%x)=(%x%x%x%x%x%x%x%x)") do
        weapon.parts[tonumber(slot, 16)] = tonumber(part, 16)
    end
    return weapon
end

local function save_loadouts()
    local out = {}
    for i, loadout in ipairs(loadouts) do
        local weapons = {}
        for k, weapon in ipairs(loadout.weapons) do
            weapons[k] = encode_weapon(weapon)
        end
        out[i] = { name = loadout.name, weapons = weapons, hand = loadout.hand and hex(loadout.hand) or "" }
    end
    local ok, saved = pcall(vise.storage.set, "loadouts", out)
    if not ok or saved ~= true then
        log("could not save: " .. tostring(saved))
        return false
    end
    return true
end

-- Reads the file. Anything damaged is left out instead of stopping the script.
local function read_loadouts()
    local ok, raw = pcall(vise.storage.get, "loadouts")
    if not ok or raw == nil then
        return
    end
    local skipped = 0
    if type(raw) ~= "table" then
        raw, skipped = {}, 1
    end
    for _, entry in ipairs(raw) do
        local name = type(entry) == "table" and clean_name(entry.name) or nil
        if name == nil or type(entry.weapons) ~= "table" or #loadouts >= MAX_LOADOUTS then
            skipped = skipped + 1
        else
            local loadout = { name = free_name(name), weapons = {} }
            local seen = {}
            for _, text in ipairs(entry.weapons) do
                local weapon = decode_weapon(text)
                if weapon == nil or seen[weapon.item] then
                    skipped = skipped + 1
                else
                    seen[weapon.item] = true
                    loadout.weapons[#loadout.weapons + 1] = weapon
                end
            end
            if type(entry.hand) == "string" and string.match(entry.hand, "^%x+$") and #entry.hand == 8 then
                loadout.hand = tonumber(entry.hand, 16)
            end
            loadouts[#loadouts + 1] = loadout
        end
    end
    if skipped > 0 then
        log("damaged entries in the save file, left out: " .. skipped)
        pcall(vise.storage.set, "damaged_copy", raw) -- kept, so nothing is lost by the next save
    end
end

---------------------------------------------------------------------------
-- Temporary parts: on, off, or being tried for the first time
---------------------------------------------------------------------------
-- Parts you do not own are added to your inventory (weapon_loadouts_own.luau). What the game refuses
-- there is put on the gun in your hands with _ADD_WEAPON_OBJECT_COMPONENTS instead. They last until the gun is put away for good.
-- If the game ever closes during the first try, this switches itself off.

local temp_parts = true
local temp_proven = false
local temp_crashed = false

local function read_temp_setting()
    local ok, state = pcall(vise.storage.get, "temp_parts")
    state = ok and state or nil
    local known, at = pcall(vise.storage.get, "temp_at")
    if state == "testing" and known and type(at) == "number" and vise.perf.now_ms() >= at then
        -- The clock starts at zero with the game, so this is the same game: the script was only updated.
        pcall(vise.storage.set, "temp_parts", nil)
    elseif state == "testing" then
        temp_parts, temp_crashed = false, true
        pcall(vise.storage.set, "temp_parts", "off")
        log("the game closed during the first try of temporary parts: switched off")
    elseif state == "off" then
        temp_parts = false
    elseif state == "on" then
        temp_proven = true
    end
end

---------------------------------------------------------------------------
-- The weapons of this game, read from its live item list (once, when first needed)
---------------------------------------------------------------------------

local catalog = nil    -- { { item, name, category, kind } ... }
local by_item = {}

local function weapon_kind(item, category)
    if category == "Throwables" then
        return "thrown"
    elseif category == "Melee" or category == "Sports & Toys" then
        return "melee"
    elseif call("WEAPON::_IS_WEAPON_A_SHORTARM", "u32->b", item) == true then
        return "hand"
    end
    return "long"
end

local function ensure_catalog()
    if catalog ~= nil then
        return
    end
    local list, seen, used = {}, {}, {}
    local function add(item)
        if type(item) ~= "number" or item == 0 or seen[item] then
            return
        end
        seen[item] = true
        if call("WEAPON::IS_WEAPON_VALID", "u32->b", item) ~= true then
            return
        end
        local category, known = Data.name(item)
        if category == "-" then
            return -- cameras, binoculars and the like are not loadout weapons
        end
        if category == nil then
            category = GROUPS[call("WEAPON::GET_WEAPONTYPE_GROUP", "u32->u32", item) or 0]
        end
        local name = category ~= nil and (item_label(item) or known) or nil
        if name == nil then
            return
        end
        used[name] = (used[name] or 0) + 1
        if used[name] > 1 then
            name = name .. " #" .. used[name]
        end
        weapon_names[item] = name
        list[#list + 1] = { item = item, name = name, category = category, kind = weapon_kind(item, category) }
    end

    local total = call("VISE::_ITEM_INFO_COUNT", "->u32")
    if type(total) == "number" and total > 0 then
        for i = 0, math.min(total, 65535) - 1 do
            add(call("VISE::_ITEM_INFO_HASH_AT", "u32->u32", i))
            breathe()
        end
    end
    if #list == 0 then
        log("the game's item list could not be read, using the built-in weapon list")
        seen = {}
        for _, item in ipairs(Data.known()) do
            add(item)
            breathe()
        end
    end
    if #list == 0 then
        return -- not in the game yet: try again next time
    end
    table.sort(list, function(a, b)
        return a.name < b.name
    end)
    for _, entry in ipairs(list) do
        by_item[entry.item] = entry
    end
    catalog = list
    log("found " .. #list .. " weapons")
end

---------------------------------------------------------------------------
-- The character's inventory
---------------------------------------------------------------------------
-- A record is 128 bytes: +0x00 id (16 bytes), +0x10 item, +0x14 parent id, +0x24 slot,
-- +0x28 fitted, +0x38 number of children. (Same reads as VISE's own wardrobe_shop.luau.)

local function parse(record)
    return {
        id = buffer.readstring(record, 0, 16),
        item = buffer.readu32(record, 0x10),
        parent = buffer.readstring(record, 0x14, 16),
        slot = buffer.readu32(record, 0x24),
        fitted = buffer.readu8(record, 0x28) ~= 0,
        amount = math.clamp(buffer.readu32(record, 0x30), 1, 9999),
        children = math.min(buffer.readu32(record, 0x38), 512),
    }
end

local function id_buffer(id)
    local b = buffer.create(32)
    if id ~= nil then
        buffer.writestring(b, 0, id)
    end
    return b
end

local function read_record(inv, id)
    local out = buffer.create(128)
    if call("INVENTORY::INVENTORY_GET_INVENTORY_ITEM", "i32,buf,buf,b->b", inv, id_buffer(id), out, false) == true then
        return parse(out)
    end
    return nil
end

local function read_children(inv, id)
    local out = {}
    local record = read_record(inv, id)
    if record == nil then
        return out
    end
    local parent = id_buffer(id)
    for i = 0, record.children - 1 do
        local child = buffer.create(128)
        if call("INVENTORY::_INVENTORY_GET_INVENTORY_ITEM_CHILD", "i32,buf,i32,buf->b", inv, parent, i, child) == true then
            out[#out + 1] = parse(child)
        end
        breathe()
    end
    return out
end

local function inventory_of(ped)
    local inv = call("INVENTORY::_INVENTORY_GET_INVENTORY_ID_FROM_PED", "h->i32", ped)
    if type(inv) ~= "number" or inv == 0 or inv == -1 then
        return nil
    end
    return inv
end

local function held_id(ped)
    local out = buffer.create(32)
    if call("WEAPON::_GET_CURRENT_PED_WEAPON_GUID", "h,buf->b", ped, out) ~= true then
        return nil
    end
    local id = buffer.readstring(out, 0, 16)
    if id == string.rep("\0", 16) then
        return nil
    end
    return id
end

local function held_item(ped)
    local out = buffer.create(16)
    if call("WEAPON::GET_CURRENT_PED_WEAPON", "h,buf,i32,b->b", ped, out, 0, false) == nil then
        return 0
    end
    return buffer.readu32(out, 0)
end

local function carries(ped, item)
    return call("WEAPON::IS_PED_CARRYING_WEAPON", "h,u32->b", ped, item) == true
end

local function carried_items(ped)
    local out = {}
    for _, entry in ipairs(catalog or {}) do
        if carries(ped, entry.item) then
            out[#out + 1] = entry.item
        end
        breathe()
    end
    return out
end

-- The weapon locker of the character you play. Jason and Lucia share one inventory, so a locker
-- only counts when every weapon you carry has a record in it.
local function find_locker(ped, inv, items)
    local tried = {}
    local function check(gun_id)
        local gun = gun_id ~= nil and read_record(inv, gun_id) or nil
        if gun == nil or tried[gun.parent] then
            return nil
        end
        tried[gun.parent] = true
        local parent = read_record(inv, gun.parent)
        if parent == nil or parent.item ~= WEAPON_LOCKER then
            return nil
        end
        local records, have = read_children(inv, gun.parent), {}
        for _, record in ipairs(records) do
            have[record.item] = true
        end
        for _, item in ipairs(items) do
            if not have[item] then
                return nil
            end
        end
        return records
    end

    local records = check(held_id(ped))
    if records ~= nil then
        return records
    end
    for _, item in ipairs(items) do
        for _, slot in ipairs(LOCKER_SLOTS) do
            local out = buffer.create(32)
            if call("INVENTORY::INVENTORY_GET_GUID_FROM_ITEMID", "i32,buf,u32,u32,buf->b", inv, id_buffer(nil), item, slot, out) == true then
                records = check(buffer.readstring(out, 0, 16))
                if records ~= nil then
                    return records
                end
            end
        end
        breathe()
    end
    return nil
end

-- The record of a carried gun: the one in the hands, else one that is on the body only, else one this
-- mod gave, else any owned one. Never one that lies in a trunk.
local function record_for(records, item, held)
    local best, best_rank = nil, 0
    for _, record in ipairs(records or {}) do
        if record.item == item and record.slot ~= Own.TRUNK_SLOT then
            local rank = 1
            if record.id == held then
                rank = 4
            elseif SLOT_BODY[record.slot] then
                rank = 3
            elseif Own.gave(record) then
                rank = 2
            end
            if rank > best_rank then
                best, best_rank = record, rank
            end
        end
    end
    return best, best_rank
end

-- All parts under a gun. `live` is true when the part and everything above it is fitted.
local function read_parts(inv, gun_id)
    local out = {}
    local function walk(id, depth, live)
        for _, part in ipairs(read_children(inv, id)) do
            part.depth = depth
            part.live = live and part.fitted
            part.parent_live = live
            out[#out + 1] = part
            if depth < 2 and part.children > 0 and #out < 256 then
                walk(part.id, depth + 1, part.live)
            end
        end
    end
    walk(gun_id, 0, true)
    return out
end

---------------------------------------------------------------------------
-- Ammo
---------------------------------------------------------------------------

local function ammo_type(ped, item)
    local kind = call("WEAPON::GET_PED_AMMO_TYPE_FROM_WEAPON", "h,u32->u32", ped, item)
    if type(kind) ~= "number" or kind == 0 then
        kind = call("WEAPON::_GET_DEFAULT_AMMO_TYPE_FOR_WEAPON", "u32->u32", item)
    end
    if type(kind) ~= "number" or kind == 0 then
        return nil -- melee weapons
    end
    return kind
end

local function most_ammo(ped, item, kind)
    local out = buffer.create(16)
    if call("WEAPON::GET_MAX_AMMO_BY_TYPE", "h,buf,u32->b", ped, out, kind) == true and buffer.readi32(out, 0) > 0 then
        return buffer.readi32(out, 0)
    end
    if call("WEAPON::GET_MAX_AMMO", "h,buf,u32->b", ped, out, item) == true and buffer.readi32(out, 0) > 0 then
        return buffer.readi32(out, 0)
    end
    return nil
end

local function has_infinite_ammo(ped)
    return call("WEAPON::_GET_PED_UNLIMITED_AMMO_ALL_WEAPONS", "h->b", ped) == true
        or call("WEAPON::_GET_PED_UNLIMITED_AMMO_CLIP", "h->b", ped) == true
end

-- Infinite ammo on: everything to the most the game allows. Off: the saved counts, and full for
-- weapons that were added in the menu.
local function set_ammo(ped, inv, weapons, ids)
    local infinite = has_infinite_ammo(ped)
    local wanted = {}
    for _, weapon in ipairs(weapons) do
        local kind = ammo_type(ped, weapon.item)
        if kind ~= nil then
            local most = most_ammo(ped, weapon.item, kind)
            local amount = most
            if not infinite and weapon.ammo ~= nil then
                amount = most ~= nil and math.min(weapon.ammo, most) or weapon.ammo
            end
            if amount ~= nil then
                wanted[kind] = math.max(wanted[kind] or 0, amount) -- two guns can share a kind
            end
        end
        breathe()
    end
    for kind, amount in pairs(wanted) do
        call("WEAPON::SET_PED_AMMO_BY_TYPE", "h,u32,i32,u32->", ped, kind, amount, 0)
    end
    pause(100)
    for _, weapon in ipairs(weapons) do
        local id = ids[weapon.item]
        if id ~= nil and ammo_type(ped, weapon.item) ~= nil then
            local clip = nil
            if not infinite and weapon.clip ~= nil then
                clip = weapon.clip
            else
                clip = call("WEAPON::_GET_MAX_AMMO_IN_CLIP_BY_GUID", "i32,buf->i32", inv, id_buffer(id))
            end
            if type(clip) == "number" and clip > 0 then
                call("WEAPON::SET_AMMO_IN_CLIP", "h,buf,i32->b", ped, id_buffer(id), clip)
            end
        end
    end
end

---------------------------------------------------------------------------
-- Temporary parts on the gun itself
---------------------------------------------------------------------------

local temporary = {} -- gun id -> { item, parts = { [slot] = item } }

local function gun_object(ped)
    local object = call("WEAPON::GET_CURRENT_PED_WEAPON_ENTITY_INDEX", "h,i32->h", ped, 0)
    if object ~= nil and vise.native.handle_valid(object) then
        return object
    end
    return nil
end

local function is_on(object, part)
    return call("WEAPON::_IS_WEAPON_MOD_ON_WEAPON_OBJECT", "h,u32->b", object, part) == true
end

-- The game keeps the old part when a slot is taken, so that one comes off first.
local function put_on(object, item, parts)
    local info = Data.weapon(item)
    for slot, part in pairs(parts) do
        local entry = info ~= nil and info.by_slot[slot] or nil
        if not is_on(object, part) then
            View.swap(object, entry ~= nil and View.part_in(object, entry) or nil, part)
        end
    end
end

local function take_in_hand(ped, item)
    if held_item(ped) == item then
        return true
    end
    call("WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", ped, item, true, 0, false, false, 0)
    return wait_until(1.5, function()
        return held_item(ped) == item
    end)
end

-- Like record_for, but certain: with two owned ones of a kind (one still in the locker), the carried
-- one is the one that comes into the hands.
local function carried_record(ped, records, item)
    local record, rank = record_for(records, item, held_id(ped))
    if rank > 2 then
        return record
    end
    local count = 0
    for _, other in ipairs(records or {}) do
        if other.item == item and other.slot ~= Own.TRUNK_SLOT then
            count = count + 1
        end
    end
    if count > 1 and take_in_hand(ped, item) then
        record = record_for(records, item, held_id(ped))
    end
    return record
end

-- Gives how many of the parts the game confirms.
local function add_temporary(ped, weapon, id, parts)
    if not temp_parts or not take_in_hand(ped, weapon.item) then
        return 0
    end
    local object = nil
    wait_until(1, function()
        object = gun_object(ped)
        return object ~= nil
    end)
    if object == nil then
        return 0
    end
    if not temp_proven then
        pcall(vise.storage.set, "temp_at", vise.perf.now_ms())
        pcall(vise.storage.set, "temp_parts", "testing")
        pause(800) -- time for the note to reach the disk before the first try
        object = gun_object(ped)
        if object == nil or held_item(ped) ~= weapon.item then
            pcall(vise.storage.set, "temp_parts", nil)
            return 0
        end
    end
    put_on(object, weapon.item, parts)
    pause(temp_proven and 150 or 1000)
    if not temp_proven then
        temp_proven = true
        pcall(vise.storage.set, "temp_parts", "on")
    end
    object = gun_object(ped)
    local confirmed, kept = 0, {}
    if object ~= nil then
        for slot, part in pairs(parts) do
            if is_on(object, part) then
                confirmed = confirmed + 1
                kept[slot] = part
            end
        end
    end
    if confirmed > 0 then
        temporary[id] = { item = weapon.item, parts = kept }
    end
    return confirmed
end

-- Drawing a gun again can build it without its temporary parts. Checked twice a second, and only
-- while there are any.
local function keep_temporary()
    local ped = player()
    if ped == nil then
        return
    end
    local entry = temporary[held_id(ped) or ""]
    if entry == nil or held_item(ped) ~= entry.item then
        return
    end
    local object = gun_object(ped)
    if object ~= nil then
        for _, part in pairs(entry.parts) do
            if not is_on(object, part) then
                put_on(object, entry.item, entry.parts)
                break
            end
        end
    end
end

---------------------------------------------------------------------------
-- Reading what you carry
---------------------------------------------------------------------------

local function snapshot()
    local ped = player()
    if ped == nil then
        return nil, "No character to read right now."
    end
    ensure_catalog()
    local items = carried_items(ped)
    if #items == 0 then
        return nil, "You are not carrying any weapons."
    end
    local inv = inventory_of(ped)
    local records = inv ~= nil and find_locker(ped, inv, items) or nil
    local hand = held_item(ped)
    local weapons, unread = {}, 0
    for _, item in ipairs(items) do
        local weapon = { item = item, parts = {} }
        local kind = ammo_type(ped, item)
        if kind ~= nil then
            weapon.ammo = call("WEAPON::GET_PED_AMMO_BY_TYPE", "h,u32->i32", ped, kind)
        end
        local record = carried_record(ped, records, item)
        if record == nil then
            unread = unread + 1
        else
            for _, part in ipairs(read_parts(inv, record.id)) do
                if part.live and part.slot ~= 0 and part.item ~= 0 and weapon.parts[part.slot] == nil then
                    weapon.parts[part.slot] = part.item
                end
            end
            local extra = temporary[record.id]
            if extra ~= nil then
                for slot, part in pairs(extra.parts) do
                    weapon.parts[slot] = part
                end
            end
            if kind ~= nil then
                local out = buffer.create(16)
                if call("WEAPON::GET_AMMO_IN_CLIP_BY_INVENTORY_UID", "h,buf,buf->b", ped, out, id_buffer(record.id)) == true then
                    weapon.clip = math.max(0, buffer.readi32(out, 0))
                end
            end
        end
        weapons[#weapons + 1] = weapon
    end
    if by_item[hand] == nil then
        hand = nil
    elseif held_item(ped) ~= hand then
        take_in_hand(ped, hand)
    end
    return { weapons = weapons, hand = hand, unread = unread }
end

---------------------------------------------------------------------------
-- Loading
---------------------------------------------------------------------------

local function not_now(ped)
    if call("ENTITY::IS_ENTITY_DEAD", "h->b", ped) == true then
        return "Wait until you are back on your feet."
    end
    if not ALLOW_IN_MISSIONS and call("VISE::_IS_MISSION_ACTIVE", "->b") == true then
        return "Loadouts cannot be loaded during a mission."
    end
    if call("PED::IS_PED_IN_ANY_VEHICLE", "h,b,b,b->b", ped, false, false, false) == true then
        return "Get out of the vehicle first."
    end
    return nil
end

-- Deletes a gun that is on the body only, or one this mod gave. Grenades are used up anyway.
local function throw_away(ped, inv, record)
    if not SLOT_BODY[record.slot] and by_item[record.item].kind ~= "thrown" and not Own.release(inv, record) then
        return false
    end
    call("WEAPON::_REMOVE_WEAPON_FROM_PED_BY_GUID", "h,buf,u32->i32", ped, id_buffer(record.id), REMOVE_REASON)
    Own.forget(record.id)
    return true
end

-- Takes away every carried weapon that is not in `wanted`. A gun the character owns goes back to
-- the weapon locker with its parts. One that is on the body only is deleted, as the game does, and so
-- is one this mod gave: the loadout can always give it again. What lies in a trunk is never touched.
-- Owned guns are put away by type (long gun, handgun, melee) and the game picks which one. If it
-- picks a wanted one, that one is safe in the locker and load_loadout gives a copy of it instead.
local function clear_others(ped, inv, wanted)
    local stuck = {}
    for _ = 1, 24 do
        local items = carried_items(ped)
        local records = nil
        local extra, record, by_id = nil, nil, false
        for _, item in ipairs(items) do -- first what can be deleted by its id, so by type hits less
            if not wanted[item] and not stuck[item] then
                records = records or find_locker(ped, inv, items) or {}
                local found = carried_record(ped, records, item)
                local sure = found ~= nil and (SLOT_BODY[found.slot] or by_item[item].kind == "thrown" or Own.gave(found))
                if extra == nil or sure then
                    extra, record, by_id = item, found, sure
                end
                if sure then
                    break
                end
            end
        end
        if extra == nil then
            break
        end
        local kind = by_item[extra].kind
        local asked = by_id and throw_away(ped, inv, record)
        if not asked and kind ~= "thrown" then
            local class = kind == "long" and 3 or kind == "hand" and 2 or 1
            call("WEAPON::_REMOVE_PED_WEAPONS_OF_TYPE", "h,i32,u64->", ped, class, 0)
            asked = true
        end
        if not asked or not wait_until(1.5, function()
            return #carried_items(ped) < #items
        end) then
            stuck[extra] = true
            log("the game kept " .. weapon_name(extra))
        end
    end
    return next(stuck) == nil
end

-- A paint slot takes one paint for good. So a carried gun with another paint than the loadout's is
-- exchanged for a fresh one, but only one this mod gave or one that is on the body only.
local function clear_repainted(ped, inv, weapons)
    if not temp_parts or not Own.ready() then
        return
    end
    local records = nil
    for _, weapon in ipairs(weapons) do
        local info = next(weapon.parts) ~= nil and carries(ped, weapon.item) and Data.weapon(weapon.item) or nil
        if info ~= nil then
            records = records or find_locker(ped, inv, carried_items(ped)) or {}
            local record = carried_record(ped, records, weapon.item)
            if record ~= nil and (SLOT_BODY[record.slot] or Own.gave(record)) and Own.clash(inv, record.id, info, weapon.parts)
                and throw_away(ped, inv, record) then
                wait_until(1.5, function()
                    return not carries(ped, weapon.item)
                end)
            end
        end
    end
end

local function give(ped, item)
    if carries(ped, item) then
        return true
    end
    -- Last value 0: only if there is room. Other values could throw away a gun you own.
    call("VISE::_GIVE_ITEM_TO_PED", "h,u32,i32,i32->i32", ped, item, 1, 0)
    return wait_until(2, function()
        return carries(ped, item)
    end)
end

local function equip_part(inv, part, on)
    call("INVENTORY::_INVENTORY_EQUIP_ITEM_WITH_GUID", "i32,buf,b,u32->i32", inv, id_buffer(part.id), on, on and part.slot or 0)
    return wait_until(0.5, function()
        local now = read_record(inv, part.id)
        return now ~= nil and now.fitted == on
    end)
end

-- Fits the saved parts that are on the gun already or in its inventory record. Gives how many
-- parts changed, and the ones the gun does not have as { [slot] = item }.
local function fit_parts(inv, id, weapon)
    local info = Data.weapon(weapon.item)
    local base_slot = info ~= nil and info.base_slot or 0
    local changed, missing = 0, {}

    local function fit(parts, slot, item)
        local best = nil
        for _, part in ipairs(parts) do
            if part.slot == slot and part.item == item then
                if part.live then
                    return true
                end
                if best == nil or (part.parent_live and not best.parent_live) then
                    best = part
                end
            end
        end
        if best == nil or not equip_part(inv, best, true) then
            return false
        end
        changed = changed + 1
        for _, other in ipairs(parts) do -- one part per slot
            if other.slot == slot and other.parent == best.parent and other.fitted and other.id ~= best.id then
                equip_part(inv, other, false)
            end
        end
        return true
    end

    -- The base part first: every other part hangs from it.
    local parts = read_parts(inv, id)
    if weapon.parts[base_slot] ~= nil and base_slot ~= 0 then
        if not fit(parts, base_slot, weapon.parts[base_slot]) then
            missing[base_slot] = weapon.parts[base_slot]
        end
        if changed > 0 then
            parts = read_parts(inv, id)
        end
    end
    for slot, item in pairs(weapon.parts) do
        if slot ~= base_slot and not fit(parts, slot, item) then
            missing[slot] = item
        end
    end
    -- Slots the loadout leaves open go back to the standard part, or to nothing.
    for _, slot in ipairs(info ~= nil and info.slots or {}) do
        if weapon.parts[slot.slot] == nil then
            local standard = nil
            for _, option in ipairs(slot.options) do
                if option.default then
                    standard = option.item
                    break
                end
            end
            for _, part in ipairs(parts) do
                if part.slot == slot.slot and part.live and part.item ~= standard then
                    if standard ~= nil then
                        fit(parts, slot.slot, standard)
                    elseif equip_part(inv, part, false) then
                        changed = changed + 1
                    end
                    break
                end
            end
        end
    end
    return changed, missing
end

local function load_loadout(loadout)
    local ped = player()
    if ped == nil then
        return "No character to equip right now."
    end
    local problem = not_now(ped)
    if problem ~= nil then
        return problem
    end
    local inv = inventory_of(ped)
    if inv == nil then
        return "Your inventory is not ready yet. Try again in a moment."
    end
    ensure_catalog()

    local wanted, weapons, failed = {}, {}, {}
    for _, weapon in ipairs(loadout.weapons) do
        if by_item[weapon.item] ~= nil then
            wanted[weapon.item] = true
            weapons[#weapons + 1] = weapon
        else
            failed[#failed + 1] = weapon_name(weapon.item)
        end
    end
    if #weapons == 0 then
        return "\"" .. loadout.name .. "\" has no weapons to load."
    end

    local cleared = clear_others(ped, inv, wanted)
    clear_repainted(ped, inv, weapons)
    local ready = {}
    for _, weapon in ipairs(weapons) do
        if give(ped, weapon.item) then
            ready[#ready + 1] = weapon
        else
            failed[#failed + 1] = weapon_name(weapon.item)
        end
    end

    -- Parts only go on after every gun is really there with its own record.
    local ids = {}
    local records = nil
    wait_until(2, function()
        records = find_locker(ped, inv, carried_items(ped))
        for _, weapon in ipairs(ready) do
            local record = record_for(records, weapon.item, held_id(ped))
            if record == nil or (record.children == 0 and Data.has(weapon.item)) then
                return false
            end
        end
        return true
    end)
    for _, weapon in ipairs(ready) do
        local record = carried_record(ped, records, weapon.item)
        ids[weapon.item] = record ~= nil and record.id or nil
    end

    local carried_now = {}
    for _, id in pairs(ids) do
        carried_now[id] = true
    end
    for id in pairs(temporary) do
        if not carried_now[id] then
            temporary[id] = nil
        end
    end

    -- First everything that goes into the inventory: this needs no gun in the hands.
    local temporary_count, missing_count, booked_count, kept_count = 0, 0, 0, 0
    local todo = {}
    for _, weapon in ipairs(ready) do
        local id = ids[weapon.item]
        if id ~= nil then
            temporary[id] = nil
            local changed, missing = fit_parts(inv, id, weapon)
            local booked, count = {}, 0
            if temp_parts then
                booked, count = Own.book(inv, id, Data.weapon(weapon.item), missing)
                if by_item[weapon.item].kind ~= "thrown" and Own.keep(inv, id) then
                    kept_count = kept_count + 1
                end
            end
            booked_count = booked_count + count
            if changed + count > 0 or next(missing) ~= nil then
                todo[#todo + 1] = { weapon = weapon, id = id, missing = missing, booked = booked }
            end
        else
            missing_count = missing_count + count_keys(weapon.parts)
        end
    end
    Own.save()

    -- Then each changed gun is drawn once, so the game builds it with its new parts.
    for _, entry in ipairs(todo) do
        local weapon, id, missing = entry.weapon, entry.id, entry.missing
        if held_item(ped) == weapon.item then
            call("WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", ped, UNARMED, true, 0, false, false, 0)
            pause(100)
        end
        if next(entry.booked) ~= nil and take_in_hand(ped, weapon.item) then
            local unseen = {}
            wait_until(0.5, function()
                local object = gun_object(ped)
                unseen = {}
                for slot, part in pairs(entry.booked) do
                    if object == nil or not is_on(object, part) then
                        unseen[slot] = part
                    end
                end
                return next(unseen) == nil
            end)
            for slot, part in pairs(unseen) do -- yours, but the game does not show it: helped for now
                missing[slot] = part
                booked_count = booked_count - 1
            end
        end
        local n = count_keys(missing)
        if n > 0 then
            local added = add_temporary(ped, weapon, id, missing)
            temporary_count = temporary_count + added
            missing_count = missing_count + n - added
            for slot, part in pairs(missing) do
                if temporary[id] == nil or temporary[id].parts[slot] == nil then
                    log(string.format("%s: part %s for slot %s is not on the gun",
                        weapon_name(weapon.item), hex(part), hex(slot)))
                end
            end
        end
    end
    if kept_count > 0 then
        log(plural(kept_count, "gun") .. " made yours to keep")
    end

    set_ammo(ped, inv, ready, ids)

    local hand = loadout.hand
    if hand == nil or not carries(ped, hand) then
        hand = ready[1] ~= nil and ready[1].item or nil
    end
    if hand ~= nil then
        take_in_hand(ped, hand)
    end

    local text = "\"" .. loadout.name .. "\" loaded: " .. plural(#ready, "weapon") .. "."
    if #failed > 0 then
        text = text .. " Not given: " .. table.concat(failed, ", ") .. "."
    end
    if not cleared then
        text = text .. " Some old weapons could not be removed."
    end
    if booked_count > 0 then
        text = text .. " " .. plural(booked_count, "new part") .. " added, yours to keep."
    end
    if temporary_count > 0 then
        text = text .. " " .. plural(temporary_count, "part") .. " fitted for now."
    end
    if missing_count > 0 and not temp_parts then
        text = text .. " " .. plural(missing_count, "custom part")
            .. " left off: turn on Fit Parts I Don't Own in the menu."
    elseif missing_count > 0 then
        text = text .. " " .. plural(missing_count, "part") .. " not fitted: you do not own " .. (missing_count == 1 and "it." or "them.")
    end
    log(text)
    return text
end

---------------------------------------------------------------------------
-- Jobs: long work, spread over frames, one at a time
---------------------------------------------------------------------------

local jobs = {}

local function add_job(fn)
    if #jobs >= 3 then
        return false
    end
    jobs[#jobs + 1] = fn
    return true
end

---------------------------------------------------------------------------
-- Menu
---------------------------------------------------------------------------

local Screen = require("weapon_loadouts_screen")
local Input = require("ui_kit_input")
local UI = nil
local hub, home = nil, nil           -- the IVY page, and the first page of the loadouts
local scene = nil                    -- "guns", "clothes" or nil: which live view is on
local Wardrobe = nil                 -- the clothes, or nil when they could not be started
local screen = nil
local keyboard = nil                 -- the open text field, or nil
local notice = { text = nil, till = 0 }
local save_at = nil                  -- small changes are saved a moment later, together
local typed_until = 0                -- the game's own keys rest until then

-- While the menu is open the game may not react to the buttons and keys: no shooting, no phone, no
-- pause, no map, no camera, no car. The emulator makes P and Esc the Menu
-- button (pause, map), M the View button, V the camera, X the shoulder, G a throw, 0-9 weapon slots.
local MENU_BLOCK = {
    0xE0C80020, 0x02CE8F24, 0x1AB89562, 0x2FA915F5, 0xD7AF56A0, -- weapon slots 1 to 5
    0x9805D715, 0x3D0C19EC, 0x1C559F2E, 0xA14BA1FC, 0x9DA42644, -- 6 to 0
}
for name in string.gmatch([[
    FRONTEND_PAUSE FRONTEND_PAUSE_ALTERNATE FRONTEND_SELECT FRONTEND_MAP GAME_MENU_PAUSE GAME_MENU_MAP
    PAUSE PAUSE_MENU MAP OPEN_MAP SHOW_MAP MAP_POI RADAR RADAR_MODE CYCLE_RADAR_MODE EXPAND_RADAR REVEAL_HUD
    MULTIPLAYER_INFO HUD_SPECIAL PHONE OPEN_PHONE INTERACTION_MENU PLAYER_MENU CHARACTER_WHEEL OPEN_WHEEL_MENU
    NEXT_CAMERA SWITCH_CAMERA SWITCH_SHOULDER LOOK_BEHIND VEH_CIN_CAM VEH_NEXT_CAMERA VEH_LOOK_BEHIND
    QUICK_THROW_AIM DETONATE THROW_GRENADE RELOAD DIVE COVER DUCK JUMP SPRINT ENTER CONTEXT CONTEXT_SECONDARY TALK
    ATTACK ATTACK2 ATTACK_ALTERNATE MELEE_ATTACK MELEE_ATTACK_ALTERNATE MELEE_BLOCK
    SPECIAL_ABILITY SPECIAL_ABILITY_SECONDARY SELECT_WEAPON SELECT_NEXT_WEAPON SELECT_PREV_WEAPON
    HUD_QUICK_SELECT_NEXT_ITEM HUD_QUICK_SELECT_PREV_ITEM MOVE_LEFT_ONLY MOVE_RIGHT_ONLY MOVE_UP_ONLY MOVE_DOWN_ONLY
    PARACHUTE_BRAKE_LEFT PARACHUTE_BRAKE_RIGHT PARACHUTE_DETACH
    VEH_EXIT VEH_HANDBRAKE VEH_HORN VEH_HEADLIGHT VEH_HEADLIGHT_NEXT VEH_RADIO_WHEEL VEH_NEXT_RADIO VEH_PREV_RADIO
    VEH_CAR_ACCELERATE VEH_CAR_BRAKE VEH_BOAT_BRAKE VEH_OAR_DRIVEN_BOAT_ACCELERATE VEH_UNDOCK_FROM_ACCELERATE
    VEH_UNDOCK_FROM_REVERSE VEH_CAR_ATTACK VEH_CAR_AIM VEH_FLY_THROTTLE_DOWN VEH_FLY_YAW_LEFT VEH_FLY_YAW_RIGHT
    VEH_PLANE_THROTTLE_UP VEH_PLANE_THROTTLE_DOWN VEH_PLANE_YAW_LEFT VEH_PLANE_YAW_RIGHT
    VEH_PUSHBIKE_PEDAL VEH_PUSHBIKE_PEDAL_ALT VEH_PUSHBIKE_FRONT_BRAKE VEH_PUSHBIKE_SPRINT VEH_PUSHBIKE_JUMP VEH_PUSHBIKE_BELL
]], "%S+") do
    MENU_BLOCK[#MENU_BLOCK + 1] = vise.joaat("INPUT_" .. name)
end

local info_cache, info_count = {}, 0
local function info_of(item)
    local info = info_cache[item]
    if info == nil then
        if info_count > 16 then
            info_cache, info_count = {}, 0
        end
        info = Data.weapon(item) or false
        info_cache[item], info_count = info, info_count + 1
    end
    return info or nil
end

local function tell(text, seconds)
    notice.text, notice.till = text, clock + (seconds or 5)
    if screen ~= nil and screen.is_open then
        return -- shown on the menu itself
    end
    local ok, shown = false, false
    if UI ~= nil then
        ok, shown = pcall(UI.notify, text, { seconds = seconds or 5 })
    end
    if not ok or not shown then
        log("message: " .. text)
    end
end

-- Saves, and tells `done_text` when it worked. VISE refuses every write for the whole session when
-- it found the save file damaged, so that the file is not lost.
local function store(done_text)
    save_at = nil
    if save_loadouts() then
        if done_text ~= nil then
            tell(done_text)
        end
        return true
    end
    tell("NOT saved: the save file is damaged or full. It works until you close the game. To fix it, close the game"
        .. " and rename scripts\\.data\\weapon_loadouts.json.", 12)
    return false
end

local function store_soon()
    save_at = clock + 0.8
end

local function is_typing()
    return keyboard ~= nil and UI.is_open(keyboard)
end

-- W, A, S, D and Esc also work in the menu, but not while they type a name.
local walk_keys = nil
local function set_walk_keys(on)
    if walk_keys ~= on then
        walk_keys = on
        Input.bind("up", on and { "UP", "W" } or { "UP" })
        Input.bind("down", on and { "DOWN", "S" } or { "DOWN" })
        Input.bind("left", on and { "LEFT", "A" } or { "LEFT" })
        Input.bind("right", on and { "RIGHT", "D" } or { "RIGHT" })
        Input.bind("back", on and { "BACK", "ESCAPE" } or { "BACK" })
    end
end

-- Asks for a name until it is a free, non-empty one. done(name)
-- The kit's name keyboard with other buttons: A only presses the marked key, X deletes, Y is a
-- space and RB is done. Typed letters come first: the emulator turns many keys into buttons too.
local function pad_buttons(kb)
    local Input, Parts = UI.input, UI.parts
    local update, draw, on_done = kb.update, kb.draw, kb.on_done
    kb.update = function(self, dt)
        local space, done = Input.pressed("extra"), Input.pressed("tab_right")
        Input.consume("extra")
        Input.consume("tab_right")
        local stay = update(self, dt)
        if stay and self.quiet <= 0 then -- quiet: a real key was pressed a moment ago
            if space then
                self:type(" ")
            elseif done then
                on_done(self.value)
                return false
            end
        end
        return stay
    end
    kb.draw = function(self, on_top)
        draw(self, false)
        if on_top then
            Parts.hints({ { "accept", "Type" }, { "alt", "Delete" }, { "extra", "Space" }, { "tab_right", "Done" }, { "back", "Cancel" } })
        end
    end
    return kb
end

-- list: the entries whose names are taken, the loadouts when nil.
local function ask_name(title, value, except, done, list)
    local function is_taken(name)
        for _, entry in ipairs(list or loadouts) do
            if entry ~= except and string.lower(entry.name) == string.lower(name) then
                return true
            end
        end
        return false
    end
    set_walk_keys(false)
    keyboard = pad_buttons(UI.keyboard({
        title = title,
        value = value or "",
        max = MAX_NAME,
        on_done = function(text)
            local name = clean_name(text)
            if name == nil then
                ask_name("Type a name first", "", except, done, list)
            elseif is_taken(name) then
                ask_name("That name is taken", name, except, done, list)
            else
                done(name)
            end
        end,
    }))
    UI.focus(keyboard)
end

-- For a search: any words, nothing typed closes it.
local function ask_text(title, value, done)
    set_walk_keys(false)
    keyboard = pad_buttons(UI.keyboard({
        title = title,
        value = value,
        max = MAX_NAME,
        on_done = function(text)
            local words = clean_name(text)
            if words ~= nil then
                done(words)
            end
        end,
    }))
    UI.focus(keyboard)
end

---------------------------------------------------------------------------
-- What the 3D preview shows
---------------------------------------------------------------------------

local shown = { item = nil, parts = {}, note = nil, at = 0, count = 0 }
local show_at = nil -- a new gun is asked for a moment after the highlight stops on it

local function preview(item, parts, kind, note)
    local new_gun = shown.item ~= item
    shown.item, shown.parts, shown.note = item, parts or {}, note
    View.focus(kind)
    if item == nil then
        show_at = nil
    elseif new_gun then
        show_at = clock + 0.14
    elseif show_at == nil then
        local info = info_of(item)
        View.show(item, shown.parts, info and info.slots)
    end
end

local function preview_tick(dt)
    View.panel, View.center = Screen.share(screen.column), Screen.center(screen.column)
    if scene ~= "guns" then
        show_at = nil
    end
    if show_at ~= nil and clock >= show_at then
        show_at = nil
        local info = info_of(shown.item)
        View.show(shown.item, shown.parts, info and info.slots)
    end
    local pad = vise.input.pad_axis
    local down = vise.input.is_down
    local turn = pad("RX") + (down("L") and 1 or 0) - (down("J") and 1 or 0)
    local lean = -pad("RY") + (down("K") and 1 or 0) - (down("I") and 1 or 0)
    local closer = pad("RT") - pad("LT") + (down("PAGEUP") and 1 or 0) - (down("PAGEDOWN") and 1 or 0)
    if scene == "guns" then
        View.input(math.clamp(turn, -1, 1), math.clamp(lean, -1, 1), math.clamp(closer, -1, 1), dt)
    elseif scene == "clothes" then
        Wardrobe.input(math.clamp(turn, -1, 1), math.clamp(-lean, -1, 1), math.clamp(closer, -1, 1), dt)
    end
end

local function screen_info()
    if scene == "clothes" then
        local info = Wardrobe.info()
        if notice.text ~= nil and clock < notice.till then
            info.note = notice.text
        end
        return info
    end
    if notice.text ~= nil and clock < notice.till then
        return { title = shown.item and weapon_name(shown.item) or nil, note = notice.text, count = shown.count, at = shown.at }
    end
    if shown.item == nil then
        return nil
    end
    local note, state = shown.note, View.state()
    if state == "loading" or show_at ~= nil then
        note = "Loading ..."
    elseif state == "failed" then
        note = "The game cannot show this one"
    elseif View.message ~= nil then
        note = View.message
    end
    return { title = weapon_name(shown.item), note = note, count = shown.count, at = shown.at }
end

---------------------------------------------------------------------------
-- Parts, finishes and colours
---------------------------------------------------------------------------

-- The standard part of a slot, or nil when it comes empty.
local function standard_of(slot)
    for _, option in ipairs(slot.options) do
        if option.default then
            return option
        end
    end
    return nil
end

local function option_of(slot, item)
    for _, option in ipairs(slot.options) do
        if option.item == item then
            return option
        end
    end
    return nil
end

-- What a slot can hold, "as it comes" first.
local function choices(slot)
    local standard = standard_of(slot)
    local list = { { item = nil, name = standard and standard.name or (slot.finish and "Original" or "None") } }
    for _, option in ipairs(slot.options) do
        if option ~= standard then
            list[#list + 1] = option
        end
    end
    return list
end

-- The wraps of a slot by group: { { name, list = { option ... } } ... }.
local wrap_groups = {}
local function groups_of(slot)
    if wrap_groups[slot] ~= nil then
        return wrap_groups[slot]
    end
    local group_of, groups, by_name = {}, {}, {}
    for _, entry in ipairs(Data.WRAP_GROUPS) do
        for name in string.gmatch(entry[2], "[^|]+") do
            group_of[name] = entry[1]
        end
        by_name[entry[1]] = { name = entry[1], list = {} }
        groups[#groups + 1] = by_name[entry[1]]
    end
    local other = { name = "Other", list = {} }
    for _, option in ipairs(slot.options) do
        local group = by_name[group_of[option.plain or option.name] or ""] or other
        group.list[#group.list + 1] = option
    end
    groups[#groups + 1] = other
    for i = #groups, 1, -1 do
        if #groups[i].list == 0 then
            table.remove(groups, i)
        end
    end
    wrap_groups[slot] = groups
    return groups
end

-- Where a wrap is: its group and its place in it.
local function find_wrap(groups, item)
    for g, group in ipairs(groups) do
        for i, option in ipairs(group.list) do
            if option.item == item then
                return g, i
            end
        end
    end
    return nil, nil
end

local last_group = 1                 -- the group of wraps looked at last

local function region_of(info, slot)
    for _, region in ipairs(info.regions) do
        if region.color == slot or region.finish == slot then
            return region
        end
    end
    return nil
end

-- A colour needs paint under it, so picking one on bare metal also adds a matte coat.
local function paint_of(region)
    for _, name in ipairs({ "Coatrez Matte", "Polymer Dye", "Coatrez Gloss" }) do
        for _, option in ipairs(region.finish.options) do
            if (option.plain or option.name) == name then
                return option.item
            end
        end
    end
    return nil
end

local function set_part(info, parts, slot, item)
    local standard = standard_of(slot)
    if standard ~= nil and standard.item == item then
        item = nil
    end
    parts[slot.slot] = item
    local region = slot.finish and region_of(info, slot) or nil
    if region ~= nil and region.color ~= nil then
        if slot == region.color and item ~= nil and parts[region.finish.slot] == nil then
            parts[region.finish.slot] = paint_of(region)
        elseif slot == region.finish and item == nil then
            parts[region.color.slot] = nil
        end
    elseif info.wrap ~= nil and info.coverage ~= nil and slot == info.wrap and item == nil then
        parts[info.coverage.slot] = nil
    end
end

local function swatch_of(slot, item, is_color)
    local option = item ~= nil and option_of(slot, item) or nil
    if option == nil then
        return nil
    end
    local name = option.plain or option.name
    return is_color and Data.COLORS[name] or not is_color and Data.FINISHES[name] or nil
end

local function name_in(slot, item)
    if item == nil then
        return choices(slot)[1].name
    end
    local option = option_of(slot, item)
    return option ~= nil and option.name or part_name(nil, item)
end

local function count_changes(weapon)
    local info, n = info_of(weapon.item), 0
    if info == nil then
        return 0
    end
    for _, slot in ipairs(info.slots) do
        local item = weapon.parts[slot.slot]
        local standard = standard_of(slot)
        if item ~= nil and not (standard ~= nil and standard.item == item) then
            n = n + 1
        end
    end
    return n
end

local function changes_text(weapon)
    local n = count_changes(weapon)
    return n > 0 and plural(n, "change") or "Standard"
end

---------------------------------------------------------------------------
-- Pages
---------------------------------------------------------------------------

-- The controller shortcut. The kit keeps this very table, so a change counts at once.
local menu_pad, pad_at = {}, 1
local function pick_pad(at)
    pad_at = at
    table.clear(menu_pad)
    for i, name in ipairs(MENU_PADS[at]) do
        menu_pad[i] = name
    end
end

local PAD_WORDS = { DPAD_UP = "Up", DPAD_DOWN = "Down", DPAD_LEFT = "Left", DPAD_RIGHT = "Right" }
local function pad_name()
    local words = {}
    for i, name in ipairs(menu_pad) do
        words[i] = PAD_WORDS[name] or name
    end
    return table.concat(words, " + ")
end

local vise_menu_at = -math.huge      -- when VISE's own menu was last seen open

-- Starts one of the live views and stops the other.
local function set_scene(name)
    if scene == name then
        return
    end
    if scene == "guns" then
        View.close()
        shown.item, show_at = nil, nil
    elseif scene == "clothes" then
        Wardrobe.close()
    end
    scene = name
    if name == "guns" then
        View.aspect, View.panel = Screen.layout()
        View.open()
        shown.item = nil
    end
end

local function open_guns(dir)
    set_scene("guns")
    -- Always start on a loadout, the last one looked at, so a gun is on the screen at once.
    if type(home.last) ~= "table" then
        home.last = nil
    end
    screen:go(home, dir)
    if catalog == nil then
        add_job(ensure_catalog)
    end
end

local function open_clothes(dir)
    set_scene("clothes")
    Wardrobe.open(dir)
end

local gun_at = {} -- loadout -> which of its guns is shown

local function show_loadout(loadout, dir)
    local n = #loadout.weapons
    shown.count, shown.at = n, 0
    if n == 0 then
        preview(nil)
        return
    end
    local i = math.clamp(gun_at[loadout] or 1, 1, n)
    if dir ~= nil then
        i = (i - 1 + dir) % n + 1
    end
    gun_at[loadout], shown.at = i, i
    preview(loadout.weapons[i].item, loadout.weapons[i].parts, nil, changes_text(loadout.weapons[i]))
end

local function is_full()
    if #loadouts >= MAX_LOADOUTS then
        tell("All " .. MAX_LOADOUTS .. " loadouts are used. Delete or overwrite one first.")
        return true
    end
    return false
end

local function start_load(loadout)
    UI.close_all()
    if not add_job(function()
        tell(load_loadout(loadout), 8)
    end) then
        tell("Still busy with the last request.")
    end
end

-- Reads your gear first, so it is saved exactly as it was when you pressed the button.
local function take_snapshot(done)
    if not add_job(function()
        local shot, problem = snapshot()
        if shot == nil then
            tell(problem)
            return
        end
        if shot.unread > 0 then
            tell("The parts of " .. plural(shot.unread, "weapon") .. " could not be read. The rest is complete.", 8)
        end
        done(shot)
    end) then
        tell("Still busy with the last request.")
    end
end

-- A yes / no question on the list itself, so the gun stays in view.
local function ask(from, title, note, yes, done, no)
    screen:go({
        title = title, note = note,
        rows = function()
            return {
                { id = "no", label = no or "Keep It", accept = function() screen:go(from, -1) end },
                { id = "yes", label = yes, accept = done },
            }
        end,
        on_back = function() screen:go(from, -1) end,
    }, 1)
end

-- Every wrap, one group at a time, with the groups in a column of their own.
local function open_wraps(from, weapon, slot)
    local info, groups = info_of(weapon.item), groups_of(slot)
    local now = weapon.parts[slot.slot]
    local names, counts = {}, {}
    for i, group in ipairs(groups) do
        names[i], counts[i] = group.name, #group.list
    end
    local at = find_wrap(groups, now) or math.min(last_group, #groups)
    local page
    page = {
        title = "Wraps", note = weapon_name(weapon.item), keep = now ~= nil and hex(now) or nil,
        strip = { names = names, counts = counts, at = at },
        hints = { { "tab_right", "Category" }, { "accept", "Choose" }, { "alt", "Remove Wrap" }, { "back", "Undo" } },
        rows = function(self)
            local rows = {}
            for i, option in ipairs(groups[self.strip.at].list) do
                rows[i] = {
                    id = hex(option.item), label = option.name, item = option.item, mark = option.item == now,
                    place = i .. " of " .. #groups[self.strip.at].list,
                    accept = function()
                        set_part(info, weapon.parts, slot, option.item)
                        store()
                        screen:go(from, -1)
                    end,
                }
            end
            return rows
        end,
        on_tab = function(self, dir)
            self.strip.at = (self.strip.at - 1 + dir) % #names + 1
            last_group = self.strip.at
            self.last = nil
            screen:go(self, dir)
        end,
        on_hover = function(_, row)
            if row ~= nil then
                local parts = table.clone(weapon.parts)
                set_part(info, parts, slot, row.item)
                preview(weapon.item, parts, nil, row.label .. ", " .. row.place)
            end
        end,
        on_alt = function()
            set_part(info, weapon.parts, slot, nil)
            store()
            screen:go(from, -1)
        end,
        on_back = function() screen:go(from, -1) end,
    }
    last_group = at
    screen:go(page, 1)
end

-- Every choice of one slot. The gun changes as the highlight moves; Back puts it as it was.
local function open_choices(from, weapon, slot, title, kind, is_color)
    local info = info_of(weapon.item)
    local now = weapon.parts[slot.slot]
    local standard = standard_of(slot)
    if standard ~= nil and standard.item == now then
        now = nil
    end
    local page = {
        title = title, note = weapon_name(weapon.item), keep = now ~= nil and hex(now) or "none",
        hints = { { "accept", "Choose" }, { "back", "Undo" } },
        rows = function()
            local rows = {}
            local known = now == nil
            local function add(option)
                known = known or option.item == now
                rows[#rows + 1] = {
                    id = option.item ~= nil and hex(option.item) or "none", label = option.name, item = option.item,
                    mark = option.item == now, swatch = swatch_of(slot, option.item, is_color),
                    accept = function()
                        set_part(info, weapon.parts, slot, option.item)
                        store()
                        screen:go(from, -1)
                    end,
                }
            end
            local list = choices(slot)
            add(list[1])
            if now ~= nil and option_of(slot, now) == nil then
                add({ item = now, name = part_name(nil, now) })
            end
            for i = 2, #list do
                add(list[i])
            end
            return rows
        end,
        on_hover = function(_, row)
            if row ~= nil then
                local parts = table.clone(weapon.parts)
                set_part(info, parts, slot, row.item)
                preview(weapon.item, parts, kind, row.label)
            end
        end,
        on_back = function() screen:go(from, -1) end,
    }
    screen:go(page, 1)
end

-- One gun: parts, colours and wraps in tabs. Left and right change a row at once.
local function open_workbench(from, loadout, weapon)
    local info = info_of(weapon.item)
    local page = nil
    local names, builders = {}, {}

    local function row(slot, label, kind, is_color, title)
        local item = weapon.parts[slot.slot]
        return {
            id = hex(slot.slot), label = label, value = name_in(slot, item), swatch = swatch_of(slot, item, is_color), kind = kind,
            side = function(_, dir)
                local list, at = choices(slot), 1
                for i, option in ipairs(list) do
                    if option.item == weapon.parts[slot.slot] then
                        at = i
                    end
                end
                set_part(info, weapon.parts, slot, list[(at - 1 + dir) % #list + 1].item)
                store_soon()
                page.dirty = true
                preview(weapon.item, weapon.parts, kind, name_in(slot, weapon.parts[slot.slot]))
            end,
            accept = function()
                open_choices(page, weapon, slot, title or label, kind, is_color)
            end,
        }
    end

    if info ~= nil and #info.attachments > 0 then
        names[#names + 1] = "Parts"
        builders[#builders + 1] = function(rows)
            for _, slot in ipairs(info.attachments) do
                rows[#rows + 1] = row(slot, slot.kind, slot.kind, false)
            end
        end
    end
    if info ~= nil and #info.regions > 0 then
        names[#names + 1] = "Colors"
        builders[#builders + 1] = function(rows)
            for _, region in ipairs(info.regions) do
                rows[#rows + 1] = { header = true, label = region.name }
                if region.color ~= nil then
                    rows[#rows + 1] = row(region.color, "Color", nil, true, region.name .. " Color")
                end
                rows[#rows + 1] = row(region.finish, "Finish", nil, false, region.name .. " Finish")
            end
        end
    end
    if info ~= nil and info.wrap ~= nil then
        names[#names + 1] = "Wraps"
        builders[#builders + 1] = function(rows)
            local groups = groups_of(info.wrap)
            local g, i = find_wrap(groups, weapon.parts[info.wrap.slot])
            last_group = math.min(g or last_group, #groups)
            local group = groups[last_group]
            local function wear(which, place)
                last_group = which
                local option = groups[which].list[place]
                set_part(info, weapon.parts, info.wrap, option.item)
                store_soon()
                page.dirty = true
                preview(weapon.item, weapon.parts, nil, option.name .. ", " .. place .. " of " .. #groups[which].list)
            end
            local function all()
                open_wraps(page, weapon, info.wrap)
            end
            rows[#rows + 1] = { id = "group", label = "Category", value = group.name, accept = all, side = function(_, dir)
                wear((last_group - 1 + dir) % #groups + 1, 1)
            end }
            rows[#rows + 1] = { id = "wrap", label = "Wrap", value = name_in(info.wrap, weapon.parts[info.wrap.slot]), accept = all,
                side = function(_, dir)
                    wear(last_group, i ~= nil and (i - 1 + dir) % #group.list + 1 or dir > 0 and 1 or #group.list)
                end }
            if info.coverage ~= nil and weapon.parts[info.wrap.slot] ~= nil then
                local cover = row(info.coverage, "Covers", nil, false)
                if weapon.parts[info.coverage.slot] == nil then
                    cover.value = "Body Only"
                end
                rows[#rows + 1] = cover
            end
        end
    end

    local hints = { { "tab_right", "Tab" }, { "accept", "All" }, { "extra", "Standard" }, { "btn_rs", "Turn" }, { "back", "Done" } }
    local wrap_hints = { { "tab_right", "Tab" }, { "accept", "All" }, { "alt", "Remove Wrap" }, { "extra", "Standard" }, { "back", "Done" } }
    page = {
        title = weapon_name(weapon.item), note = loadout.name, tabs = #names > 1 and names or nil, tab = 1, hints = hints,
        rows = function(self)
            local rows = {}
            self.hints = names[self.tab] == "Wraps" and wrap_hints or hints
            if builders[self.tab] ~= nil then
                builders[self.tab](rows)
            else
                rows[1] = { id = "none", label = "Nothing to change on this one", dim = true }
            end
            return rows
        end,
        on_tab = function(self, dir)
            if #names > 1 then
                self.tab = (self.tab - 1 + dir) % #names + 1
                screen:go(self, dir)
            end
        end,
        on_hover = function(_, picked)
            shown.count = 0
            preview(weapon.item, weapon.parts, picked and picked.kind, changes_text(weapon))
        end,
        on_alt = function(self)
            if names[self.tab] == "Wraps" and weapon.parts[info.wrap.slot] ~= nil then
                set_part(info, weapon.parts, info.wrap, nil)
                store_soon()
                self.dirty = true
                preview(weapon.item, weapon.parts, nil, "Wrap removed")
            end
        end,
        on_extra = function(self)
            weapon.parts = {}
            store_soon()
            self.dirty = true
            preview(weapon.item, weapon.parts, nil, "Back to standard")
        end,
        on_back = function() screen:go(from, -1) end,
    }
    screen:go(page, 1)
end

local function open_add(from, loadout)
    if catalog == nil then
        tell("Still reading the weapon list. Try again in a moment.")
        return
    end
    local groups, names, counts = {}, {}, {}
    for _, entry in ipairs(catalog) do
        if groups[entry.category] == nil then
            groups[entry.category] = {}
        end
        table.insert(groups[entry.category], entry)
    end
    for _, category in ipairs(CATEGORIES) do
        if groups[category] ~= nil then
            names[#names + 1] = category
            counts[#counts + 1] = #groups[category]
        end
    end
    local function find(item)
        for _, weapon in ipairs(loadout.weapons) do
            if weapon.item == item then
                return weapon
            end
        end
        return nil
    end
    local page
    page = {
        title = "Add Weapon", note = loadout.name, strip = { names = names, counts = counts, at = 1 },
        hints = { { "tab_right", "Category" }, { "accept", "Add" }, { "btn_rs", "Turn" }, { "back", "Back" } },
        rows = function(self)
            local rows = {}
            for _, entry in ipairs(groups[names[self.strip.at]]) do
                rows[#rows + 1] = {
                    id = hex(entry.item), label = entry.name, entry = entry, mark = find(entry.item) ~= nil,
                    accept = function()
                        local weapon = find(entry.item)
                        if weapon == nil then
                            local same = 0
                            for _, other in ipairs(loadout.weapons) do
                                if by_item[other.item] ~= nil and by_item[other.item].kind == entry.kind then
                                    same = same + 1
                                end
                            end
                            local limit = LIMITS[entry.kind]
                            if limit ~= nil and same >= limit then
                                local what = entry.kind == "long" and "long gun" or entry.kind == "hand" and "handgun" or "melee weapon"
                                tell("You can only carry " .. plural(limit, what) .. ". Remove one from the loadout first.")
                                return
                            end
                            weapon = { item = entry.item, parts = {} }
                            loadout.weapons[#loadout.weapons + 1] = weapon
                            store()
                        end
                        from.keep = hex(entry.item)
                        open_workbench(from, loadout, weapon)
                    end,
                }
            end
            return rows
        end,
        on_tab = function(self, dir)
            self.strip.at = (self.strip.at - 1 + dir) % #names + 1
            self.last = nil
            screen:go(self, dir)
        end,
        on_hover = function(_, picked)
            if picked ~= nil then
                local weapon = find(picked.entry.item)
                shown.count = 0
                preview(picked.entry.item, weapon and weapon.parts or {}, nil, picked.entry.category)
            end
        end,
        on_back = function() screen:go(from, -1) end,
    }
    screen:go(page, 1)
end

local function open_editor(from, loadout)
    local page
    page = {
        title = loadout.name, note = "Pick a weapon to customize it",
        hints = { { "accept", "Customize" }, { "alt", "Remove" }, { "back", "Done" } },
        rows = function()
            local rows = {}
            for _, weapon in ipairs(loadout.weapons) do
                rows[#rows + 1] = {
                    id = hex(weapon.item), label = weapon_name(weapon.item), value = changes_text(weapon), weapon = weapon,
                    accept = function() open_workbench(page, loadout, weapon) end,
                }
            end
            rows[#rows + 1] = { id = "add", label = "Add Weapon", accept = function() open_add(page, loadout) end }
            return rows
        end,
        on_hover = function(_, picked)
            for i, weapon in ipairs(loadout.weapons) do
                if picked ~= nil and picked.weapon == weapon then
                    gun_at[loadout] = i
                    show_loadout(loadout)
                end
            end
        end,
        on_alt = function(self, picked)
            if picked == nil or picked.weapon == nil then
                return
            end
            for i, weapon in ipairs(loadout.weapons) do
                if weapon == picked.weapon then
                    table.remove(loadout.weapons, i)
                    break
                end
            end
            if loadout.hand == picked.weapon.item then
                loadout.hand = nil
            end
            store("Removed " .. weapon_name(picked.weapon.item) .. " from the loadout.")
            screen:refresh()
            screen:hover()
        end,
        on_back = function()
            home.keep = loadout
            screen:go(from, -1)
        end,
    }
    screen:go(page, 1)
end

local function open_options(loadout)
    local page
    local function back()
        home.keep = loadout
        screen:go(home, -1)
    end
    page = {
        title = loadout.name, note = plural(#loadout.weapons, "weapon"),
        rows = function()
            return {
                { id = "load", label = "Load", accept = function() start_load(loadout) end },
                { id = "edit", label = "Customize", accept = function() open_editor(page, loadout) end },
                { id = "over", label = "Overwrite With Current Gear", accept = function()
                    ask(page, "Overwrite?", loadout.name .. " will be replaced by what you carry", "Overwrite", function()
                        take_snapshot(function(shot)
                            loadout.weapons, loadout.hand = shot.weapons, shot.hand
                            gun_at[loadout] = 1
                            store("\"" .. loadout.name .. "\" now has " .. plural(#shot.weapons, "weapon") .. ".")
                        end)
                        back()
                    end)
                end },
                { id = "name", label = "Rename", accept = function()
                    ask_name("Rename loadout", loadout.name, loadout, function(name)
                        loadout.name, page.title = name, name
                        store()
                    end)
                end },
                { id = "copy", label = "Duplicate", accept = function()
                    if is_full() then
                        return
                    end
                    local copy = { name = free_name(string.sub(loadout.name, 1, MAX_NAME - 5) .. " Copy"), weapons = {}, hand = loadout.hand }
                    for i, weapon in ipairs(loadout.weapons) do
                        copy.weapons[i] = table.clone(weapon)
                        copy.weapons[i].parts = table.clone(weapon.parts)
                    end
                    loadouts[#loadouts + 1] = copy
                    store("Copied to \"" .. copy.name .. "\".")
                    home.keep = copy
                    screen:go(home, -1)
                end },
                { id = "delete", label = "Delete", accept = function()
                    ask(page, "Delete?", loadout.name .. " will be gone for good", "Delete", function()
                        for i, entry in ipairs(loadouts) do
                            if entry == loadout then
                                table.remove(loadouts, i)
                                break
                            end
                        end
                        store("Deleted \"" .. loadout.name .. "\".")
                        home.keep = loadouts[1] or "save"
                        screen:go(home, -1)
                    end)
                end },
            }
        end,
        on_hover = function() show_loadout(loadout) end,
        on_back = back,
    }
    screen:go(page, 1)
end

local function save_current()
    if is_full() then
        return
    end
    take_snapshot(function(shot)
        if not screen.is_open then
            screen:open()
            open_guns(0)
        end
        ask_name("Name this loadout", free_name("Loadout " .. (#loadouts + 1)), nil, function(name)
            local loadout = { name = name, weapons = shot.weapons, hand = shot.hand }
            loadouts[#loadouts + 1] = loadout
            store("Saved \"" .. name .. "\" with " .. plural(#shot.weapons, "weapon") .. ".")
            home.keep, home.dirty = loadout, true
            screen:go(home, 0)
        end)
    end)
end

home = {
    title = "Loadouts", note = "Left and right look at each gun",
    hints = { { "accept", "Load" }, { "alt", "Options" }, { "btn_rs", "Turn" }, { "back", "Back" } },
    rows = function()
        local rows = {}
        for _, loadout in ipairs(loadouts) do
            rows[#rows + 1] = {
                id = loadout, label = loadout.name, value = plural(#loadout.weapons, "weapon"), loadout = loadout,
                accept = function() start_load(loadout) end,
                side = #loadout.weapons > 1 and function(_, dir) show_loadout(loadout, dir) end or nil,
            }
        end
        rows[#rows + 1] = { header = true, label = #loadouts .. " of " .. MAX_LOADOUTS .. " used" }
        rows[#rows + 1] = { id = "save", label = "Save Current Gear", accept = save_current }
        rows[#rows + 1] = { id = "new", label = "Build New Loadout", accept = function()
            if is_full() then
                return
            end
            ask_name("Name the new loadout", free_name("Loadout " .. (#loadouts + 1)), nil, function(name)
                local loadout = { name = name, weapons = {} }
                loadouts[#loadouts + 1] = loadout
                store()
                open_editor(home, loadout)
            end)
        end }
        rows[#rows + 1] = { header = true, label = "Settings" }
        local function toggle()
            temp_parts = not temp_parts
            temp_proven = false
            if temp_parts then -- not "and nil or": that always gives the last one
                pcall(vise.storage.set, "temp_parts", nil)
            else
                pcall(vise.storage.set, "temp_parts", "off")
            end
            if not temp_parts then
                temporary = {}
            end
            home.dirty = true
        end
        rows[#rows + 1] = { id = "temp", label = "Fit Parts I Don't Own", value = temp_parts and "On" or "Off", accept = function()
            if not temp_parts then
                toggle()
                tell("Parts are on. Load your loadout again to put them on.", 6)
                return
            end
            -- One wrong press must not strip every loadout of its parts and colours.
            ask(home, "Turn Parts Off?", "Loadouts would load without their colors and parts", "Turn Off", function()
                toggle()
                screen:go(home, -1)
            end)
        end }
        local function change_backdrop(_, dir)
            View.backdrop = (View.backdrop - 1 + (dir or 1)) % #View.BACKDROPS + 1
            pcall(vise.storage.set, "background", View.backdrop)
            home.dirty = true
        end
        rows[#rows + 1] = { id = "backdrop", label = "Background", value = View.BACKDROPS[View.backdrop].name,
            accept = function() change_backdrop(nil, 1) end, side = change_backdrop }
        return rows
    end,
    on_back = function()
        set_scene(nil)
        hub.keep = "guns"
        screen:go(hub, -1)
    end,
    on_hover = function(_, picked)
        if picked ~= nil and picked.loadout ~= nil then
            show_loadout(picked.loadout)
        end
    end,
    on_alt = function(_, picked)
        if picked ~= nil and picked.loadout ~= nil then
            open_options(picked.loadout)
        end
    end,
}

-- Other mods with a page here, such as Gunpoint Orders and Melee Moves. Each keeps its settings
-- itself and offers "<mod>.title", "<mod>.rows" and "<mod>.change"; a new one shows up by itself.
local mods = { pages = {} }

function mods.ask(name, ...)
    local ok, a, b, c = pcall(vise.exports.call, name, ...)
    if not ok then
        log(name .. ": " .. tostring(a))
        return nil
    end
    return a, b, c
end

function mods.page(id, title, note)
    local page = mods.pages[id] or { hints = { { "accept", "Choose" }, { "back", "Back" } } }
    mods.pages[id] = page
    page.title, page.note = title, note
    function page.rows()
        local rows = mods.ask(id .. ".rows")
        if type(rows) ~= "table" then
            return { { id = "none", label = "Not available", dim = true } }
        end
        for _, row in ipairs(rows) do
            if not row.header and not row.info then
                local row_id, close = row.id, row.close
                local function change(dir, around)
                    if close then
                        screen:close()
                    end
                    mods.ask(id .. ".change", row_id, dir, around)
                    page.dirty = true
                end
                row.accept = function() change(1, true) end
                if not row.once then
                    row.side = function(_, dir) change(dir, false) end
                end
            end
        end
        return rows
    end
    function page.on_back()
        hub.keep = id
        screen:go(hub, -1)
    end
    return page
end

-- Their rows on the first page.
function mods.add(rows)
    local ok, names = pcall(vise.exports.list)
    for _, name in ipairs(ok and names or {}) do
        local id = string.match(name, "^(.+)%.title$")
        if id ~= nil and vise.exports.has(id .. ".rows") and vise.exports.has(id .. ".change") then
            local title, note, state = mods.ask(name)
            if type(title) == "string" then
                rows[#rows + 1] = { id = id, label = title, value = state,
                    accept = function() screen:go(mods.page(id, title, note), 1) end }
            end
        end
    end
end

-- The page the shortcut opens.
hub = {
    title = "IVY", note = "Pick a menu",
    hints = { { "accept", "Open" }, { "back", "Close" } },
    rows = function()
        local rows = {
            { id = "guns", label = "Weapon Loadouts", value = #loadouts .. " saved", accept = function() open_guns(1) end },
            { id = "clothes", label = "Clothes", value = Wardrobe ~= nil and #Wardrobe.outfits .. " saved" or "Not available", dim = Wardrobe == nil,
                accept = function()
                    if Wardrobe ~= nil then
                        open_clothes(1)
                    else
                        tell("The clothes could not be started. See vise.log.")
                    end
                end },
        }
        mods.add(rows)
        rows[#rows + 1] = { header = true, label = "Settings" }
        local function change_pad(_, dir)
            pick_pad((pad_at - 1 + (dir or 1)) % #MENU_PADS + 1)
            pcall(vise.storage.set, "shortcut", pad_at)
            hub.dirty = true
        end
        rows[#rows + 1] = { id = "pad", label = "Controller Shortcut", value = pad_name(), accept = function() change_pad(nil, 1) end,
            side = change_pad }
        if View.aspect > 1.9 then
            local function widen()
                Screen.wide = not Screen.wide
                pcall(vise.storage.set, "full_width", Screen.wide)
                View.aspect, View.panel = Screen.layout()
                hub.dirty = true
            end
            rows[#rows + 1] = { id = "wide", label = "Ultrawide Layout", value = Screen.wide and "Full Width" or "Centered",
                accept = widen, side = widen }
        end
        return rows
    end,
}

local function build_menu()
    local kit = require("ui_kit")
    local ok, wide = pcall(vise.storage.get, "full_width")
    Screen.wide = not (ok and wide == false)
    screen = Screen.new(kit)
    screen.info = screen_info
    screen.on_input = preview_tick
    screen.on_opened = function()
        View.aspect, View.panel = Screen.layout()
        set_walk_keys(true)
        if screen.page == home then
            local last = screen:row()
            home.last = last and last.id
        end
        screen.page = nil
        screen:go(hub, 0)
        if temp_crashed then
            temp_crashed = false
            tell("Parts you don't own are off: the game closed while they were tried.", 8)
        end
    end
    screen.on_closed = function()
        set_scene(nil)
        set_walk_keys(false)
        if save_at ~= nil then
            store()
        end
    end
    local known, look = pcall(vise.storage.get, "background")
    View.backdrop = known and type(look) == "number" and View.BACKDROPS[look] ~= nil and look or 1
    local got, at = pcall(vise.storage.get, "shortcut")
    pick_pad(got and type(at) == "number" and MENU_PADS[at] ~= nil and at or 1)
    kit.mods_pad = nil -- no controller buttons for the Mods list: LB + RB belongs to the weapon wheel
    kit.register("IVY", screen, { desc = "Weapon loadouts and clothes." })
    kit.open_with(function()
        if is_typing() then
            return -- a name is being typed
        elseif kit.busy() then
            kit.close_all()
        else
            screen:open()
        end
    end, { key = MENU_KEY, pad = menu_pad })
    UI = kit
end

---------------------------------------------------------------------------
-- Start
---------------------------------------------------------------------------

read_loadouts()
read_temp_setting()
Own.start({ read = read_record, children = read_children, wait_until = wait_until })

local clothes_ok, clothes_problem = pcall(function()
    local made = require("wardrobe_pages")({
        screen = function() return screen end,
        tell = tell, ask = ask, ask_name = ask_name, ask_text = ask_text, clean_name = clean_name,
        leave = function()
            set_scene(nil)
            hub.keep = "clothes"
            screen:go(hub, -1)
        end,
    })
    made.read_file()
    Wardrobe = made
end)
if not clothes_ok then
    log("no clothes: " .. tostring(clothes_problem))
end

-- On an ultrawide screen the menu is drawn here (see lib/weapon_loadouts_screen.luau). Closed, it returns at once.
pcall(vise.ui.on_hud, function()
    Screen.paint()
end)

-- A page in VISE's own menu, as a second way in: Extensions & Custom Menus > IVY.
local Bridge = nil
local open_wanted = false
local listed, last_click, next_poll = nil, nil, 0

pcall(vise.ui.on_menu, function()
    vise_menu_at = vise.perf.now_ms() -- called only while VISE's menu is open
end)

local function list_in_vise()
    local names, looks = {}, {}
    for i, loadout in ipairs(loadouts) do
        names[i] = loadout.name
    end
    for i, outfit in ipairs(Wardrobe ~= nil and Wardrobe.outfits or {}) do
        looks[i] = outfit.name
    end
    local now = table.concat(names, "\n") .. "\1" .. table.concat(looks, "\n")
    if now == listed then
        return
    end
    listed = now
    local items = { { id = "open", type = "action", label = "Open IVY",
        description = "Weapon loadouts and clothes. Opens as soon as this menu is closed." } }
    for i, name in ipairs(names) do
        items[i + 1] = { id = "load_" .. i, type = "action", label = "Load: " .. name, description = "Swap your weapons for this loadout." }
    end
    for i, name in ipairs(looks) do
        items[#items + 1] = { id = "wear_" .. i, type = "action", label = "Wear: " .. name, description = "Put this outfit on." }
    end
    vise.menu.sync(Bridge.encode_json({ menus = { { id = "weapon_loadouts", title = "IVY",
        description = "Your weapon loadouts and outfits.", items = items } } }))
end

local function start_vise_page()
    Bridge = require("menu_bridge")
    last_click = vise.menu.poll_cmd() -- an old click must not count again
    list_in_vise()
end

local function vise_page_tick()
    if clock >= next_poll then
        next_poll = clock + 0.15
        list_in_vise()
        local raw = vise.menu.poll_cmd()
        if type(raw) == "string" and raw ~= "" and raw ~= last_click then
            last_click = raw
            local click = Bridge.parse_command(raw)
            if click ~= nil and click.menu_id == "weapon_loadouts" then
                local at = tonumber(string.match(click.item_id, "^load_(%d+)$"))
                local look = tonumber(string.match(click.item_id, "^wear_(%d+)$"))
                if click.item_id == "open" then
                    open_wanted = true
                elseif at ~= nil and loadouts[at] ~= nil and #jobs == 0 then
                    start_load(loadouts[at])
                elseif look ~= nil and Wardrobe ~= nil and Wardrobe.outfits[look] ~= nil then
                    Wardrobe.wear_now(Wardrobe.outfits[look])
                end
            end
        end
    end
end

-- Only one of the two menus is open at a time.
local function menus_tick()
    local now = vise.perf.now_ms()
    local theirs = now - vise_menu_at < 250
    if theirs then
        if screen.is_open and not is_typing() then
            UI.close_all()
        end
    elseif open_wanted then
        open_wanted = false
        if not UI.busy() then
            screen:open()
        end
    end
end

local menu_ok, menu_problem = pcall(build_menu)
if not menu_ok then
    log("no menu: " .. tostring(menu_problem))
end
local page_ok, page_problem = pcall(start_vise_page)
if not page_ok then
    Bridge = nil
    log("no page in VISE's menu: " .. tostring(page_problem))
end

-- Menu. With the menu closed this only looks at the hotkey.
local next_check, next_look = 0, 0
vise.on_tick(function(dt)
    clock = clock + dt
    if UI == nil then
        return
    end
    local ok, problem = pcall(UI.tick, dt)
    if not ok then
        UI = nil
        pcall(View.close)
        log("menu stopped: " .. tostring(problem))
        return
    end
    if keyboard ~= nil and not UI.is_open(keyboard) then
        keyboard = nil
    end
    if keyboard ~= nil then
        typed_until = clock + 0.4 -- a moment longer: Esc and Enter are still down when it closes
    elseif typed_until > clock and (vise.input.is_down("ESCAPE") or vise.input.is_down("RETURN")) then
        typed_until = clock + 0.4
    end
    if screen.is_open and typed_until <= clock then
        set_walk_keys(true)
    end
    if Bridge ~= nil then
        ok, problem = pcall(vise_page_tick)
        if not ok then
            Bridge = nil
            log("VISE menu page stopped: " .. tostring(problem))
        end
    end
    menus_tick()
    if vise.native.available() then
        View.tick(dt)
        if Wardrobe ~= nil then
            ok, problem = pcall(Wardrobe.tick, dt, Screen.center(screen.column), View.aspect)
            if not ok then
                pcall(Wardrobe.stop)
                Wardrobe = nil
                log("clothes stopped: " .. tostring(problem))
                if scene == "clothes" then
                    scene = nil
                    screen:go(hub, 0)
                end
                tell("Something went wrong with the clothes. See vise.log.")
            end
        end
        if UI.busy() then
            for _, control in ipairs(EXTRA_BLOCK) do
                call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, control, false)
            end
        end
        if screen.is_open or typed_until > clock then
            for _, control in ipairs(MENU_BLOCK) do
                call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, control, false)
            end
        end
    end
    if save_at ~= nil and clock >= save_at then
        store()
    end
    if screen.is_open and clock >= next_look then
        next_look = clock + 0.5
        local ped = player()
        if ped ~= nil and call("ENTITY::IS_ENTITY_DEAD", "h->b", ped) == true then
            UI.close_all()
        end
    end
    if #jobs == 0 and not screen.is_open and clock >= next_check and (next(temporary) ~= nil or Own.any()) then
        next_check = clock + 0.5
        keep_temporary()
        local ped = player()
        local inv = ped ~= nil and inventory_of(ped) or nil
        if inv ~= nil then
            Own.watch(inv, held_id(ped))
        end
    end
end)

-- Jobs.
vise.on_tick(function()
    local job = jobs[1]
    if job == nil or not vise.native.available() then
        return
    end
    slice_start = vise.perf.now_ms()
    local ok, problem = pcall(job)
    table.remove(jobs, 1)
    if not ok then
        log("stopped: " .. tostring(problem))
        tell("Something went wrong. See vise.log.")
    end
end)

-- Other mods leave the buttons alone while this menu is open.
pcall(vise.exports.provide, "ivy.busy", function()
    return UI ~= nil and UI.busy() == true
end)

vise.on_unload(function(reason)
    if UI ~= nil then
        pcall(UI.close_all)
    end
    if reason ~= "shutdown" then
        pcall(View.close)
        if Wardrobe ~= nil then
            pcall(Wardrobe.stop)
        end
    end
    jobs, temporary = {}, {}
end)

log("v3.6 loaded, " .. plural(#loadouts, "loadout") .. ", " .. plural(Wardrobe ~= nil and #Wardrobe.outfits or 0, "outfit") .. ", menu " .. MENU_KEY
    .. (UI ~= nil and " or " .. table.concat(menu_pad, " + ") or ""))
