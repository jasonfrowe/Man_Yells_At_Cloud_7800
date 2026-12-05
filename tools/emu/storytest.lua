-- The story, played by a bot (tools/test_story.sh): the title's STORY, then
-- every step in turn (src/myac.bas storystep) until the mirror opens
-- (the walk home, the night passing, the commute and the clear night play
-- themselves):
--   a cutscene   button 1 now and then (finish a page, turn it)
--   the day job  Cloud Assist (the Konami code), then button 1 at the match
--   the evening  try to log off (it must be refused: the evening's game
--                comes first), then as forumtest.lua: open the release,
--                download it, break the slop ROM, post the review, log off
--   the porch    yell on the beat until the rain, through its pages
--   the storm    wait for the words, then button 1
-- A screenshot a little after each step starts. Prints each step, and
-- "result <last step reached> <frames>".
-- RAM: chap $2715, mus_on $2500, mus_frame $2581, mus_cur $2583, sCTRL $2107.
local fields = {}
for tag, port in pairs(manager:machine():ioport().ports) do
  for name, field in pairs(port.fields) do fields[name] = field end
end
local function m() return manager:machine().devices[":maincpu"].spaces["program"] end
local function snap() manager:machine().screens[":screen"]:snapshot() end
-- each step's kind (storystep): 1 cut, 2 job, 3 forum, 4 porch, 5 storm, 6 mirror
local KIND = {11, 1, 3, 1, 4, 9,
              1, 10, 2, 11, 1, 3, 1, 4, 9,
              1, 10, 2, 11, 1, 3, 1, 4, 5,
              1, 10, 2, 11, 1, 12,
              1, 6, 1, 8, 1, 3, 1, 7}
local SONG = {"porch", "rain", "office", "forum", "mirror", "title", "potluck", "story", "commute"}
local NAME = {"cutscene", "day job", "evening", "porch", "storm", "mirror", "end", "potluck",
              "night passes", "commute", "walk home", "clear night"}
-- ENDING=1: from the first cutscene, skip to after the mirror (it has its
-- own test): the potluck, Sunday's forum, the credits, and the title again
local ending = os.getenv("ENDING")
local KONAMI = {"P1 Up", "P1 Up", "P1 Down", "P1 Down", "P1 Left", "P1 Right", "P1 Left", "P1 Right",
                "P1 Button 2", "P1 Button 1"}
local f, t0, chap, started = 0, 0, -1, false
-- the evening: a queue of presses ("WAIT": half a second), and its phase
local q, qcur, qhold, ph, gl, sw, pt = {}, nil, 0, nil, nil, 0, 0
local function push(list) for _, a in ipairs(list) do table.insert(q, a) end end
function evening(mm, held, dt)
  local ctrl, day = mm:read_u8(0x2107), mm:read_u8(0x2255)
  local idle = #q == 0 and qcur == nil
  if dt == 1 then q, qcur, ph, gl, sw = {}, nil, "try", nil, 0 end
  if ph == "try" and dt == 60 then push({"P1 Button 2"})
  elseif ph == "try" and dt == 150 then
    -- still here, on the list: refused
    if mm:read_u8(0x2715) == chap and ctrl == 0x43 then print(string.format("day %d: log off refused", day)) end
    push({"P1 Button 1", "WAIT", "P1 Button 1"}); ph = "download"
  elseif ph == "download" and idle and ctrl == 0x50 then
    push({"WAIT", "WAIT", "P1 Button 1"}); ph = "play"; pt = dt
  elseif ph == "play" and idle and dt > pt + 10 then
    local pady, bally = mm:read_u8(0xE6), mm:read_u8(0xE9)
    if not gl then
      local want = bally - 11
      if pady < want - 1 then held["P1 Down"] = true elseif pady > want + 1 then held["P1 Up"] = true end
      if day == 3 and mm:read_u8(0xED) >= 16 and dt % 20 == 0 then sw = 1 - sw end
      if mm:read_u8(0xF8) ~= 0 or (day == 2 and mm:read_u8(0x2208) ~= 0) or (day == 3 and mm:read_u8(0x220F) ~= 0) then
        gl = dt; print(string.format("day %d: the slop ROM crashed", day))
      end
    elseif dt == gl + 450 then push({"P1 Button 1"}); ph = "review"
    end
  elseif ph == "review" and idle and ctrl == 0x43 then
    push({"WAIT", "P1 Button 1"}); ph = "posted"; pt = dt
  elseif ph == "posted" and idle and dt > pt + 20 then
    print(string.format("day %d: review posted (%d)", day, mm:read_u8(0x2709 + day - 1)))
    push({"WAIT", "P1 Button 2", "WAIT", "P1 Button 2"}); ph = "leave"
  end
  if qcur == nil and #q > 0 then qcur = table.remove(q, 1); qhold = 0 end
  if qcur then
    qhold = qhold + 1
    if qcur == "WAIT" then if qhold > 30 then qcur = nil end
    else
      if qhold <= 3 then held[qcur] = true end
      if qhold >= 8 then qcur = nil end
    end
  end
  fields["Left Difficulty Switch"]:set_value(sw)
end
emu.register_frame_done(function()
  f = f + 1
  local mm = m()
  local held = {}
  if not started then
    -- the title: STORY is first
    if f >= 160 and f < 164 then held["P1 Button 1"] = true end
    if f == 150 then snap() end
    if f > 170 then started = true end
  else
    local c = mm:read_u8(0x2715)
    if ending and c == 0 and chap == -1 then mm:write_u8(0x2715, 32); c = 32 end
    if c ~= chap then
      chap = c; t0 = f
    end
    -- the step, and its music (a little after it starts: mus_on, mus_cur)
    if f - t0 == 30 then
      local song = mm:read_u8(0x2500) ~= 0 and SONG[mm:read_u8(0x2583) + 1] or "-"
      print(string.format("frame %d: step %d, %s (music: %s)", t0, chap, NAME[KIND[chap + 1]] or "?", song or "?"))
    end
    local k, dt = KIND[chap + 1], f - t0
    if dt == 45 then snap() end
    if k == 1 then
      if dt > 20 and dt % 16 < 3 then held["P1 Button 1"] = true end
    elseif k == 2 then
      local i = (dt - 60) // 12 + 1
      if dt >= 60 and i <= #KONAMI and (dt - 60) % 12 < 4 then held[KONAMI[i]] = true end
      if dt > 600 and dt % 30 < 3 then held["P1 Button 1"] = true end
    elseif k == 3 and chap == 35 then
      -- Sunday: open the first thread, look, back, log off
      if dt >= 60 and dt < 64 then held["P1 Button 1"] = true end
      if dt == 100 then snap() end
      if dt > 120 and dt % 30 < 3 then held["P1 Button 2"] = true end
    elseif k == 3 then
      evening(mm, held, dt)
    elseif k == 9 then
      if dt == 200 or dt == 400 then snap() end
    elseif k == 10 then
      if dt == 150 or dt == 400 then snap() end
    elseif k == 11 then
      if dt == 100 or dt == 400 then snap() end
    elseif k == 12 then
      if dt == 150 or dt == 300 or dt == 500 then snap() end
    elseif k == 8 then
      if os.getenv("PEEK") and dt % 100 == 0 then print(string.format("peek dt %d: pkt %d pkn %d pkbg %02X", dt, mm:read_u8(0x2200), mm:read_u8(0x2202), mm:read_u8(0x2203))) end
      if dt == 200 or dt == 560 or dt == 700 or dt == 760 or dt == 1000 or dt == 1120 then snap() end
      if dt > 1150 and dt % 30 < 3 then held["P1 Button 1"] = true end
    elseif k == 7 or (ending and c == 255) then
      if dt == 60 then
        snap()
        print(string.format("result %d %d", chap, f))
        manager:machine():exit()
      end
    elseif k == 4 then
      if (mm:read_u8(0x2581) & 31) == 0 then held["P1 Button 1"] = true end
      if dt == 600 then snap() end
    elseif k == 5 then
      if dt == 400 or dt == 800 or dt == 1050 then snap() end
      if os.getenv("STORMSNAPS") and dt >= 450 and dt < 560 then snap() end
      if dt > 1060 and dt % 30 < 3 then held["P1 Button 1"] = true end
    elseif k == 6 and ending then
      -- (the intro's cutscene, still up: the step was skipped under it)
      if dt > 20 and dt % 16 < 3 then held["P1 Button 1"] = true end
    elseif k == 6 then
      if dt == 120 then
        snap()
        print(string.format("result %d %d", chap, f))
        manager:machine():exit()
      end
    end
    if dt > 6000 then
      print(string.format("result %d %d (stuck)", chap, f))
      manager:machine():exit()
    end
  end
  for name, field in pairs(fields) do
    if name:match("^P1 ") then field:set_value(held[name] and 1 or 0) end
  end
end)
