-- Flipper Zero: an in-game gadget that "hacks" the game's CCTV camera props and shows their view.
-- K (or LB+RB on a pad) opens it. A game mechanic only: it does nothing outside the game.
local MODELS = {}
for _, s in ipairs({"01a","01b","02a","03a","04a","04b","05a","06a","07a","07b","07c","08a","09a","10a","12a","residential_01a"}) do
  MODELS[#MODELS + 1] = vh.joaat("prop_am_cctv_camera_" .. s)
end
MODELS[#MODELS + 1] = vh.joaat("prop_am_cctv_camprison_01a")
local RANGE, HACK_MS = 60, 2500
local VAULTS = {"des_vaultdoor_001"}
for _, s in ipairs({"01a_1m1_l","01a_1m1_r","01b_1m1_l","01b_1m1_r","02a_2m5_r","02b_2m5_r","03a_l","03a_r","03b_l","03b_r","04a"}) do
  VAULTS[#VAULTS + 1] = "mint_door_vault_" .. s
end
for i = 1, 6 do VAULTS[#VAULTS + 1] = "des_bhf_vault_door_0" .. i end
for i, name in ipairs(VAULTS) do VAULTS[i] = vh.joaat(name) end

local state, found, sel, since, cam = "off", {}, 1, 0, nil
local heading, pitch, fov, origin = 0, -15, 60, nil
local offline, hidden, touched = {}, false, 0  -- offline: cameras you switched off, by position
-- Vault hack: stop the needle inside the green zone three times. Three misses locks you out.
local vault, opened, swings, lockout = nil, {}, {}, 0
local pin, misses, zone, began = 1, 0, 0.4, 0
local WIDTH, SWEEP = {0.18, 0.14, 0.10}, {1500, 1250, 1000}  -- per pin: zone size, ms per pass
local function newPin()
  zone, began = 0.1 + math.random() * (0.8 - WIDTH[pin]), vh.ticks()
end
local function needle()
  local t = (vh.ticks() - began) / SWEEP[pin] % 2
  return t < 1 and t or 2 - t
end
local function findVaults()
  local p = vh.native("ENTITY::GET_ENTITY_COORDS", vh.native("PLAYER::PLAYER_PED_ID"), true)
  local doors = {}
  for _, model in ipairs(VAULTS) do
    local obj = vh.native("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", p, 5.0, model, false, false, false)
    if obj and obj ~= 0 and not opened[obj] then doors[#doors + 1] = obj end
  end
  return #doors > 0 and doors or nil  -- every leaf in reach opens together
end

local IDLE_MS = 15000  -- the gadget puts itself away after this long untouched
local function id(c) return string.format("%.0f,%.0f,%.0f", c.pos.x, c.pos.y, c.pos.z) end

local function scan()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  local p = vh.native("ENTITY::GET_ENTITY_COORDS", me, true)
  local seen = {}
  found = {}
  -- Each search returns one camera per model, so look from several points around you.
  for _, o in ipairs({{0,0},{30,0},{-30,0},{0,30},{0,-30},{21,21},{-21,21},{21,-21},{-21,-21}}) do
    local from = {x = p.x + o[1], y = p.y + o[2], z = p.z}
    for _, model in ipairs(MODELS) do
      local obj = vh.native("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", from, 30.0, model, false, false, false)
      if obj and obj ~= 0 and not seen[obj] then
        seen[obj] = true
        local c = vh.native("ENTITY::GET_ENTITY_COORDS", obj, true)
        local d = math.sqrt((c.x - p.x)^2 + (c.y - p.y)^2 + (c.z - p.z)^2)
        if d <= RANGE then found[#found + 1] = {obj = obj, pos = c, dist = d} end
      end
    end
  end
  table.sort(found, function(a, b) return a.dist < b.dist end)
  vault = findVaults()
  sel = vault and 0 or 1
end

local function aim()
  vh.native("CAM::SET_CAM_ROT", cam, {x = pitch, y = 0.0, z = heading % 360}, 2, true)
  vh.native("CAM::SET_CAM_FOV", cam, fov + 0.0)
end

local function leave()
  if cam then
    vh.native("CAM::RENDER_SCRIPT_CAMS", false, false, 0, true, false, 0)
    vh.native("CAM::DESTROY_CAM", cam, false)
    cam = nil
  end
end

local function connect()
  local c = found[sel]
  if not c or not vh.native("ENTITY::DOES_ENTITY_EXIST", c.obj) then state = "list"; return scan() end
  heading, pitch, fov = vh.native("ENTITY::GET_ENTITY_HEADING", c.obj) + 180, -15, 60
  local r = math.rad(heading)
  origin = {x = c.pos.x - math.sin(r) * 0.5, y = c.pos.y + math.cos(r) * 0.5, z = c.pos.z - 0.2}
  cam = vh.native("CAM::CREATE_CAMERA", vh.joaat("DEFAULT_SCRIPTED_CAMERA"), true)
  if not cam or cam == 0 then cam, state = nil, "list"; return vh.notify("Flipper: the camera did not open") end
  vh.native("CAM::SET_CAM_COORD", cam, origin, false)
  aim()
  vh.native("CAM::SET_CAM_ACTIVE", cam, true)
  vh.native("CAM::RENDER_SCRIPT_CAMS", true, false, 0, true, false, 0)
  state = "view"
end

local KEYS = {up = "UP", down = "DOWN", left = "LEFT", right = "RIGHT", ok = "ENTER", back = "BACK", zin = "Z", zout = "X", toggle = "K", power = "G", hide = "H"}
local PAD = {up = "up", down = "down", left = "left", right = "right", ok = "a", back = "b", zin = "rt", zout = "lt"}
local was = {}

local function draw()
  local d, now = vh.draw, vh.ticks()
  if state == "view" then
    if offline[id(found[sel])] then
      d.rect(0, 0, 1, 1, 0x050505FF)
      d.text("NO SIGNAL", 0.5, 0.45, 0.07, 0xFF8200FF, 1, 1)
      d.text("CAM " .. sel .. " is switched off.  G turns it back on.", 0.5, 0.54, 0.024, 0xFFFFFFFF, 1)
    end
    if hidden then return end
    d.rect(0, 0, 1, 0.07, 0x000000B0)
    d.rect(0, 0.93, 1, 0.07, 0x000000B0)
    if now // 600 % 2 == 0 then d.rect(0.03, 0.028, 0.009, 0.016, 0xFF2020FF) end
    d.text("REC   CAM " .. sel .. " / " .. #found, 0.046, 0.022, 0.028, 0xFFFFFFFF, 0)
    d.text("Arrows look   Z/X zoom   Enter next   G on/off   H hide text   Back exit", 0.5, 0.95, 0.024, 0xFFFFFFFF, 1)
    return
  end
  d.gradient(0.74, 0.5, 0.23, 0.44, 0xFF8200FF, 0xD96A00FF, false, 0.025)
  d.text("FLIPPER ZERO", 0.855, 0.515, 0.024, 0x1A1000FF, 1, 1)
  d.rect(0.755, 0.55, 0.2, 0.32, 0x1A1000FF)
  local orange = 0xFF9A1FFF
  if state == "crack" then
    d.text("VAULT  pin " .. pin .. " / 3", 0.855, 0.58, 0.026, orange, 1)
    d.rect(0.765, 0.67, 0.18, 0.04, 0x4A2A00FF)
    d.rect(0.765 + 0.18 * zone, 0.67, 0.18 * WIDTH[pin], 0.04, 0x30D060FF)
    d.rect(0.765 + 0.18 * needle() - 0.0015, 0.655, 0.003, 0.07, 0xFFFFFFFF)
    d.text("Misses " .. misses .. " / 3", 0.855, 0.76, 0.022, orange, 1)
    d.text("Enter stop  Back quit", 0.855, 0.895, 0.02, 0x1A1000FF, 1)
    return
  end
  if state == "list" and vault then
    if sel == 0 then d.rect(0.76, 0.833, 0.19, 0.032, orange) end
    d.text(vh.ticks() < lockout and "VAULT  locked out" or "HACK VAULT DOOR", 0.767, 0.835, 0.022, sel == 0 and 0x1A1000FF or 0x30D060FF, 0)
  end
  if state == "hack" then
    local done = math.min(1, (now - since) / HACK_MS)
    d.text("Hacking CAM " .. sel .. "...", 0.855, 0.66, 0.024, orange, 1)
    d.rect(0.775, 0.71, 0.16, 0.022, 0x4A2A00FF)
    d.rect(0.775, 0.71, 0.16 * done, 0.022, orange)
  else
    d.text(#found > 0 and "CCTV in range" or "No cameras nearby", 0.765, 0.56, 0.022, orange, 0)
    local first = math.max(1, sel - 5)
    for i = first, math.min(#found, first + 6) do
      local y = 0.6 + (i - first) * 0.037
      if i == sel then d.rect(0.76, y - 0.003, 0.19, 0.034, orange) end
      d.text(string.format("CAM %d    %d m   %s", i, math.floor(found[i].dist), offline[id(found[i])] and "OFF" or ""), 0.767, y, 0.022, i == sel and 0x1A1000FF or orange, 0)
    end
  end
  d.text("Enter view  G on/off  K close", 0.855, 0.895, 0.02, 0x1A1000FF, 1)
end

vh.on_frame(function()
  for obj, sw in pairs(swings) do  -- doors swinging open
    local t = math.min(1, (vh.ticks() - sw.start) / 2500)
    if vh.native("ENTITY::DOES_ENTITY_EXIST", obj) then
      vh.native("ENTITY::SET_ENTITY_HEADING", obj, (sw.from + 100 * t) % 360)
    end
    if t >= 1 then swings[obj] = nil end
  end
  local pad = vh.pad() or {}
  local press, held = {}, {}
  for what, key in pairs(KEYS) do
    local v = PAD[what] and pad[PAD[what]]
    local down = vh.key_down(key) or v == true or (type(v) == "number" and v > 0.5)
    if what == "toggle" then down = down or (pad.lb and pad.rb) or false end
    held[what], press[what], was[what] = down, down and not was[what], down
  end
  if state == "off" then
    if press.toggle then state, hidden, touched = "list", false, vh.ticks(); scan() end
    return
  end
  vh.block_input("pad")
  for _, k in pairs(KEYS) do vh.block_input(k) end

  for _, down in pairs(held) do
    if down then touched = vh.ticks() end
  end
  if press.toggle then leave(); state = "off"; return end
  if state == "list" and (press.hide or vh.ticks() - touched > IDLE_MS) then state = "off"; return end
  -- Switch the chosen camera off or on. Pad: D-pad right in the list, Y while watching.
  local power = press.power or (state == "list" and press.right) or (state == "view" and pad.y and not was.y)
  was.y = pad.y
  if power and found[sel] and state ~= "hack" then
    local key = id(found[sel])
    offline[key] = not offline[key] or nil
    vh.notify("Flipper: CAM " .. sel .. (offline[key] and " switched off" or " back on"))
  end
  if state == "view" and press.hide then hidden = not hidden end
  if state == "list" then
    if press.back then state = "off"; return end
    local low = vault and 0 or 1
    if #found >= low then
      if press.up then sel = sel > low and sel - 1 or #found end
      if press.down then sel = sel < #found and sel + 1 or low end
      if press.ok then
        if sel > 0 then state, since = "hack", vh.ticks()
        elseif vh.ticks() >= lockout then state, pin, misses = "crack", 1, 0; newPin() end
      end
    elseif press.ok then scan() end
  elseif state == "hack" then
    if press.back then state = "list"
    elseif vh.ticks() - since >= HACK_MS then connect() end
  elseif state == "crack" then
    if press.back then state, touched = "list", vh.ticks()
    elseif press.ok then
      local at = needle()
      if at >= zone and at <= zone + WIDTH[pin] then
        if pin < 3 then pin = pin + 1; newPin()
        else
          for _, obj in ipairs(vault) do
            opened[obj] = true
            vh.native("ENTITY::FREEZE_ENTITY_POSITION", obj, true)
            vh.native("ENTITY::SET_ENTITY_COLLISION", obj, false, false)
            swings[obj] = {from = vh.native("ENTITY::GET_ENTITY_HEADING", obj), start = vh.ticks()}
          end
          vh.notify("Flipper: vault unlocked")
          state = "off"
          return
        end
      else
        misses = misses + 1
        if misses >= 3 then
          lockout, state, touched = vh.ticks() + 20000, "list", vh.ticks()
          vh.notify("Flipper: alarm lock, try again in 20 seconds")
        end
      end
    end
  elseif state == "view" then
    if press.back then leave(); state = "list"
    elseif press.ok then leave(); sel = sel % #found + 1; connect()
    else
      if held.left then heading = heading + 0.8 end
      if held.right then heading = heading - 0.8 end
      if held.up then pitch = math.min(30, pitch + 0.6) end
      if held.down then pitch = math.max(-70, pitch - 0.6) end
      if held.zin then fov = math.max(20, fov - 0.8) end
      if held.zout then fov = math.min(70, fov + 0.8) end
      aim()
    end
  end
  draw()
end)

vh.on_unload(leave)
