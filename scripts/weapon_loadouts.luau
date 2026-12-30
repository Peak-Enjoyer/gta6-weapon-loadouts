-- Weapon Loadout Manager v1.0
-- For LMB 0.9.1 + VISE 1.2.1 (game build 1.0.2.1). Offline story mode only.
--
-- F6 opens and closes the menu. Arrows move, Enter picks, Backspace goes back, Space opens a
-- loadout's options. The menu is also in the shared Mods list (F7).
--
-- Loadouts are saved in scripts/.data/weapon_loadouts.json (VISE writes it, one file per script).
-- Needs scripts/lib/weapon_loadouts_data.luau. To remove the mod, delete both .luau files.

---------------------------------------------------------------------------
-- Settings you can change
---------------------------------------------------------------------------

local MENU_KEY = "F6"           -- any VISE key name, for example "F9" or "HOME"
local MENU_PAD = nil            -- or controller buttons, for example { "LB", "DPAD_LEFT" }
local MAX_LOADOUTS = 10
local MAX_NAME = 24             -- longest loadout name
local LIMITS = { long = 2, hand = 2, melee = 1 } -- what the game lets you carry
local ALLOW_IN_MISSIONS = false -- missions have an inventory of their own: loading there is risky

---------------------------------------------------------------------------
-- Fixed values
---------------------------------------------------------------------------

local Data = require("weapon_loadouts_data")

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
-- VISE cannot add a part you do not own to your inventory. Such parts are put on the gun in your
-- hands with _ADD_WEAPON_OBJECT_COMPONENTS instead. They last until the gun is put away for good.
-- If the game ever closes during the first try, this switches itself off.

local temp_parts = true
local temp_proven = false
local temp_crashed = false

local function read_temp_setting()
    local ok, state = pcall(vise.storage.get, "temp_parts")
    state = ok and state or nil
    if state == "testing" then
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

-- The record of a carried gun: the one in the hands, else one that is on the body only, else an
-- owned one that is marked as equipped, else any owned one.
local function record_for(records, item, held)
    local best, best_rank = nil, 0
    for _, record in ipairs(records or {}) do
        if record.item == item then
            local rank = 1
            if record.id == held then
                rank = 4
            elseif SLOT_BODY[record.slot] then
                rank = 3
            elseif record.slot == SLOT_OWNED and record.fitted then
                rank = 2
            end
            if rank > best_rank then
                best, best_rank = record, rank
            end
        end
    end
    return best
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

-- The game's list layout: how many at +0x08, 4 bytes each at +0x10, the items from +0x28.
local function part_list(parts)
    local items = {}
    for _, item in pairs(parts) do
        items[#items + 1] = item
    end
    local b = buffer.create(0x28 + 4 * #items + 16)
    buffer.writeu32(b, 0x08, #items)
    buffer.writeu32(b, 0x10, 4)
    for i, item in ipairs(items) do
        buffer.writeu32(b, 0x28 + 4 * (i - 1), item)
    end
    return b
end

local function put_on(object, parts)
    call("WEAPON::_ADD_WEAPON_OBJECT_COMPONENTS", "h,buf->b", object, part_list(parts))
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
        pcall(vise.storage.set, "temp_parts", "testing")
        pause(800) -- time for the note to reach the disk before the first try
        object = gun_object(ped)
        if object == nil or held_item(ped) ~= weapon.item then
            pcall(vise.storage.set, "temp_parts", nil)
            return 0
        end
    end
    put_on(object, parts)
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
    local _, first = next(entry.parts)
    if object ~= nil and first ~= nil and not is_on(object, first) then
        put_on(object, entry.parts)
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
    local held = held_id(ped)
    local weapons, unread = {}, 0
    for _, item in ipairs(items) do
        local weapon = { item = item, parts = {} }
        local kind = ammo_type(ped, item)
        if kind ~= nil then
            weapon.ammo = call("WEAPON::GET_PED_AMMO_BY_TYPE", "h,u32->i32", ped, kind)
        end
        local record = record_for(records, item, held)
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
    local hand = held_item(ped)
    if by_item[hand] == nil then
        hand = nil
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

-- Takes away every carried weapon that is not in `wanted`. A gun the character owns goes back to
-- the weapon locker with its parts. One that is on the body only is deleted, as the game does.
-- Owned guns are put away by type (long gun, handgun, melee) and the game picks which one. If it
-- picks a wanted one, that one is safe in the locker and load_loadout gives a copy of it instead.
local function clear_others(ped, inv, wanted)
    local stuck = {}
    for _ = 1, 16 do
        local items = carried_items(ped)
        local extra = nil
        for _, item in ipairs(items) do
            if not wanted[item] and not stuck[item] then
                extra = item
                break
            end
        end
        if extra == nil then
            break
        end
        local record = record_for(find_locker(ped, inv, items), extra, held_id(ped))
        local kind = by_item[extra].kind
        local asked = true
        if record ~= nil and (SLOT_BODY[record.slot] or kind == "thrown") then
            call("WEAPON::_REMOVE_WEAPON_FROM_PED_BY_GUID", "h,buf,u32->i32", ped, id_buffer(record.id), REMOVE_REASON)
        elseif kind ~= "thrown" then
            local class = kind == "long" and 3 or kind == "hand" and 2 or 1
            call("WEAPON::_REMOVE_PED_WEAPONS_OF_TYPE", "h,i32,u64->", ped, class, 0)
        else
            asked = false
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
    local held = held_id(ped)
    for _, weapon in ipairs(ready) do
        local record = record_for(records, weapon.item, held)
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

    local temporary_count, missing_count = 0, 0
    for _, weapon in ipairs(ready) do
        local id = ids[weapon.item]
        if id ~= nil then
            temporary[id] = nil
            local changed, missing = fit_parts(inv, id, weapon)
            if changed > 0 and held_item(ped) == weapon.item then
                -- Put away and drawn again, so the gun is built with its new parts.
                call("WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", ped, UNARMED, true, 0, false, false, 0)
                pause(100)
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
        else
            missing_count = missing_count + count_keys(weapon.parts)
        end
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
    if temporary_count > 0 then
        text = text .. " " .. plural(temporary_count, "part") .. " fitted for now."
    end
    if missing_count > 0 then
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

local UI = nil
local main_menu = nil
local keyboard = nil -- the open text field, or nil

local function tell(text, seconds)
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

local function go(from, to)
    to.parent = from
    UI.replace(from, to)
end

local function is_typing()
    return keyboard ~= nil and UI.is_open(keyboard)
end

-- Asks for a name until it is a free, non-empty one. done(name)
local function ask_name(title, value, except, done)
    keyboard = UI.keyboard({
        title = title,
        value = value or "",
        max = MAX_NAME,
        on_done = function(text)
            local name = clean_name(text)
            if name == nil then
                ask_name("Type a name first", "", except, done)
            elseif name_taken(name, except) then
                ask_name("That name is taken", name, except, done)
            else
                done(name)
            end
        end,
    })
    UI.focus(keyboard)
end

local function find_slot(info, slot)
    for _, entry in ipairs(info ~= nil and info.slots or {}) do
        if entry.slot == slot then
            return entry
        end
    end
    return nil
end

local function part_count(weapon)
    local info, n = Data.weapon(weapon.item), 0
    for slot, item in pairs(weapon.parts) do
        local entry = find_slot(info, slot)
        local standard = info ~= nil and slot == info.base_slot
        for _, option in ipairs(entry ~= nil and entry.options or {}) do
            standard = standard or (option.item == item and option.default == true)
        end
        if not standard then
            n = n + 1
        end
    end
    return n
end

-- One slot: every part, colour or camo that fits it.
local function open_slot(from, weapon, slot)
    local standard = nil
    for _, option in ipairs(slot.options) do
        if option.default then
            standard = option
        end
    end
    local rows, used = {}, {}
    local function pick(item)
        return function(menu)
            weapon.parts[slot.slot] = item
            store()
            UI.replace(menu, from)
        end
    end
    local now = weapon.parts[slot.slot]
    local plain = now == nil or (standard ~= nil and now == standard.item)
    rows[1] = UI.action(standard ~= nil and standard.name .. " (standard)" or "Nothing", pick(nil),
        { id = "none", badge = plain and "Selected" or nil })
    if not plain then
        local known = false
        for _, option in ipairs(slot.options) do
            known = known or option.item == now
        end
        if not known then
            rows[2] = UI.action(part_name(nil, now), pick(now), { id = hex(now), badge = "Selected" })
        end
    end
    for _, option in ipairs(slot.options) do
        if option ~= standard then
            used[option.name] = (used[option.name] or 0) + 1
            local name = option.name .. (used[option.name] > 1 and " " .. used[option.name] or "")
            rows[#rows + 1] = UI.action(name, pick(option.item),
                { id = hex(option.item), badge = option.item == now and "Selected" or nil })
        end
    end
    local menu = UI.menu(slot.kind, rows, { footer = weapon_name(weapon.item) .. ". Q and E jump a page." })
    if not plain then
        menu:select(hex(now))
    end
    go(from, menu)
end

-- One weapon of a loadout: its slots. Backspace goes to `back_to`, or where it was opened from.
local function open_weapon(from, loadout, weapon, back_to)
    local info = Data.weapon(weapon.item)
    local menu = nil
    local function rows()
        local out = {}
        local function section(title, finish)
            local first = true
            for _, slot in ipairs(info ~= nil and info.slots or {}) do
                if slot.finish == finish and (#slot.options > 0 or weapon.parts[slot.slot] ~= nil) then
                    if first then
                        out[#out + 1] = UI.header(title)
                        first = false
                    end
                    local item, text = weapon.parts[slot.slot], "Nothing"
                    if item ~= nil then
                        text = part_name(slot, item)
                    else
                        for _, option in ipairs(slot.options) do
                            if option.default then
                                text = option.name
                            end
                        end
                    end
                    out[#out + 1] = UI.action(slot.kind, function(shown)
                        open_slot(shown, weapon, slot)
                    end, { id = hex(slot.slot), badge = text })
                end
            end
        end
        section("Attachments", false)
        section("Colors and camos", true)
        if #out == 0 then
            out[1] = UI.info("This weapon has no parts to change")
        end
        out[#out + 1] = UI.header("Weapon")
        if info ~= nil then
            out[#out + 1] = UI.action("Back to Standard Parts", function(shown)
                weapon.parts = {}
                store()
                shown:set_rows(rows())
            end, { id = "reset" })
        end
        out[#out + 1] = UI.action("Remove From Loadout", function(shown)
            for i, entry in ipairs(loadout.weapons) do
                if entry == weapon then
                    table.remove(loadout.weapons, i)
                    break
                end
            end
            if loadout.hand == weapon.item then
                loadout.hand = nil
            end
            store()
            UI.replace(shown, shown.parent)
        end, { id = "remove" })
        return out
    end
    menu = UI.menu(weapon_name(weapon.item), {}, {
        footer = loadout.name,
        on_open = function(self)
            self:set_rows(rows())
        end,
    })
    go(from, menu)
    menu.parent = back_to or from
end

local function open_weapon_list(from, edit_menu, loadout, category)
    local rows = {}
    for _, entry in ipairs(catalog or {}) do
        if entry.category == category then
            local has = false
            for _, weapon in ipairs(loadout.weapons) do
                has = has or weapon.item == entry.item
            end
            rows[#rows + 1] = UI.action(entry.name, function(shown)
                local same_kind = 0
                for _, weapon in ipairs(loadout.weapons) do
                    if weapon.item == entry.item then
                        open_weapon(shown, loadout, weapon, edit_menu)
                        return
                    end
                    local other = by_item[weapon.item]
                    if other ~= nil and other.kind == entry.kind then
                        same_kind = same_kind + 1
                    end
                end
                local limit = LIMITS[entry.kind]
                if limit ~= nil and same_kind >= limit then
                    local what = entry.kind == "long" and "long gun" or entry.kind == "hand" and "handgun" or "melee weapon"
                    tell("You can only carry " .. plural(limit, what) .. ". Remove one from the loadout first.")
                    return
                end
                local weapon = { item = entry.item, parts = {} }
                loadout.weapons[#loadout.weapons + 1] = weapon
                store()
                open_weapon(shown, loadout, weapon, edit_menu)
            end, { id = hex(entry.item), badge = has and "In loadout" or nil })
        end
    end
    local menu = UI.menu(category, rows, { footer = loadout.name .. ". Q and E jump a page." })
    go(from, menu)
end

local function open_categories(from, loadout)
    if catalog == nil then
        tell("Still reading the weapon list. Try again in a moment.")
        return
    end
    local counts = {}
    for _, entry in ipairs(catalog) do
        counts[entry.category] = (counts[entry.category] or 0) + 1
    end
    local rows = {}
    for _, category in ipairs(CATEGORIES) do
        if counts[category] ~= nil then
            rows[#rows + 1] = UI.action(category, function(shown)
                open_weapon_list(shown, from, loadout, category)
            end, { id = category, badge = tostring(counts[category]) })
        end
    end
    go(from, UI.menu("Add Weapon", rows, { footer = loadout.name }))
end

local function open_editor(from, loadout)
    local menu = UI.menu("Edit Loadout", {}, {
        footer = loadout.name,
        on_open = function(self)
            local rows = { UI.action("Add Weapon", function(shown)
                open_categories(shown, loadout)
            end, { id = "add" }), UI.header("Weapons") }
            for _, weapon in ipairs(loadout.weapons) do
                local n = part_count(weapon)
                rows[#rows + 1] = UI.action(weapon_name(weapon.item), function(shown)
                    open_weapon(shown, loadout, weapon)
                end, { id = hex(weapon.item), badge = n > 0 and plural(n, "change") or "Standard" })
            end
            if #loadout.weapons == 0 then
                rows[#rows + 1] = UI.info("No weapons yet")
            end
            self:set_rows(rows)
        end,
    })
    go(from, menu)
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

local function open_options(from, loadout)
    local menu = UI.menu(loadout.name, {
        UI.action("Load", function()
            start_load(loadout)
        end),
        UI.action("Edit Weapons and Parts", function(shown)
            open_editor(shown, loadout)
        end),
        UI.action("Overwrite With Current Gear", function()
            UI.confirm("Overwrite Loadout?", "\"" .. loadout.name .. "\" will be replaced by what you carry now.", function(yes)
                if yes then
                    take_snapshot(function(shot)
                        loadout.weapons, loadout.hand = shot.weapons, shot.hand
                        store("\"" .. loadout.name .. "\" now has " .. plural(#shot.weapons, "weapon") .. ".")
                    end)
                end
            end)
        end),
        UI.action("Rename", function(shown)
            ask_name("Rename loadout", loadout.name, loadout, function(name)
                loadout.name = name
                shown.title = name
                store()
            end)
        end),
        UI.action("Delete", function(shown)
            UI.confirm("Delete Loadout?", "\"" .. loadout.name .. "\" will be gone for good. Your weapons stay.", function(yes)
                if yes then
                    for i, entry in ipairs(loadouts) do
                        if entry == loadout then
                            table.remove(loadouts, i)
                            break
                        end
                    end
                    store()
                    UI.replace(shown, main_menu)
                end
            end)
        end),
    })
    go(from, menu)
end

local function is_full()
    if #loadouts >= MAX_LOADOUTS then
        tell("All " .. MAX_LOADOUTS .. " loadouts are used. Delete or overwrite one first.")
        return true
    end
    return false
end

local function refresh_main()
    local rows = {
        UI.action("Save Current Loadout", function()
            if is_full() then
                return
            end
            take_snapshot(function(shot)
                if #main_menu.rows == 0 or not UI.is_open(main_menu) then
                    main_menu:open()
                end
                ask_name("Name this loadout", free_name("Loadout " .. (#loadouts + 1)), nil, function(name)
                    loadouts[#loadouts + 1] = { name = name, weapons = shot.weapons, hand = shot.hand }
                    store("Saved \"" .. name .. "\" with " .. plural(#shot.weapons, "weapon") .. ".")
                    refresh_main()
                end)
            end)
        end, { id = "save" }),
        UI.action("Build New Loadout", function(shown)
            if is_full() then
                return
            end
            ask_name("Name the new loadout", free_name("Loadout " .. (#loadouts + 1)), nil, function(name)
                local loadout = { name = name, weapons = {} }
                loadouts[#loadouts + 1] = loadout
                store()
                open_editor(shown, loadout)
            end)
        end, { id = "new" }),
        UI.header("Loadouts " .. #loadouts .. " / " .. MAX_LOADOUTS),
    }
    for _, loadout in ipairs(loadouts) do
        rows[#rows + 1] = UI.action(loadout.name, function()
            start_load(loadout)
        end, { id = loadout, loadout = loadout, badge = plural(#loadout.weapons, "weapon") })
    end
    if #loadouts == 0 then
        rows[#rows + 1] = UI.info("Nothing saved yet")
    end
    rows[#rows + 1] = UI.header("Settings")
    rows[#rows + 1] = UI.toggle("Temporary Parts", temp_parts, function(on)
        temp_parts = on
        temp_proven = false
        pcall(vise.storage.set, "temp_parts", on and nil or "off")
        if not on then
            temporary = {}
        end
    end, { id = "temp" })
    main_menu:set_rows(rows)
end

local function build_menu()
    local kit = require("ui_kit")
    main_menu = kit.menu("Weapon Loadouts", {}, {
        footer = "Enter loads a loadout. Space opens its options.",
        hints = { { "alt", "Options" } },
        on_open = function()
            refresh_main()
            if catalog == nil then
                add_job(ensure_catalog)
            end
            if temp_crashed then
                temp_crashed = false
                tell("Temporary parts are off: the game closed while they were tried.", 8)
            end
        end,
        on_key = function(shown, action, row)
            if action == "alt" and row ~= nil and row.loadout ~= nil then
                open_options(shown, row.loadout)
            end
        end,
    })
    kit.mods_pad = nil -- no controller buttons: LB + RB belongs to the weapon wheel
    kit.register("Weapon Loadouts", main_menu, { desc = "Save, build and load weapon loadouts." })
    kit.open_with(function()
        if is_typing() then
            return -- a name is being typed
        elseif kit.busy() then
            kit.close_all()
        else
            main_menu:open()
        end
    end, { key = MENU_KEY, pad = MENU_PAD })
    UI = kit
end

---------------------------------------------------------------------------
-- Start
---------------------------------------------------------------------------

read_loadouts()
read_temp_setting()

local menu_ok, menu_problem = pcall(build_menu)
if not menu_ok then
    log("no menu: " .. tostring(menu_problem))
end

-- Menu. With the menu closed this only looks at the hotkey.
local next_check = 0
vise.on_tick(function(dt)
    clock = clock + dt
    if UI == nil then
        return
    end
    local ok, problem = pcall(UI.tick, dt)
    if not ok then
        UI = nil
        log("menu stopped: " .. tostring(problem))
        return
    end
    if keyboard ~= nil and not UI.is_open(keyboard) then
        keyboard = nil
    end
    if UI.busy() and vise.native.available() then
        for _, control in ipairs(EXTRA_BLOCK) do
            call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, control, false)
        end
    end
    if next(temporary) ~= nil and #jobs == 0 and clock >= next_check then
        next_check = clock + 0.5
        keep_temporary()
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

vise.on_unload(function()
    if UI ~= nil then
        pcall(UI.close_all)
    end
    jobs, temporary = {}, {}
end)

log("v1.0 loaded, " .. plural(#loadouts, "loadout") .. ", menu " .. MENU_KEY)
