-- The screen of scripts/weapon_loadouts.luau: a list on the left, the live view on the right.
-- Drawn with VISE's own menu kit pieces (ui_kit_draw), so it uses the game's font and buttons.
-- The game draws at most 400 pieces a frame and every letter is one, so words are kept short.
--
-- A page is a table:
--   title, note (small line under the title), tabs = { names }, tab = number
--   strip = { names, counts, at }  instead of tabs, when there are many: a column of its own
--   rows(page) -> { row ... }      asked again whenever page.dirty is true
--   on_tab(page, dir), on_back(page), on_alt(page, row), on_extra(page, row), on_hover(page, row)
--   hints = { { action, word } ... }
--   long = true   long names: cut where the game draws every letter as a piece of its own
-- A row: { id, label, value, swatch = { r, g, b }, header = true, dim = true,
--          accept = fn(row), side = fn(row, dir), kind }

local Draw = require("ui_kit_draw")
local Input = require("ui_kit_input")
local Parts = require("ui_kit_parts")

local Screen = {}

local X, W = 56, 560                 -- the list
local WIDTH, side = 1920, 0          -- units the menu can use, and what is left on each side of them
local COLUMN = 270                   -- the column of categories, left of the list
local shape_of_screen = 16 / 9

-- The game cuts everything a script draws to the middle 16:9 of the screen. On a wider screen the
-- menu is collected instead and drawn by VISE's overlay, which reaches both edges. The overlay
-- cannot draw the game's own letters and buttons, so there it uses its own typeface and shapes.
Screen.wide = true                   -- the setting: full width, or centered
local over = false
local pieces, drawn_at, scale = {}, -1, 1
local widths, asked, fitted = {}, {}, {} -- the overlay can only measure words while it draws

local function fit_screen()
    local aspect, tall = 1920 / 1080, 1080
    aspect = Draw.width() / Draw.height()
    local ok, w, h = pcall(vise.ui.viewport_size)
    if ok and type(w) == "number" and type(h) == "number" and w > 0 and h > 0 then
        aspect, tall = math.clamp(w / h, Draw.width() / Draw.height(), 4), h
    end
    over = Screen.wide and aspect > 1.8 and vise.ui.available() == true and type(vise.ui.draw_text_px) == "function"
    if scale ~= tall / 1080 then
        scale, widths, fitted = tall / 1080, {}, {}
    end
    WIDTH = over and 1080 * aspect or Draw.width()
    side = (1080 * aspect - WIDTH) / 2
    shape_of_screen = aspect
    return aspect
end

-- The screen's real shape, and the share of its width under the list.
function Screen.layout()
    local aspect = fit_screen()
    return aspect, Screen.share(0)
end

-- The share of the screen's width under the menu; column: how far the categories are out.
function Screen.share(column)
    return (side + X + column + W + 74) / (1080 * shape_of_screen)
end

-- Where the gun and its name belong: the middle of the screen, unless the menu reaches too far.
function Screen.center(column)
    return math.max(0.5, (side + X + column + W - 60) / (1080 * shape_of_screen) + 0.15)
end

local function add(kind, x, y, w, h, c, more)
    local p = { kind, x, y, w, h, c[1], c[2], c[3], (c[4] or 1) * Draw.state.alpha }
    if more ~= nil then
        p.more = more
    end
    table.insert(Draw.state.record, p)
end

local function shape(name, x, y, w, h, c, heading)
    if over then
        add(name, x, y, w, h, c, heading)
    else
        Draw.shape(name, x, y, w, h, c, heading)
    end
end

-- The overlay's typeface: capitals are 0.526 of the size high and start 0.285 below the top.
local CAP, CAP_TOP = 0.526, 0.285
local WEIGHT = { plain = 0, heavy = 1, condensed = 2 }

local function measure(words, cap, face, tracking)
    if not over then
        return Draw.measure(words, Draw.cap_size(cap, face), face, tracking)
    end
    local weight = WEIGHT[face] or 0
    local key = weight .. "|" .. cap .. "|" .. words
    if widths[key] == nil then
        asked[key] = { words, cap, weight }
        return #words * cap * 0.95
    end
    return widths[key]
end

local function text(words, x, y, cap, face, color, align, max_width, tracking)
    if over then
        add("text", x, y, max_width or 0, cap, color, { words, WEIGHT[face] or 0, align })
        return
    end
    Draw.text(words, x, y, { size = Draw.cap_size(cap, face), face = face, color = color, align = align, capline = true,
        max_width = max_width, tracking = tracking })
end

-- A button or key, its middle at y. right: x is its right edge. Returns its width.
local KEYS = { accept = "Enter", back = "Backspace", alt = "Space", extra = "F", tab_left = "Q", tab_right = "E", btn_rs = "J  L" }
local PADS = { accept = "A", back = "B", alt = "X", extra = "Y", tab_left = "LB", tab_right = "RB", btn_rs = "R" }
local INK = { 24, 24, 34 }
local WHITE = { 249, 249, 249 }
local function button(action, x, y, right)
    if not over then
        local name = Parts.BUTTON[action] or action
        local w, h = Draw.button_size(name, 30)
        Draw.icon(name, right and x - w or x, y - h / 2, w, h)
        return w
    end
    local label = (Input.device() == "keyboard" and KEYS or PADS)[action] or "?"
    local cap = #label > 1 and 11.5 or 14
    local w = math.max(30, measure(label, cap, "condensed") + 20)
    local left = right and x - w or x
    add(w == 30 and Input.device() ~= "keyboard" and "circle" or "pill", left, y - 15, w, 30, WHITE)
    text(label, left + w / 2, y - cap / 2, cap, "condensed", INK, "center")
    return w
end

local function fade(x, y, w, h, r, g, b, a1, a2, down)
    local ui = vise.ui
    if ui.draw_rect_gradient(x, y, w, h, r, g, b, a1, r, g, b, a2, down and 1 or 0) then
        return
    end
    for i = 0, 11 do
        local a = a1 + (a2 - a1) * (i + 0.5) / 12
        if down then
            ui.draw_rect(x, y + h * i / 12, w, h / 12, r, g, b, a)
        else
            ui.draw_rect(x + w * i / 12, y, w / 12, h, r, g, b, a)
        end
    end
end

-- Shortens words that are too wide.
local function fit(words, size, weight, room)
    local key = weight .. "|" .. math.floor(size) .. "|" .. math.floor(room) .. "|" .. words
    local short = fitted[key]
    if short == nil then
        short = words
        while #short > 1 and vise.ui.measure_text_px(short == words and words or short .. "...", size, weight) > room do
            short = string.sub(short, 1, #short - 1)
        end
        if short ~= words then
            short = short .. "..."
        end
        fitted[key] = short
    end
    return short
end

-- Draws the collected menu. Called by VISE for every picture on the screen.
function Screen.paint()
    if #pieces == 0 then
        return
    end
    if vise.perf.now_ms() - drawn_at > 250 then
        pieces = {}
        return
    end
    local ui, k = vise.ui, scale
    for key, w in pairs(asked) do
        widths[key] = ui.measure_text_px(w[1], w[2] / CAP * k, w[3]) / k
        asked[key] = nil
    end
    for _, p in ipairs(pieces) do
        local kind, x, y, w, h = p[1], p[2] * k, p[3] * k, p[4] * k, p[5] * k
        local r, g, b, a = p[6] / 255, p[7] / 255, p[8] / 255, p[9]
        if kind == "text" then
            local size, words, weight, align = h / CAP, p.more[1], p.more[2], p.more[3]
            if w > 0 then
                words = fit(words, size, weight, w)
            end
            ui.draw_text_px(x, y - size * CAP_TOP, words, size, r, g, b, a, weight, align == "center" and 1 or align == "right" and 2 or 0)
        elseif kind == "rect" then
            ui.draw_rect(x, y, w, h, r, g, b, a)
        elseif kind == "circle" then
            ui.draw_rect(x, y, w, h, r, g, b, a, w / 2)
        elseif kind == "pill" then
            ui.draw_rect(x, y, w, h, r, g, b, a, 7 * k)
        elseif kind == "fade_right" then
            local back = p.more == 180
            fade(x, y, w, h, r, g, b, back and 0 or a, back and a or 0, false)
        elseif kind == "fade_down" then
            fade(x, y, w, h, r, g, b, a, 0, true)
        elseif kind == "check" then
            ui.draw_line(x + w * 0.14, y + h * 0.54, x + w * 0.4, y + h * 0.8, r, g, b, a, 2.6 * k)
            ui.draw_line(x + w * 0.4, y + h * 0.8, x + w * 0.88, y + h * 0.22, r, g, b, a, 2.6 * k)
        elseif kind == "chevron_left" or kind == "chevron_right" then
            local tip, back = 0.36, 0.64
            if kind == "chevron_right" then
                tip, back = back, tip
            end
            ui.draw_line(x + w * back, y + h * 0.22, x + w * tip, y + h * 0.5, r, g, b, a, 2.2 * k)
            ui.draw_line(x + w * tip, y + h * 0.5, x + w * back, y + h * 0.78, r, g, b, a, 2.2 * k)
        end
    end
end

local ROW, HEAD = 64, 46             -- heights
local TOP, BOTTOM = 232, 936         -- the list's window
local SOFT = { 249, 249, 249, 0.62 }
local FAINT = { 249, 249, 249, 0.38 }
local PINK = { 253, 138, 180 }
local BACK = { 13, 13, 21, 0.9 }

local function ease(a, b, speed, dt)
    return a + (b - a) * (1 - math.exp(-speed * dt))
end

local function safe(what, fn, ...)
    if fn == nil then
        return nil
    end
    local ok, result = pcall(fn, ...)
    if not ok then
        vise.log(string.sub("weapon_loadouts: " .. what .. " failed: " .. tostring(result), 1, 250))
        return nil
    end
    return result
end

function Screen.new(kit)
    local s = {
        blur = false, is_open = false, page = nil, list = {}, at = 1,
        bar_y = nil, scroll = 0, column = 0, slide = 0, slide_dir = 1, fade = 0, time = 0, flash = 0,
        info = nil,            -- function() -> { title, note, chips = { names }, chip = n, state }
        on_opened = nil, on_closed = nil, on_input = nil,
    }

    function s:open()
        kit.focus(self)
    end

    function s:close()
        kit.unfocus(self)
    end

    function s:_opened()
        self.is_open = true
        self.fade = 0
        safe("opening", self.on_opened, self)
    end

    function s:_closed()
        self.is_open = false
        safe("closing", self.on_closed, self)
    end

    -- Rows ------------------------------------------------------------------

    local function can_pick(row)
        return row ~= nil and not row.header
    end

    function s:row()
        local row = self.list[self.at]
        return can_pick(row) and row or nil
    end

    function s:hover()
        safe("the preview", self.page and self.page.on_hover, self.page, self:row())
    end

    -- Asks the page for its rows again and stays on the same one.
    function s:refresh()
        local page = self.page
        if page == nil then
            return
        end
        local old = self:row()
        local keep = page.keep or (old and old.id)
        page.keep, page.dirty = nil, false
        self.list = safe("the list", page.rows, page) or {}
        local y = 0
        for _, row in ipairs(self.list) do
            row.y = y
            y = y + (row.header and HEAD or ROW)
        end
        self.height = y
        self.at = math.clamp(self.at, 1, math.max(1, #self.list))
        for i, row in ipairs(self.list) do
            if keep ~= nil and row.id == keep then
                self.at = i
                break
            end
        end
        if not can_pick(self.list[self.at]) then
            self:move(1, true)
        end
    end

    function s:move(dir, quiet)
        local n = #self.list
        for step = 1, n do
            local i = (self.at - 1 + dir * step) % n + 1
            if can_pick(self.list[i]) then
                self.at = i
                break
            end
        end
        if not quiet then
            self:hover()
        end
    end

    -- Shows a page. dir: 1 goes deeper, -1 goes back, 0 stays.
    function s:go(page, dir)
        if self.page ~= nil then
            self.page.last = self:row() and self:row().id
        end
        self.page = page
        self.at, self.scroll, self.bar_y = 1, 0, nil
        page.keep = page.keep or page.last
        self.slide, self.slide_dir = dir == 0 and 0 or 1, dir or 1
        self:refresh()
        self:hover()
    end

    -- Input -----------------------------------------------------------------

    function s:update(dt)
        self.time = self.time + dt
        self.fade = math.min(1, self.fade + dt * 7)
        self.slide = ease(self.slide, 0, 13, dt)
        self.flash = ease(self.flash, 0, 8, dt)
        local page = self.page
        self.column = ease(self.column, page ~= nil and page.strip ~= nil and COLUMN or 0, 14, dt)
        if page == nil then
            return false
        end
        if page.dirty then
            self:refresh()
        end
        safe("input", self.on_input, dt)

        if Input.pressed("up") then
            self:move(-1)
        elseif Input.pressed("down") then
            self:move(1)
        end
        local row = self:row()
        -- LB or RB with an arrow is a shortcut that closes the menu: it must not change a row too.
        local bumper = Input.held("tab_left") or Input.held("tab_right")
        if row ~= nil and row.side ~= nil and not bumper and (Input.pressed("left") or Input.pressed("right")) then
            self.flash = 1
            safe(row.label, row.side, row, Input.pressed("left") and -1 or 1)
        elseif Input.pressed("tab_left") or Input.pressed("tab_right") then
            local dir = Input.pressed("tab_left") and -1 or 1
            if page.on_tab ~= nil then
                safe("the tab", page.on_tab, page, dir)
            elseif #self.list > 14 then
                for _ = 1, 8 do
                    if (dir < 0 and self.at > 2) or (dir > 0 and self.at < #self.list) then
                        self:move(dir, true)
                    end
                end
                self:hover()
            end
        elseif Input.pressed("accept") then
            if row ~= nil then
                self.flash = 1
                safe(row.label, row.accept, row)
            end
        elseif Input.pressed("alt") then
            safe("the button", page.on_alt, page, row)
        elseif Input.pressed("extra") then
            safe("the button", page.on_extra, page, row)
        elseif Input.pressed("back") then
            if page.on_back ~= nil then
                safe("going back", page.on_back, page)
            else
                return false
            end
        end

        -- The list follows the highlighted row, both glide.
        page = self.page
        if page ~= nil and page.dirty then
            self:refresh()
        end
        local now = self.list[self.at]
        if now ~= nil then
            local window = BOTTOM - TOP
            local goal = self.scroll_goal or 0
            local first = self.at <= 2 and 0 or now.y - ROW
            if now.y + ROW * 2 > goal + window then
                goal = now.y + ROW * 2 - window
            end
            if first < goal then
                goal = first
            end
            self.scroll_goal = math.clamp(goal, 0, math.max(0, (self.height or 0) - window))
            self.scroll = self.bar_y == nil and self.scroll_goal or ease(self.scroll, self.scroll_goal, 18, dt)
            self.bar_y = self.bar_y == nil and now.y or ease(self.bar_y, now.y, 26, dt)
        end
        return true
    end

    -- Drawing ---------------------------------------------------------------

    local function draw_row(row, y, picked, x, long)
        if row.header then
            text(string.upper(row.label), x + 14, y + 20, 12, "condensed", PINK, nil, W - 28, 1.6)
            return
        end
        local mid = y + ROW / 2
        local color = picked and INK or (row.dim and FAINT or WHITE)
        local right = x + W - 18
        if row.side ~= nil and picked then
            shape("chevron_right", right - 16, mid - 9, 18, 18, INK)
            right = right - 24
        end
        if row.value ~= nil and (over or picked or not long) then
            local words = tostring(row.value)
            local width = math.min(measure(words, 14, "plain"), 236)
            text(words, right, mid - 7, 14, "plain", picked and INK or SOFT, "right", 236)
            right = right - width - 12
        end
        if row.swatch ~= nil then
            local side = 26
            Draw.rect(right - side - 2, mid - side / 2 - 2, side + 4, side + 4, picked and INK or { 255, 255, 255, 0.3 })
            Draw.rect(right - side, mid - side / 2, side, side, row.swatch)
            right = right - side - 14
        end
        if row.side ~= nil and picked then
            shape("chevron_left", right - 14, mid - 9, 18, 18, INK)
            right = right - 24
        end
        local left = x + 18
        if row.mark then
            shape("check", left - 4, mid - 10, 20, 20, picked and INK or PINK)
            left = left + 24
        end
        local label = row.label
        if long and not over and #label > (picked and 26 or 16) then
            label = string.sub(label, 1, picked and 24 or 13) .. ".."
        end
        text(label, left, mid - 8, 16, "plain", color, nil, math.max(60, right - left))
    end

    -- Button hints without the kit's outline: that draws every letter five times.
    local function draw_hints(list)
        local x, y = WIDTH - 56, 1016
        local total = 0
        for _, hint in ipairs(list) do
            total = total + measure(hint[2], 14, "heavy") + 62
        end
        shape("fade_right", x - total - 160, 994, 200, 58, BACK, 180)
        Draw.rect(x - total + 38, 994, total + 20, 58, BACK)
        for i = #list, 1, -1 do
            x = x - button(list[i][1], x, y + 7, true) - 8
            text(list[i][2], x, y, 14, "heavy", WHITE, "right")
            x = x - measure(list[i][2], 14, "heavy") - 24
        end
    end

    -- Every category, the current one marked. The game's own drawing has room for fewer letters.
    local function draw_column(strip, a, open, long)
        local left, high = X + 14, 52
        local first, last = 1, #strip.names
        if not over then
            local most = long and 3 or 4
            first = math.clamp(strip.at - 2, 1, math.max(1, #strip.names - most))
            last = math.min(#strip.names, first + most)
        end
        Draw.set_alpha(a * open * open)
        local w = button("tab_left", left, 180)
        button("tab_right", left + w + 10, 180)
        for i = first, last do
            local y = TOP + (i - first) * high
            local on = i == strip.at
            if on then
                Draw.rect(X, y + 2, COLUMN - 26, high - 4, { 255, 255, 255, 0.12 })
                Draw.rect(X, y + 2, 5, high - 4, PINK)
            end
            text(strip.names[i], left, y + high / 2 - 7, 14.5, on and "heavy" or "plain", on and WHITE or SOFT, nil, COLUMN - 84)
            if over then
                text(tostring(strip.counts[i]), X + COLUMN - 40, y + high / 2 - 6, 12, "plain", on and WHITE or FAINT, "right")
            end
        end
        Draw.rect(X + COLUMN - 14, TOP, 2, BOTTOM - TOP, { 255, 255, 255, 0.1 })
        Draw.set_alpha(a)
    end

    local function draw_page(self, on_top)
        local page = self.page
        if page == nil then
            return
        end
        local a = self.fade * self.fade * (3 - 2 * self.fade)
        local X = X + self.column -- the list makes room for the categories
        Draw.set_alpha(a)
        Draw.rect(0, 0, X + W - 60, 1080, BACK)
        shape("fade_down", 0, 0, WIDTH, 210, { 13, 13, 21, 0.75 })
        shape("fade_right", X + W - 60, 0, 230, 1080, BACK)
        if page.strip ~= nil then
            draw_column(page.strip, a, math.clamp(self.column / COLUMN, 0, 1), page.long)
        end
        local x = X + self.slide * self.slide_dir * 46 - (1 - a) * 40
        Draw.set_alpha(a * (1 - self.slide * 0.75))

        text(string.upper(page.title), x + 14, 74, 34, "condensed", WHITE, nil, W - 20, 1.2)
        if page.note ~= nil and (over or page.strip == nil) then
            text(page.note, x + 14, 128, 13, "plain", SOFT, nil, W - 20)
        end
        if page.tabs ~= nil then
            local tx = x + 14
            for i, name in ipairs(page.tabs) do
                local words = string.upper(name)
                local w = measure(words, 15, "condensed", 1)
                text(words, tx, 172, 15, "condensed", i == page.tab and WHITE or FAINT, nil, nil, 1)
                if i == page.tab then
                    Draw.rect(tx, 198, w, 4, PINK)
                end
                tx = tx + w + 26
            end
        elseif page.strip ~= nil then
            text(string.upper(page.strip.names[page.strip.at]), x + 14, 172, 17, "condensed", WHITE, nil, W - 20, 1)
        else
            Draw.rect(x + 14, 176, 64, 4, PINK)
        end

        if self.bar_y ~= nil and #self.list > 0 then
            local y = TOP + self.bar_y - self.scroll
            local grow = self.flash * 5
            Draw.rect(x - grow, y + 2 - grow / 2, W + grow * 2, ROW - 4 + grow, WHITE)
            Draw.rect(x - grow, y + 2 - grow / 2, 5, ROW - 4 + grow, PINK)
        end
        for i, row in ipairs(self.list) do
            local y = TOP + row.y - self.scroll
            local h = row.header and HEAD or ROW
            if y >= TOP - 14 and y + h <= BOTTOM + 14 then
                draw_row(row, y, i == self.at, x, page.long)
            end
        end
        local window = BOTTOM - TOP
        if (self.height or 0) > window then
            local size = window * window / self.height
            Draw.rect(X + W + 12, TOP, 4, window, { 255, 255, 255, 0.1 })
            Draw.rect(X + W + 12, TOP + (window - size) * self.scroll / (self.height - window), 4, size, { 255, 255, 255, 0.5 })
        end

        Draw.set_alpha(a)
        local info = safe("the gun's name", self.info)
        if info ~= nil then
            local center = Screen.center(self.column) * 1080 * shape_of_screen - side
            if info.title ~= nil then
                text(string.upper(info.title), center, 78, 30, "condensed", WHITE, "center", 800, 1.2)
            end
            if info.note ~= nil and (over or page.strip == nil) then
                text(info.note, center, 126, 14, "plain", SOFT, "center", 800)
            end
            local n = info.count or 0
            if n > 1 and n <= 12 then
                for i = 1, n do
                    local on = i == info.at
                    shape("circle", center + (i - (n + 1) / 2) * 26 - (on and 7 or 5), 164 - (on and 7 or 5), on and 14 or 10,
                        on and 14 or 10, on and PINK or { 255, 255, 255, 0.45 })
                end
            end
        end
        if on_top then
            local hints = page.hints or { { "accept", "Select" }, { "back", "Back" } }
            if page.long and not over and hints[1][1] == "tab_right" and page.strip ~= nil then
                hints = table.move(hints, 2, #hints, 1, {}) -- its buttons stand above the categories already
            end
            draw_hints(hints)
        end
        self.pieces = Draw.count()
        Draw.set_alpha(1)
    end

    function s:draw(on_top)
        if not over then
            if on_top then -- under the name keyboard there is no room left for its letters
                draw_page(self, on_top)
            end
            return
        end
        -- The kit keeps the pieces in a list for a moment, on a page as wide as the screen.
        local st = Draw.state
        local backend, width, skipped, count = st.backend, st.width, st.skipped, st.count
        st.backend, st.width, st.skipped, st.record = "record", WIDTH, false, {}
        local ok, why = pcall(draw_page, self, on_top)
        pieces, drawn_at = st.record, vise.perf.now_ms()
        st.backend, st.width, st.skipped, st.count, st.record = backend, width, skipped, count, {}
        Draw.set_alpha(1)
        if not ok then
            error(why, 0)
        end
    end

    return s
end

return Screen
