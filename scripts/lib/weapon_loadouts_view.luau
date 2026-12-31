-- The live 3D gun preview of scripts/weapon_loadouts.luau.
--
-- How it works: a stand-in character (your own model, always loaded) is kept behind the camera, high
-- above you. It is given the gun to show, the gun is taken out of its hands and hung in the air as a
-- turntable, and parts and colours are put on that gun. Your own weapons are never touched.
-- Everything here was tried in the running game (build 1.0.2.1) before it was written.
--
-- View.open() / View.close()            start and stop the preview
-- View.show(item, parts, slots, kind)   the gun to show; parts = { [slot] = item }
-- View.focus(kind)                      look at one place: "Muzzle", "Optic" ... or nil for the whole gun
-- View.tick(dt)                         once per script tick
-- View.input(spin, tilt, zoom)          the player's own turning and zooming, -1..1

local View = {}

local HEIGHT = 40              -- metres above the player
local DRESS_TIME = 0.7         -- seconds a gun with your own parts waits out of the picture: they load late
local MIN_FREE_MB = 70         -- below this much free game memory there is no preview
local ROT_ORDER = 2
local SCRIPTED_CAMERA = vise.joaat("DEFAULT_SCRIPTED_CAMERA")
local HUD_ENABLED = "0xE51744387071BD00" -- the switch VISE's photo_mode_director uses

View.panel = 0.36              -- how much of the screen's width the menu covers
View.center = 0.5              -- where the gun hangs, as a share of the screen's width
View.aspect = 16 / 9
View.message = nil             -- why there is no preview, or nil

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------

local reported = {}
local function call(name, sig, ...)
    local ok, a, b, c = pcall(vise.native.call, name, sig, ...)
    if not ok then
        if not reported[name] then
            reported[name] = true
            vise.log(string.sub("weapon_loadouts: preview: " .. name .. " failed: " .. tostring(a), 1, 250))
        end
        return nil
    end
    return a, b, c
end

local function log(text)
    vise.log(string.sub("weapon_loadouts: preview: " .. text, 1, 250))
end

local function valid(handle)
    return handle ~= nil and vise.native.handle_valid(handle) == true
end

local function exists(handle)
    return valid(handle) and call("ENTITY::DOES_ENTITY_EXIST", "h->b", handle) == true
end

local function delete(handle)
    if exists(handle) then
        call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", handle, true, true)
        local b = buffer.create(32)
        buffer.writestring(b, 0, handle)
        call("ENTITY::DELETE_ENTITY", "buf->", b)
    end
end

-- Eases a towards b, the same at any frame rate.
local function ease(a, b, speed, dt)
    return a + (b - a) * (1 - math.exp(-speed * dt))
end

---------------------------------------------------------------------------
-- State
---------------------------------------------------------------------------

local running = false
local anchor = nil             -- { x, y, z, yaw }: where the gun hangs and which way the camera looks
local camera = nil
local rendering = false

local holder, request, request_age = nil, nil, 0
local gun = nil                -- { object, item, parts = { [slot] = item }, center, size }
local coming = nil             -- the next gun, waiting behind the camera until its parts are loaded
local coming_at = 0
local wanted = nil             -- { item, parts, slots }
local ask_age, ask_total = 0, 0
local failed = {}              -- weapons the game would not show

local clock = 0
local spin, spin_goal, tilt, tilt_goal = 0, 0, 0, 0
local own_until = 0            -- the player turned the gun: no slow turning until then
local zoom, zoom_goal = 1, 1
local look = { x = 0, z = 0, zoom = 1, angle = 0 }
local look_goal = { x = 0, z = 0, zoom = 1, angle = 0 }
local pop = 0                  -- a short bump when something new appears

-- Where a slot is on the gun, as a share of its half length and half height from the middle,
-- how close to go, and how far to turn the gun towards the camera (radians).
local PLACES = {
    ["Muzzle"] = { x = 0.95, z = 0.2, zoom = 2.1, angle = 0.35 },
    ["Barrel"] = { x = 0.6, z = 0.2, zoom = 1.6, angle = 0.2 },
    ["Slide"] = { x = 0.2, z = 0.6, zoom = 1.4, angle = 0.25 },
    ["Optic"] = { x = 0, z = 1.2, zoom = 2.2, angle = 0.35 },
    ["Iron Sights"] = { x = 0.3, z = 0.9, zoom = 1.7, angle = 0.3 },
    ["Light / Laser"] = { x = 0.5, z = 0, zoom = 1.9, angle = 0.4 },
    ["Foregrip"] = { x = 0.35, z = -0.5, zoom = 1.8, angle = 0.3 },
    ["Forend"] = { x = 0.35, z = 0, zoom = 1.6, angle = 0.25 },
    ["Handguard"] = { x = 0.35, z = 0.1, zoom = 1.6, angle = 0.25 },
    ["Magazine"] = { x = 0.05, z = -0.7, zoom = 1.7, angle = 0.25 },
    ["Magwell"] = { x = 0, z = -0.7, zoom = 1.7, angle = 0.25 },
    ["Grip"] = { x = -0.25, z = -0.5, zoom = 1.8, angle = 0.2 },
    ["Pistol Grip"] = { x = -0.25, z = -0.5, zoom = 1.8, angle = 0.2 },
    ["Handle"] = { x = -0.4, z = 0, zoom = 1.5, angle = 0.2 },
    ["Trigger"] = { x = -0.12, z = -0.25, zoom = 2.4, angle = 0.2 },
    ["Stock"] = { x = -0.8, z = -0.1, zoom = 1.7, angle = -0.3 },
    ["Shell Holder"] = { x = -0.3, z = 0, zoom = 1.8, angle = 0.2 },
    ["Receiver"] = { x = 0, z = 0.2, zoom = 1.5, angle = 0.2 },
}

---------------------------------------------------------------------------
-- The stand-in and the gun
---------------------------------------------------------------------------

local function me()
    local ped = call("PLAYER::PLAYER_PED_ID", "->h")
    return valid(ped) and ped or nil
end

-- A point relative to the camera: right, forward, up.
local function place(right, forward, up)
    local s, c = math.sin(anchor.yaw), math.cos(anchor.yaw)
    return anchor.x + c * right - s * forward, anchor.y + s * right + c * forward, anchor.z + up
end

local function spawn_holder()
    local ped = me()
    local model = ped and call("ENTITY::GET_ENTITY_MODEL", "h->u64", ped)
    if model == nil then
        return
    end
    -- Below and behind the camera: close enough that the game lets it draw a gun, never in the picture.
    local x, y, z = place(0, -4.5, -5)
    request = call("VISE::_CREATE_PED_TRACKED", "u64,v3,f32->u32", model, x, y, z, anchor.yaw)
    request_age = 0
    if request == 0 then
        request = nil
    end
end

local function take_holder(dt)
    if request == nil then
        if not View.message then
            spawn_holder()
        end
        return
    end
    request_age = request_age + dt
    local state, handle = call("VISE::_CREATE_RESULT", "u32->i32,h", request)
    if state == 2 and valid(handle) then
        call("VISE::_CREATE_RELEASE", "u32->b", request)
        request = nil
        holder = handle
        call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", handle, true)
        call("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", handle, false, false, false)
        call("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", handle, true)
        call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", handle, true)
        call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", handle, true, true)
        call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", handle, true) -- hidden, it would hide its guns too
    elseif state == 3 or state == 0 or request_age > 6 then
        call("VISE::_CREATE_RELEASE", "u32->b", request)
        request = nil
        View.message = "The game did not allow a preview here."
        log("the stand-in could not be created (state " .. tostring(state) .. ")")
    end
end

local function has(object, part)
    return call("WEAPON::_IS_WEAPON_MOD_ON_WEAPON_OBJECT", "h,u32->b", object, part) == true
end

local function part_list(part)
    local b = buffer.create(0x40)
    buffer.writeu32(b, 0x08, 1)
    buffer.writeu32(b, 0x10, 4)
    buffer.writeu32(b, 0x28, part)
    return b
end

-- One part per slot: the game does not replace a part, so the old one comes off first.
function View.swap(object, old, new)
    if old ~= nil and old ~= new then
        call("WEAPON::_REMOVE_WEAPON_OBJECT_COMPONENT", "h,u32->b", object, old)
    end
    if new ~= nil and new ~= old then
        call("WEAPON::_ADD_WEAPON_OBJECT_COMPONENTS", "h,buf->b", object, part_list(new))
    end
end

-- What a slot of this gun object holds now.
function View.part_in(object, slot)
    for _, option in ipairs(slot.options) do
        if has(object, option.item) then
            return option.item
        end
    end
    return nil
end

local function standard(slot)
    for _, option in ipairs(slot.options) do
        if option.default then
            return option.item
        end
    end
    return nil
end

-- Gives how many parts were changed.
local function dress(it, everything)
    local changed = 0
    for _, slot in ipairs(wanted.slots or {}) do
        local goal = wanted.parts[slot.slot] or standard(slot)
        if everything then
            it.parts[slot.slot] = View.part_in(it.object, slot)
        end
        local now = it.parts[slot.slot]
        if goal ~= now then
            View.swap(it.object, now, goal)
            it.parts[slot.slot] = goal
            changed = changed + 1
        end
    end
    return changed
end

local function drop_coming()
    if coming ~= nil then
        delete(coming.object)
        coming = nil
    end
end

local function show_coming()
    local old = gun
    gun, coming = coming, nil
    if old ~= nil then
        delete(old.object)
    end
    pop = 1
end

local function measure(object)
    local low, high = buffer.create(16), buffer.create(16)
    call("MISC::GET_MODEL_DIMENSIONS", "u64,buf,buf->", call("ENTITY::GET_ENTITY_MODEL", "h->u64", object), low, high)
    local x1, x2 = buffer.readf32(low, 0), buffer.readf32(high, 0)
    local y1, y2 = buffer.readf32(low, 4), buffer.readf32(high, 4)
    local z1, z2 = buffer.readf32(low, 8), buffer.readf32(high, 8)
    local long, wide, tall = x2 - x1, y2 - y1, z2 - z1
    if not (math.max(long, wide, tall) > 0.02 and math.max(long, wide, tall) < 4) then
        return "x", { x = 0, z = 0 }, { x = 0.6, z = 0.2 }
    elseif math.max(long, wide, tall) < 0.045 then
        -- A stand-in size: the game builds this one from parts (the grenade launcher).
        return "x", { x = 0.1, z = -0.03 }, { x = 0.85, z = 0.34 }
    elseif wide > long * 1.4 and wide >= tall then
        -- Knives: their length is Y. Laid across the picture, the broad side to the camera.
        if long >= tall then
            return "y_flat", { x = (y1 + y2) / 2, z = -(x1 + x2) / 2 }, { x = wide, z = math.max(long, 0.04) }
        end
        return "y", { x = (y1 + y2) / 2, z = (z1 + z2) / 2 }, { x = wide, z = math.max(tall, 0.04) }
    elseif tall > long * 1.4 then
        -- Bats and the like: they stand upright in their own model.
        return "z", { x = (z1 + z2) / 2, z = -(x1 + x2) / 2 }, { x = tall, z = math.max(long, 0.04) }
    end
    return "x", { x = (x1 + x2) / 2, z = (z1 + z2) / 2 }, { x = x2 - x1, z = math.max(z2 - z1, 0.04) }
end

-- The stand-in draws the wanted gun, then the gun is taken from it.
local function take_gun(dt)
    local item = wanted.item
    ask_age, ask_total = ask_age + dt, ask_total + dt
    local out = buffer.create(16)
    call("WEAPON::GET_CURRENT_PED_WEAPON", "h,buf,i32,b->b", holder, out, 0, false)
    local object = nil
    if buffer.readu32(out, 0) == item then
        object = call("WEAPON::GET_CURRENT_PED_WEAPON_ENTITY_INDEX", "h,i32->h", holder, 0)
    end
    if exists(object) then
        call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", object, true)
        call("ENTITY::DETACH_ENTITY", "h,b,b->", object, false, false)
        call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", object, true)
        call("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", object, false, false, false)
        call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", object, true, true)
        local axis, center, size = measure(object)
        coming = { object = object, item = item, parts = {}, axis = axis, center = center, size = size }
        if dress(coming, true) == 0 then
            show_coming()
            return
        end
        -- The gun before this one stays in the picture until then.
        coming_at = clock + DRESS_TIME
        local x, y, z = place(0, -4, 0)
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", object, x, y, z, false, false, false, 0.0)
        return
    end
    if ask_total > 5 then
        failed[item] = true
        log(string.format("the game would not show %08X", item))
        return
    end
    if ask_age >= 0.25 then
        ask_age = 0
        if call("WEAPON::IS_PED_CARRYING_WEAPON", "h,u32->b", holder, item) == true then
            call("WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", holder, item, true, 0, false, false, 0)
        else
            -- 2: whatever the stand-in had before is thrown away
            call("VISE::_GIVE_ITEM_TO_PED", "h,u32,i32,i32->i32", holder, item, 1, 2)
        end
    end
end

---------------------------------------------------------------------------
-- The backdrop: a big plain door of the game, hung right behind the gun
---------------------------------------------------------------------------

View.BACKDROPS = {
    { name = "Outdoors" },
    { name = "Studio 1", model = "prop_am_door_roller_02a_10mx6m5xm5" },
    { name = "Studio 2", model = "prop_am_door_roller_09a_7m5x5m5xm5" },
    { name = "Studio 3", model = "prop_am_door_res_hangar_01a_16m5x5m" },
    { name = "Studio 4", model = "prop_am_door_hangar_04a_l" },
    { name = "Studio 5", model = "prop_am_door_roller_07a_5mx3m5xm5" },
}
View.backdrop = 1

local BEHIND = 1.25            -- metres from the gun's middle to the backdrop: a turned gun still clears it
local wall = nil               -- { object, choice, thin, center, half }
local wall_ask = nil           -- { choice, hash, id, age }: one on its way
local wall_bad = {}            -- choices the game did not make
local late = {}                -- requests nobody waits for any more: deleted when they arrive

local function drop_wall_ask()
    if wall_ask ~= nil and wall_ask.id ~= nil then
        late[#late + 1] = wall_ask.id
    end
    wall_ask = nil
end

local function sweep_late()
    for i = #late, 1, -1 do
        local state, handle = call("VISE::_CREATE_RESULT", "u32->i32,h", late[i])
        if state ~= 1 then
            delete(state == 2 and handle or nil)
            call("VISE::_CREATE_RELEASE", "u32->b", late[i])
            table.remove(late, i)
        end
    end
end

local function remove_wall()
    if wall ~= nil then
        delete(wall.object)
        wall = nil
    end
end

local function hang_wall(handle, choice)
    call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", handle, true)
    call("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", handle, false, false, false)
    call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", handle, true, true)
    local low, high = buffer.create(16), buffer.create(16)
    call("MISC::GET_MODEL_DIMENSIONS", "u64,buf,buf->", call("ENTITY::GET_ENTITY_MODEL", "h->u64", handle), low, high)
    local center, size = {}, {}
    for i = 1, 3 do
        local a, b = buffer.readf32(low, i * 4 - 4), buffer.readf32(high, i * 4 - 4)
        center[i], size[i] = (a + b) / 2, b - a
    end
    local thin = 2
    for i = 1, 3 do
        if size[i] < size[thin] then
            thin = i
        end
    end
    log(string.format("backdrop %s: %.2f x %.2f x %.2f m", View.BACKDROPS[choice].name, size[1], size[2], size[3]))
    if not (size[thin] >= 0 and size[thin] < 3) then
        delete(handle)
        wall_bad[choice] = true
        return
    end
    remove_wall()
    wall = { object = handle, choice = choice, thin = thin, center = center, half = size[thin] / 2,
        wide = thin == 1 and size[2] or size[1], tall = thin == 3 and size[2] or size[3] }
end

local function tend_wall(dt)
    if wall ~= nil and not exists(wall.object) then
        wall = nil
    end
    local choice = View.backdrop
    local model = View.BACKDROPS[choice] ~= nil and View.BACKDROPS[choice].model or nil
    if model == nil or wall_bad[choice] then
        drop_wall_ask()
        remove_wall()
        return
    end
    if wall ~= nil and wall.choice == choice then
        return
    end
    if wall_ask ~= nil and wall_ask.choice ~= choice then
        drop_wall_ask()
    end
    if wall_ask == nil then
        local hash = vise.mm3_64(model)
        if call("STREAMING::IS_MODEL_VALID", "u64->b", hash) ~= true then
            log(View.BACKDROPS[choice].name .. ": the game does not know this object")
            wall_bad[choice] = true
            return
        end
        call("STREAMING::REQUEST_MODEL", "u64->", hash)
        wall_ask = { choice = choice, hash = hash, age = 0 }
        return
    end
    wall_ask.age = wall_ask.age + dt
    if wall_ask.id == nil then
        if call("STREAMING::HAS_MODEL_LOADED", "u64->b", wall_ask.hash) == true then
            local x, y, z = place(0, BEHIND + 1, 0)
            local id = call("VISE::_CREATE_OBJECT_TRACKED", "u64,v3,b->u32", wall_ask.hash, x, y, z, false)
            if type(id) == "number" and id ~= 0 then
                wall_ask.id = id
            end
        end
    else
        local state, handle = call("VISE::_CREATE_RESULT", "u32->i32,h", wall_ask.id)
        if state == 2 and valid(handle) then
            call("VISE::_CREATE_RELEASE", "u32->b", wall_ask.id)
            wall_ask = nil
            hang_wall(handle, choice)
            return
        elseif state ~= 1 then
            call("VISE::_CREATE_RELEASE", "u32->b", wall_ask.id)
            wall_ask.id, wall_ask.age = nil, 100
        end
    end
    if wall_ask.age > 8 then
        log(View.BACKDROPS[choice].name .. ": the game did not make this object")
        wall_bad[choice] = true
        drop_wall_ask()
    end
end

-- right, up: the middle of the picture, so the backdrop always fills it.
local function pose_wall(right, up)
    local c, deep = wall.center, BEHIND + wall.half
    local x, y, z, pitch, heading
    if wall.thin == 1 then
        x, y, z = place(right + c[2], deep - c[1], up - c[3])
        pitch, heading = 0, anchor.yaw + math.pi / 2
    elseif wall.thin == 3 then
        x, y, z = place(right - c[1], deep + c[3], up - c[2])
        pitch, heading = math.pi / 2, anchor.yaw
    else
        x, y, z = place(right - c[1], deep - c[2], up - c[3])
        pitch, heading = 0, anchor.yaw
    end
    call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", wall.object, x, y, z, false, false, false, 0.0)
    call("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", wall.object, pitch, 0, heading, ROT_ORDER, false)
end

---------------------------------------------------------------------------
-- Camera, lights and turning
---------------------------------------------------------------------------

local function pose(dt)
    if clock > own_until then
        spin_goal = 0
        tilt_goal = 0
    end
    local sway = clock > own_until and math.sin(clock * 0.55) * 0.16 / look.zoom or 0
    spin = ease(spin, spin_goal, 7, dt)
    tilt = ease(tilt, tilt_goal, 7, dt)
    zoom = ease(zoom, zoom_goal, 8, dt)
    for key, goal in pairs(look_goal) do
        look[key] = ease(look[key], goal, 6, dt)
    end
    pop = ease(pop, 0, 9, dt)

    local yaw = spin + look.angle + sway
    local cy, sy, cp, sp = math.cos(yaw), math.sin(yaw), math.cos(tilt), math.sin(tilt)
    -- The gun's own point (x along the barrel, z up) in camera terms: right, forward, up.
    local function turned(x, z)
        local up, back = z * cp, z * sp
        return x * cy + back * sy, x * sy - back * cy, up
    end
    local cr, cf, cu = turned(gun.center.x, gun.center.z)
    local x, y, z = place(-cr, -cf, -cu)
    call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", gun.object, x, y, z, false, false, false, 0.0)
    local pitch, roll, heading = tilt, 0, anchor.yaw + yaw
    if gun.axis == "y" or gun.axis == "y_flat" then
        pitch, roll, heading = 0, tilt + (gun.axis == "y_flat" and math.pi / 2 or 0), heading - math.pi / 2
    elseif gun.axis == "z" then
        roll = math.pi / 2
    end
    call("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", gun.object, pitch, roll, heading, ROT_ORDER, false)

    -- The camera never comes near the gun (it would cut into it): it zooms with the lens.
    local length = math.max(gun.size.x, gun.size.z * 1.6)
    local distance = math.clamp(length * 1.7, 0.75, 2.4)
    -- The gun hangs in the middle of the screen and keeps its place at every zoom. Handguns, knives
    -- and grenades get more air. A marked part only comes a little closer.
    local small = math.clamp((0.55 - length) / 0.3, 0, 1)
    local near = 1 + (look.zoom - 1) * 0.12
    local across = math.clamp(1 - 2 * View.panel, 0.36, 0.4) -- the gun's share of the width, clear of the menu
    local width = length * (1 + 0.25 * small) / across / (near * zoom) * (1 + pop * 0.12)
    local height = math.max(width / View.aspect, gun.size.z * 1.6 * (1 + 0.25 * small) / (near * zoom))
    height = math.min(height, 2 * distance * math.tan(math.rad(35))) -- the widest lens
    if wall ~= nil then -- never past the edges of the backdrop
        local shrink = distance / (distance + BEHIND)
        height = math.min(height, wall.wide * 0.94 * shrink / View.aspect, wall.tall * 0.94 * shrink)
    end
    width = height * View.aspect
    -- Zoomed in by hand, the camera moves to the marked part, or it would leave the picture.
    local lean = math.clamp(1 - 1 / zoom, 0, 1)
    local fr, _, fu = turned(look.x * lean * gun.size.x / 2, look.z * lean * gun.size.z / 2)
    local shift = width * (View.center - 0.5)
    local cx, cyy, cz = place(fr - shift, -distance, fu)
    if wall ~= nil then
        pose_wall(fr - shift, fu)
    end
    local fov = math.clamp(math.deg(2 * math.atan(height / 2 / distance)), 2, 70)
    if camera == nil then
        camera = call("CAMERA::CREATE_CAMERA_WITH_PARAMS", "u32,v3,v3,f32,b,i32->i32", SCRIPTED_CAMERA, cx, cyy, cz,
            0, 0, anchor.yaw, fov, true, ROT_ORDER)
        if camera == nil or call("CAMERA::DOES_CAM_EXIST", "i32->b", camera) ~= true then
            camera = nil
            View.message = "The game did not allow a preview camera."
            return
        end
        call("CAMERA::SET_CAM_ACTIVE", "i32,b->", camera, true)
    end
    call("CAMERA::SET_CAM_COORD", "i32,v3,b->", camera, cx, cyy, cz, false)
    call("CAMERA::SET_CAM_ROT", "i32,v3,i32,b->", camera, 0, 0, anchor.yaw, ROT_ORDER, false)
    call("CAMERA::SET_CAM_FOV", "i32,f32->", camera, fov)
    if not rendering then
        rendering = true
        call("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, false, 0, true, false, 0)
        call(HUD_ENABLED, "b->", false)
        call("MAP::_SET_SHOW_MINIMAP_OVERRIDE", "b->", false)
    end

    -- A soft key light, a cool fill and an edge light, so the gun also shows at night.
    for _, light in ipairs(View.lights) do
        local ahead = light[2] * length
        if wall ~= nil then
            ahead = math.min(ahead, BEHIND * 0.6) -- in front of the backdrop
        end
        local lx, ly, lz = place(light[1] * length, ahead, light[3] * length)
        call("GRAPHICS::DRAW_LIGHT_WITH_RANGE", "v3,i32,i32,i32,f32,f32->", lx, ly, lz, light[4], light[5], light[6],
            light[7] * length, light[8])
    end
end

-- right, forward, up (gun lengths), r, g, b, range (gun lengths), strength
View.lights = {
    { -0.9, -1.5, 0.9, 255, 244, 228, 6.0, 14.0 },
    { 1.2, -1.4, 0.2, 214, 228, 255, 6.0, 9.0 },
    { 0.3, 1.2, 1.0, 255, 255, 255, 3.5, 4.0 },
}

---------------------------------------------------------------------------
-- What the menu calls
---------------------------------------------------------------------------

function View.open()
    if running then
        return
    end
    View.message = nil
    local ped = me()
    if ped == nil then
        View.message = "No character to preview with."
        return
    end
    local free = call("VISE::_GAME_MEMORY", "->i32")
    if type(free) == "number" and free >= 0 and free < MIN_FREE_MB then
        View.message = "No 3D preview: the game is low on memory."
        log("off, only " .. free .. " MB of game memory free")
        return
    end
    local x, y, z = call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
    local _, _, yaw = call("CAMERA::GET_GAMEPLAY_CAM_ROT", "i32->v3", ROT_ORDER)
    if type(x) ~= "number" or type(z) ~= "number" then
        View.message = "No character to preview with."
        return
    end
    anchor = { x = x, y = y, z = z + HEIGHT, yaw = type(yaw) == "number" and yaw or 0 }
    running = true
    failed, wall_bad = {}, {}
    spin, spin_goal, tilt, tilt_goal, zoom, own_until = 0.5, 0, 0, 0, zoom_goal * 0.8, 0 -- the zoom stays as you left it
end

function View.close()
    if rendering then
        rendering = false
        call("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, false, 0, true, false, 0)
        call(HUD_ENABLED, "b->", true)
        call("MAP::_SET_SHOW_MINIMAP_OVERRIDE", "b->", true)
    end
    if camera ~= nil then
        call("CAMERA::SET_CAM_ACTIVE", "i32,b->", camera, false)
        call("CAMERA::DESTROY_CAM", "i32,b->", camera, false)
        camera = nil
    end
    drop_coming()
    if gun ~= nil then
        delete(gun.object)
        gun = nil
    end
    if request ~= nil then
        -- it may still arrive: taken and deleted here, or by View.tick below
        local state, handle = call("VISE::_CREATE_RESULT", "u32->i32,h", request)
        if state == 2 then
            delete(handle)
        end
        if state ~= 1 then
            call("VISE::_CREATE_RELEASE", "u32->b", request)
            request = nil
        end
    end
    drop_wall_ask()
    remove_wall()
    sweep_late()
    delete(holder)
    holder, wanted, running = nil, nil, false
end

function View.show(item, parts, slots)
    if item == nil then
        wanted = nil
        return
    end
    if wanted == nil or wanted.item ~= item then
        ask_age, ask_total = 1, 0
    end
    wanted = { item = item, parts = parts or {}, slots = slots or {} }
    if gun ~= nil and gun.item == item and exists(gun.object) then
        drop_coming()
        dress(gun, false)
    elseif coming ~= nil and coming.item == item and exists(coming.object) then
        dress(coming, false)
    end
end

function View.focus(kind)
    local p = kind ~= nil and PLACES[kind] or nil
    look_goal.x, look_goal.z = p and p.x or 0, p and p.z or 0
    look_goal.zoom, look_goal.angle = p and p.zoom or 1, p and p.angle or 0
end

function View.input(turn, lean, closer, dt)
    if turn ~= 0 or lean ~= 0 then
        if clock > own_until then
            spin_goal, tilt_goal = spin, tilt
        end
        spin_goal = spin_goal + turn * 3.2 * dt
        tilt_goal = math.clamp(tilt_goal + lean * 2.2 * dt, -1.2, 1.2)
        own_until = clock + 5
    end
    if closer ~= 0 then
        zoom_goal = math.clamp(zoom_goal * (1 + closer * 1.6 * dt), 0.35, 3.2)
    end
end

function View.reset_view()
    zoom_goal, own_until = 1, 0
end

-- "off", "loading", "ready" or "failed"
function View.state()
    if not running or View.message ~= nil then
        return "off"
    elseif wanted == nil then
        return "ready"
    elseif failed[wanted.item] then
        return "failed"
    elseif gun ~= nil and gun.item == wanted.item then
        return "ready"
    end
    return "loading"
end

function View.active()
    return running
end

function View.tick(dt)
    clock = clock + dt
    if #late > 0 then
        sweep_late()
    end
    if not running then
        if request ~= nil then -- a stand-in that arrives after the menu was closed
            local state, handle = call("VISE::_CREATE_RESULT", "u32->i32,h", request)
            if state ~= 1 then
                delete(state == 2 and handle or nil)
                call("VISE::_CREATE_RELEASE", "u32->b", request)
                request = nil
            end
        end
        return
    end
    if View.message ~= nil then
        return
    end
    if holder ~= nil and not exists(holder) then
        holder = nil -- a save was loaded
    end
    if gun ~= nil and not exists(gun.object) then
        gun = nil
    end
    if coming ~= nil then
        if not exists(coming.object) then
            coming = nil
        elseif wanted == nil or wanted.item ~= coming.item then
            drop_coming()
        elseif clock >= coming_at then
            show_coming()
        end
    end
    if holder == nil then
        take_holder(dt)
    elseif coming == nil and wanted ~= nil and not failed[wanted.item] and (gun == nil or gun.item ~= wanted.item) then
        take_gun(dt)
    end
    if gun ~= nil then
        tend_wall(dt)
        pose(dt)
    end
end

return View
