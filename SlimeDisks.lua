-- Makes two SlimeOS install floppies. Run: SlimeDisks
local BUILD = "11"
local DATA = {
{
{"startup.lua", [=[
-- SlimeOS 3.0 floppy installer (disk 1)
local BUILD = "11"
-- name on floppy, target path, size, adler32, disk number
local FILES = {
  {"System", "System Folder/System", 106163, 4011226734, 1},
  {"Loader", "SlimeOS.lua", 27653, 598001950, 2},
  {"Finder", "System Folder/Finder", 9306, 2151684815, 2},
  {"Imagewriter", "System Folder/Imagewriter", 1475, 2720265229, 2},
  {"Updater", "System Folder/System Update", 16120, 3258700604, 2},
}
local STAGE, HOME = ".slimeinstall", "SlimeOS"
-- Platinum (Mac OS 9 style) interface, 51x19 color terminal
local ui = {}
local W, H = term.getSize()
assert(term.isColor() and W >= 51 and H >= 19, "An Advanced Computer is required")
local PAL = { [colors.white] = 0xFFFFFF, [colors.black] = 0x000000, [colors.lightGray] = 0xDDDDDD,
  [colors.gray] = 0x808080, [colors.lightBlue] = 0x7070B4, [colors.blue] = 0x5555C0,
  [colors.cyan] = 0xAAAAEE, [colors.lime] = 0x55CC33, [colors.green] = 0x115533 }
local saved = {}
for c, rgb in pairs(PAL) do
  saved[c] = { term.getPaletteColour(c) }
  term.setPaletteColour(c, rgb)
end
function ui.close()
  for c, v in pairs(saved) do term.setPaletteColour(c, v[1], v[2], v[3]) end
  term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
  term.clear() term.setCursorPos(1, 1)
end

local function put(x, y, s, fg, bg)
  term.setCursorPos(x, y) term.setTextColor(fg or colors.black)
  term.setBackgroundColor(bg or colors.lightGray) term.write(s)
end
local function box(x, y, w, h, bg)
  for i = y, y + h - 1 do put(x, i, string.rep(" ", w), colors.black, bg) end
end

-- 12x12 pixel icons drawn with 2x3 block characters (two colors per cell)
local KEY = { k = colors.black, w = colors.white, l = colors.lightGray, g = colors.gray,
  b = colors.blue, c = colors.cyan, m = colors.lime, d = colors.green }
local ICON = {
  floppy = { "kkkkkkkkkkk.", "kbbwwwwggbkk", "kbbwwwwggbbk", "kbbwwwwggbbk", "kbbwwwwwwbbk",
    "kbbbbbbbbbbk", "kbbbbbbbbbbk", "kbwwwwwwwwbk", "kbwggggggwbk", "kbwwwwwwwwbk",
    "kbwggggggwbk", "kkkkkkkkkkkk" },
  slime = { "............", "..dddddddd..", ".dmmmmmmmmd.", "dmmmmmmmmmmd", "dmkkmmmmkkmd",
    "dmkkmmmmkkmd", "dmmmmmmmmmmd", "dmmmmmmmmmmd", "dmmmmmkkmmmd", "dmmmmmmmmmmd",
    ".dmmmmmmmmd.", "..dddddddd.." },
}
local function icon(name, x, y)
  local art = ICON[name]
  for cy = 0, 3 do
    for cx = 0, 5 do
      local px, count = {}, {}
      for i = 0, 5 do
        local ch = art[cy * 3 + math.floor(i / 2) + 1]:sub(cx * 2 + i % 2 + 1, cx * 2 + i % 2 + 1)
        local c = KEY[ch] or colors.white
        px[i + 1], count[c] = c, (count[c] or 0) + 1
      end
      local a, b
      for c, n in pairs(count) do
        if not a or n > count[a] or (n == count[a] and c < a) then a, b = c, a
        elseif not b or n > count[b] then b = c end
      end
      b = b or a
      local last = (px[6] == a) and a or b
      local bits, v = 0, 1
      for i = 1, 5 do
        local c = (px[i] == a or px[i] == b) and px[i] or a
        if c ~= last then bits = bits + v end
        v = v * 2
      end
      put(x + cx, y + cy, string.char(128 + bits), last == a and b or a, last)
    end
  end
end

local X, Y, WW, WH = 4, 3, 45, 15
local function window(title)
  box(1, 2, W, H - 1, colors.lightBlue)
  box(1, 1, W, 1, colors.lightGray)
  put(2, 1, "\7", colors.green)
  put(5, 1, "File  Edit  View  Special  Help")
  local t = textutils.formatTime(os.time(), true)
  put(W - #t, 1, t)
  box(X + 1, Y + 1, WW, WH, colors.gray)
  box(X, Y, WW, WH, colors.lightGray)
  put(X, Y, string.rep(string.char(140), WW), colors.gray)
  put(X + 1, Y, "\4", colors.black, colors.white)
  put(X + WW - 3, Y, "\8", colors.black, colors.white)
  local s = " " .. title .. " "
  put(X + math.floor((WW - #s) / 2), Y, s)
end

-- page = { title, icon, head, lines, progress, status, buttons = { "Cancel", "Install" } }
-- the last button is the default one
local spots = {}
function ui.show(p)
  window(p.title)
  box(X + 2, Y + 2, WW - 4, 9, colors.white)
  icon(p.icon or "floppy", X + 4, Y + 3)
  put(X + 12, Y + 3, p.head or "", colors.black, colors.white)
  for i, line in ipairs(p.lines or {}) do put(X + 12, Y + 4 + i, line, colors.gray, colors.white) end
  if p.progress then
    local bw = WW - 8
    local n = math.floor(bw * math.min(1, p.progress) + 0.5)
    put(X + 4, Y + 8, string.rep(" ", bw), colors.black, colors.lightGray)
    put(X + 4, Y + 8, string.rep(" ", n), colors.white, colors.blue)
    put(X + 4, Y + 9, p.status or "", colors.black, colors.white)
  end
  spots = {}
  local x = X + WW - 2
  local list = p.buttons or {}
  for i = #list, 1, -1 do
    local label = "  " .. list[i] .. "  "
    x = x - #label
    local def = i == #list
    local bg = def and colors.blue or colors.white
    put(x, Y + 12, label, def and colors.white or colors.black, bg)
    put(x, Y + 13, string.rep(string.char(131), #label), colors.gray, colors.lightGray)
    spots[#spots + 1] = { x1 = x, x2 = x + #label - 1, i = i }
    x = x - 3
  end
end

-- returns the button number, or nil when check() became true
function ui.wait(page, check)
  ui.show(page)
  local n = #(page.buttons or {})
  while true do
    if check and check() then return nil end
    local ev, a, b, c = os.pullEvent()
    if ev == "mouse_click" and a == 1 then
      for _, s in ipairs(spots) do
        if c == Y + 12 and b >= s.x1 and b <= s.x2 then return s.i end
      end
      if c == Y and b == X + 1 then return 1 end
    elseif ev == "key" and (a == keys.enter or a == keys.numPadEnter) and n > 0 then
      return n
    elseif ev == "key" and a == keys.backspace and n > 0 then
      return 1
    end
  end
end

local function adler(s)
  local a, b = 1, 0
  for i = 1, #s do a = (a + s:byte(i)) % 65521 b = (b + a) % 65521 end
  return b * 65536 + a
end
local function read(p)
  if not fs.exists(p) or fs.isDir(p) then return nil end
  local h = fs.open(p, "rb")
  if not h then return nil end
  local d = h.readAll() h.close()
  return d or ""
end
local function write(p, d)
  local h = assert(fs.open(p, "wb"), "Cannot write " .. p)
  h.write(d) h.close()
  assert(read(p) == d, "Write check failed: " .. p)
end

local function findDisk(n)
  for _, side in ipairs(peripheral.getNames()) do
    if peripheral.getType(side) == "drive" and disk.hasData(side) then
      local m = disk.getMountPath(side)
      if m and read(fs.combine(m, "SlimeOS.disk" .. n)) == BUILD then return m, side end
    end
  end
end
local TITLE = "SlimeOS Installer"
local function waitDisk(n)
  local m, side
  local pick = ui.wait({ title = TITLE, head = "Insert disk " .. n .. " of 2",
    lines = { "Put \"SlimeOS " .. n .. "/2\"", "into the disk drive." }, buttons = { "Cancel" } },
    function() m, side = findDisk(n) return m ~= nil end)
  if pick then return nil end
  return m, side
end

local function run()
  if ui.wait({ title = TITLE, icon = "slime", head = "Welcome to SlimeOS 3.0",
    lines = { "Build " .. BUILD .. " will be installed", "on this computer, in /" .. HOME .. ".",
    "Your documents are kept." }, buttons = { "Quit", "Install" } }) == 1 then return false end
  assert(not fs.exists(HOME) or fs.isDir(HOME), "A file named SlimeOS is in the way")
  if fs.exists(STAGE) then fs.delete(STAGE) end
  local need, total, done = 8192, 0, 0
  for _, f in ipairs(FILES) do need, total = need + f[3], total + f[3] end
  assert(fs.getFreeSpace("") >= need, "Need " .. math.ceil(need / 1024) .. " KB free")
  fs.makeDir(STAGE)

  -- copy and verify everything before touching the old system
  for n = 1, 2 do
    local m, side = waitDisk(n)
    if not m then return false end
    for _, f in ipairs(FILES) do
      if f[5] == n then
        ui.show({ title = TITLE, head = "Reading disk " .. n .. " of 2",
          lines = { "Do not remove the disk." }, progress = done / total, status = "Copying " .. f[1] })
        local d = read(fs.combine(m, f[1]))
        assert(d and #d == f[3] and adler(d) == f[4], f[1] .. " is damaged")
        write(fs.combine(STAGE, f[1]), d)
        done = done + f[3]
        sleep(0.2)
      end
    end
    disk.eject(side)
  end

  ui.show({ title = TITLE, icon = "slime", head = "Installing...",
    lines = { "Almost done." }, progress = 1, status = "Updating System Folder" })
  fs.makeDir(HOME .. "/System Folder")
  for _, f in ipairs(FILES) do
    local target = fs.combine(HOME, f[2])
    if fs.exists(target) then fs.delete(target) end
    fs.move(fs.combine(STAGE, f[1]), target)
  end
  fs.delete(STAGE)
  -- user data: create only if missing
  for name, id in pairs({ ["Note Pad File"] = "notepad", ["Clipboard File"] = "clipboard",
      ["Scrapbook File"] = "scrapbook" }) do
    local p = HOME .. "/System Folder/" .. name
    if not fs.exists(p) then write(p, "--builtin:" .. id .. "\n") end
  end

  local boot = 'local ok, err = pcall(shell.run, "/SlimeOS/SlimeOS.lua")\n'
    .. 'if not ok then printError(err) end\n'
    .. 'print("SlimeOS stopped. Type reboot to start it again.")\n'
  local stub = '-- SlimeOS startup\nshell.run("/SlimeOS_Boot.lua")\n'
  write("SlimeOS_Boot.lua", boot)
  local old = read("startup.lua")
  if old and old ~= stub and not old:find("SlimeOS_Boot.lua", 1, true) then
    local b, i = "startup.lua.slimeos-backup", 1
    while fs.exists(b) do b, i = "startup.lua.slimeos-backup-" .. i, i + 1 end
    fs.move("startup.lua", b)
  end
  write("startup.lua", stub)
  return true
end

local ok, res = pcall(run)
if fs.exists(STAGE) then fs.delete(STAGE) end
if ok and res then
  pcall(ui.wait, { title = TITLE, icon = "slime", head = "Installation complete",
    lines = { "Take the disks out and", "restart the computer." }, buttons = { "Restart" } })
  ui.close()
  os.reboot()
elseif ok then
  ui.close()
  print("Installation cancelled.")
else
  pcall(ui.wait, { title = TITLE, head = "Installation failed",
    lines = { tostring(res):sub(-31), "Run the installer again." }, buttons = { "OK" } })
  ui.close()
  printError(tostring(res))
end
]=]},
{"System", [=[
-- SlimeOS System 3.0 build 11
return {
{".slimeos/lib/proc.lua", 23929, 93174205, [==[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]==]},
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/notepad.lua", 6646, 57519331, [==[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]==]},
{".slimeos/lib/apps/settings.lua", 8921, 1408218779, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 21180, 3793821019, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10248, 1646496642, [==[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]==]},
{".slimeos/lib/menudata.lua", 2036, 3766927851, [==[hVVNb9QwEP0rVs5RpVIB4pBD2S2oQltWbFshDkhOMmXNOnHkj01Dtf+diSexEzaoPVR+k/dmxvPhlargkvHs5UWUWWKkqCBJJc9BZgljLEmfszdpm12lwkJlkMYLmyU8V84mqYVnBNc9YPd7YdhKVY2zoJNT+mKgyax2gEfibbX6pXllktS4fPSE0YvR0QrPTnKrvN5/NnvQUhWHkbIb8ekU/G6ctJh2KfjMc+WMCK43PWBbybs+uai9UxbmCdVoaXg5CnsC2yIOGVlRHEQvGjIacSAUmje5UjHnYJgE3nUGCzovhaqtVjJUgyAGr0EG7yUcRRGjrwleXFzE+J1xTckthPg+FHvwRs88zdvjZRqM5To09RvBmeO9s6Vq69gLbPsaDcFnP0JPQk4m6BMiP0RvcYjezYdINRB8ffXnGqA0w4cxKvY1JHXjzwPLTKpSQ0txh6ZB6yMHLn7vQ8/4SpY4C1PFYPmPxvBjLKk/H6DLkp+7oOhTncxu6Ropikkj1tFA0nWQIjfouBQ8NHjDD8CuybLAFfWTGqmfwbJbj8n77XJBcUFzHjdqi0386PFAtpqbfbIwIYVUJtxlRWDQtCL69zQu5YyJV5CL7EaLOvR3S2Cg0aeFROA3FHEmCNCVb2IvvDlMJU3ROJX9HPmpvLw8H0tXl6GkD/5Mvn9MJuN49sTR1eOjuHIhqe9BWKimi3XqQdj1/kz01TK94SZO0pYACR6jQIo4GrgfWIJJI3beQJ0g5fXSJcxetd5RWHPVshUacsV1GUt6FNDGkj4iopK+Py8pUfv/OLH4zI2u847dejjk/yTqEuICTWU1r2Aiu/Pwddn0HUTZ2sPXZUb8mcp2Hr4uO+CnieyLh//IxvKZBgrBZazgjgz0k3uFRfwwL2IhgdeuiWuFEB/1+FBWje1oecfV6C3snvYZ/zRYp2vG/wI=]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 44753, 4157991383, [==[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]==]},
{".slimeos/lib/vfs.lua", 9377, 1015314032, [==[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]==]},
{".slimeos/lib/wm.lua", 7755, 2941537447, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4863, 3159037357, [==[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]==]},
{"SlimeOS.lua", 90259, 4177685644, [==[7L1pW9vKsjD6Pb9Cx5x1r7RoHA9gIETZl8wzSUhWBmDn0WTjYGxHtrGdXPLbbw09SjKQtfZ5v9zzPAmWWj1UV1dXV3VXVw1GSTTwktFglHuhN83y83p/8oBe4Z/1Pstv9bvecDSVmeGffvEDb3qaDb0sz+Gldjjon2cHh16efZ/182ziRbJMMjofz6BOj54HsoH+MBrUa8JrBF42TG99fVI/fPns1aODw68v7j8M/e5smEz7o6EfDAjWF+HPfBZ2o8Eku+SUbCjymTiPxmHtuNlsw//d42ajCb+b8L9z3Gzh8zakbcEvPreOd5vHu+3jXUhsQmKjAf9b8B8KN6BQAwo1sMDO8dbucRuqa8HXVuN4Fx6bO8e7O/CDZXaPNzePNzvHm9vHu53jnebxzvZxZ/d4p3W8s3m8Aw9bx9vt4214gNwtqL21ddzZOt5pH3d2jrcbx9vN4+3W8fbm8TZk7Bxv7Ry3N493G8c7O8ed7eOdznGnc7wNOaHWxnGnddzBKiB187i9ddzuHO/CA8DS2qyJ2nGr3T5uATCtTfiFelqtXfjdhl/4v7kD//G9Cb9bx62tBvxCni14hxpbLXiGjrY2IR2qbEH9rRb+wvsW1LcF75tYD+SHhlvtFjzD/y3438L6CA9N6HYLUN8C1LcA1S3EKmC5hajfhWwwHC0cCkBkC4aqBchswXC0cMigM81deG5gfkiHUWjhiABmm4DxVgtBxTJQD2C+1cC2ADwYiRaMTRMGtAXjBL1qdgiRTUA/jB9gFfC2uV0TPy+7QHT9sCnWgFzTkQdEc5QN70xmsd8X/eAkzGf6BYlREZ/3oj4d9XqDzA9e1IH8kPTxYe9FPcrPszQc9gdeoUC3PwDy9qeSbrMLcRFOj5onYnrUOsHJlF2EYe0sW9Zo8kACvMPrpJ73e6fTB9N8gBPFSdwfTD2VG2GYHrVP6F3BcYFQeBlMDq8IGiZarX6dje2GZW5P1qZ6m2fTWT70pvksK1VyPppNsq/JoJ+c1RwgoEUnY3Ia5bUI4EKUcQuIgxCxf3GCfaS6ZVs0tTFhTya8wJfAD24xIqOw9i4bZBFkatcbNU5Mwlpr13uYJV6rI5PSsOYnAVBgx3udnc/SfOk9GyZ1+TULu5M6MKS4P8z8Gkyf2/UJ8q3RpCYHrIv92AMi4deeOA3H8DCwOJIEcHKaDQAu6CA91XvZ9N1sOOwPe2/yUS+Pzn0kpgDQ0aNc0+U4808DwMxkmkMuxl63ANFpQEMJeGAA+mGXSkMuaOBhP/e7AXJhAJIzfBNnYoBAC/lfpmuaPPeHgSScoWLgUFu26E+mE/gGSfDan2Ddw4CAkj2UNCQrHCGko3E29IeiltdUnSNvdZGeGEvsjep5FqX7g0Gg3pPBaJKpSnq07iCCxsEvF0GVFX8XMUznxh5O7Bwn9hjn9ffQ/77OZevxcgqViTwI/uhsbbWae3Hox+vf5ZtNaNMRF/HXxkG9XrtTq9d1UvwnZG93oBwWAGD7NBh9gJGhG4TnMCAIxkRMvT7Mq3HUzyf+OMv749Msj4guXkfn2cQPAk1WM+AKjAg343tAgZgiVmbUEM6jNO9fZLI1KjwXC1k47U/OsNir0Ww4fRNNT7nsnMouFN1Y1LUA8uvzgH0Lp9ghQrqq59lDJE9FOXabS/Gj0Oazh9zYkqs7C394inJjGOsz9ea59LwfZoDk29M8mpzKSXmfk9JscjYdjb+mcX0aD+S3B/wNaCQbR6n14SF/GOcZ9NAkP+LkSZJH43g0OrM+PRajkEQbAP6w/yNTosWT8KcUKZ7ac9GacECctVogaopX3B70Y80v1DR75j8X9XpdcYdoMsnyqT8YRSksCVSdqvmpeA4w1gezCCud1sTXR6//wgkA7XWz4QUQSuBjVYg1Xf+T+iD6sYS5h1+47XE4jeJBVh9HyZlvta1ZlZX2DEpy7tmQ8o9FU4zrQ9OUNUgvwmc+TMJRnqluvhSvxGtxIN7Ql+Vkmp3XxEPxQn5+K96JQ/FefBB/iY/ik/gsvoivImqIqCmilojaWKzXXdSgildiJB7LctGmiLbw20V3UhP3RSb2xQvRVV87ItoW0Q5mmJ9j2SfirXgjXkIrH6jepnivcJGPEsyHvzXIB2UPIHO0o+raFVEEIw3SwIv6JJs+Qqn1KcyQAazWGmFDEcWywPNQcwFkmzUcRYWNKBFRqtaFiZrh4jnOhyjhCfE8jGyURllYezCaDVLid5PoIvOA0SAh3PFsjhPF2NhseDYczaVsrVvthlGmquuFownyUBhJajU6ironOOGj3ga/3N1yODOCwh/CqAczfy3avbvDOaLdI3hbb8KXTE1X1WY/lIRXi8bjyW1Y92FeRXlag3H+DCMNKN4CZAe30tGtjQ0PM0Gl0dQbANdChggteADnLL0DLHo+xAkBAgcQdBf45NQDYYL41Fk2hrVkOFhimfPsfJQv5cp/f//wUVg7nU7Hkzu3b+fRvN7rT09nMZTMk9Fwmg2nOLVuD3m5b7bb27fVRD2P+sPbs3EaTbPbBH9NVrr/5s1h+HMyy7vhz9oh/NQESKqN7W0BKgGoDts7jealOJ9N+glkeIW/3ptBtMzymmiDprAjmp3NRnu3s7u9cyn6w8kUaCHLIe8z9Yw1bu82RLuzubOzs9vYgoxRPJpNIdM+/tZEZ7Pdxj9bW9s7O51LkWYX/SSbQIaH/ARZtne2xWZra3tzByRxyKNZGwKungGo3WYTINvZ7GyCCL4J+RAFsBgNsT1Szrw3+FYTm+3OzqZo7TTaHdBOmq1LARhJZoMIJjzkfaBfamKr0YYO7HYaOzsgcANGiOIwE/5Cq50tqGl3dwtAAwXr8lKiN4mS00yArJACTfOss1W8B/sPnj4KKdOtAhudzM79abaYBrfkyrMQS1zqb3laiMfPuNwvQn/hLPf4AUR4tcYvQ3+5vrBW/FtqLizlsr64hakFCLpRf+D3U0FQeNFOPRogJ0eKOeqnJyTLq9lKeUh3aArQFANWZotdmkZQHmpMR8NM9ys5hUkuYIKHOCV8QgbWL2r/D/ADyF29MtxSSgCVd2a4AhzqZDhkSyNoRi3eAIGgkqaikaxFF+fCFR0ZZllq9QPKa6gdQNwOMyiQWZKDyW4l1DFriH8sfqVBxMlf2dXa0/fv33j9iQdSCS5uab0m2wNehJznPBr2u9kEOe5y4s2RMWEy8AKHNwGmRmcT4Fln0D6qXNDsXOFvlg9CZEJ3ejjQzAf/G3SHGoqLqoF/TUMYNuDJ2XiUnPq12TSh7/8XZA9pQFV18/4wjDr1BISkafaxPwSu6P88g9+whpSAgq+Y9qeDLLRJbgF60/S0fh4tgNTosQsw577/tj7faHWC260ggJmyJeZhqwNKy5a45QE/fQj8MtTL21eRBF5yB6nWb4mWqD2UHBmnEAAraH9mUo8HICGol/lpf8qjeAmDbo1Z+BMxA/+FHjyBnYP/l7dozOq4GQTI8XVOEICifBmiZgm1Obrzkzqg6imU8rML4OkCs+fZJJAzPxXfRjEOmhKwCY4AGAF0FOgEvtaxFWyGaAWSvdJMHI39+ekycLqBqgUOCCokcjywMuhGgBVDfneCUAW4TBbVZI8AIeh/8Yr1dTJLgI1PaoX5AWDUXo88WL6GGYM2HRlq1ESsOoADFgIulBLlB8gUajXMgckEOqjKDADOGOzABIRcjQlZE6YBA8iAifu14yFKHsTCgKKQao+HODOIXIEcPP+PdD3gvzWqXdcr6GF2DkLScHYegwyFqQSWptoWMkr5lZp0P7dPdI1qhsl2UTSunE9UoExYsooCcXmEHD1C+G4GiRaRX6GDJkYz/pEz/TgHDAlEU3BFUdT91KIlk2fnFeP9gBgN8CqSR3DGee/zJchrEaqNQ2/LO+8PZ1MYTtMclaSuaE5LAPI3yWWxScmSiz2mauyVj7ZZivOOiO4lCnlQG2oDilVFeW9S1DFMVbaWcUsRGC4z5SJ66dCFeBHiVcx3FBNsFHQT/CH1xPmI1cNH/MGPJKne0utVsU8k8Pi6O/oz72KgyA6taPBqRmSqrQA02kGBtwMayAsQDTpHWMcJQmxDYtoBroJNkfQlYeG2a26yGvBiwY/ZACTbzM/S/tQuKdNrgj+o7pslO/oW2sNaS1hcQ9iDJ/UJrDXP5EI2Gc2GKciZb7Bb0L1oCzJgGySiurVELLUSBiJxta58SDqi93g0SEEUDmSlUqx1q02VrEsVA2C045FDQhYoNeRMRAMNs9wNqIkHpBK+oBFROc8LPbekWdl9wj1K/k7GCSkBUNNb8URmohnr6j9EIlSqhth6wjC/kAVIT3CrJRVC4WwH0HwgAf0KHAt1BTd732gPunrVs5EZtGyKDGRiVGKTa1zollERHiGmthhZ7gR5Uk/zqNeDKh/D+pflz2DoaB/0Sb1LCfdBRQvN3mL0HSaOiCYimopoJqILEc1FtED4OP9s2h/AHBKg34NKr0BbiuiHiPZFdF9ED0T0EPOno2R2nuGMg/4eKIS+1DsL0SMRPRYRKPRPRfRMRM9FBL14aZpSiijAdIDtPVEqKVQStSV4Xyx458Wdm+iVP1TbJLh9UGfOOqT9lyf1fDaUG7ph9GrP5jFjUAgf4+bOMLhlEQC+vvNL0g1+f9NPoBksMCzs+w4DJYK8gG75tTHntBjRYwXjYwRwivx1ehqGQ0tbjxvhC5IRJFRSGIgbUs9Xukztjaq99mGI7BXFDywH+WCBkm3DOmTtHcgWmiJuoULHe69xG1YuH+qHVRuXyTs9KUj4R//G1fPkz+A4/xd+AX0tbh6txU3cZojbe1CLFmjjlliL24RuEDYHGeS616BdAS5yEoa1mq7gRJ1t4PYlVBM2gOdAOj6s7OZ7q1+4Bmfn4+mysoObEi7oF4nWwsjdHej7ekvxpHjLznlq59wR2NF2EKyQ8/XgspxvtpBgzJSkb4n38SaK9+tNkO9bIN/HmyDfx1sCGv4YNlv4+zTsoKzc/4GDSQKQIBoJfxKRDEU+mk9CGLz+ee9jGIPKX1QNYujcturZThh3mMgUVnZFHIXx9p15P52e+gHkvXOaoaKkdlHjOFyLd+rYjiqT2CoLfMO2b2NN8e04UsVSEWd2h3W+JLDVHCyTqDJdEfccJMW7G3GKOHI0ozjaiDNMJUo9DQGIzNNb8HE/lPAeOYVON5rBn9AW0CkuZVT2G5ZNTdncbf2bLqK6fmbk4rhP+wO5yAPR7OCUjKXCDTjs9kGYj7vr8Tfo0np8CqJNU9S8giLW+nd8FhS20y8DQ7OaycQD+6ynuPsnZQNgbkBtYbQJs6QfTd7TK/IsPA2gF6k0yIrMWRF/xQOjaKven7zHPXw8dVAfCrNvH6unuYdCcr+HR/5eH6WCRG+Ewoh0UQJB2V4eHurDKKfWl+pV58PihU7YJQAX8tWWf62Jfo4oiGf9ASyl++PxsxRwID8N3SnJQKl3I+yAAAqcyZV0gGv5UF4l15B88JUXVv367DzqZfMcsGHSZEUfaLtSp74GYcd7A6wZebpOfaD2Yd1kvSHIyeURgR8Ykf0h7oAM+klEZJNEw//bDAWuBbhW8VqA297AJyXOAWmhLSZz/WUp184Oco6RaqgArakfWPyhZL9cP8tYMrsWxgoZUWSzsqBQp3Pw+f5GJ7gzGM2xCShQT7vj+bkqYi3fbplNp8ywO7YbMUv4VYXwcIeR80rm9KKHLFJ4hWMdrJSp49Fwmi/9eKTX7VFpDmPXRzw/PDUxIAG5vJC/YbiPa2eNpmeNz4oZApgSMk/hvMcwkLH/XE2C74Z9d8Tac7VU4oK0s+Hwv+8btP9kza08/PmzDwsdHhaCbAPTRpP3Q0pahNCUk4S7V23B6yMVuxRUBZ8Uyjq4T7I0v2A5s85sCVyKtwJZERe+lOd78SSsOB+PzRo2C9lWZCLiC+swN85RfEHUX9Qn2SBLpspkIp6BRDIjkeZCH3RKRMWzSgzP/eC3mlC1lep3T8RNAyBPLVc3YdUPMIdhvPRW0cIPP4DKKteZfT++CDRkdUJ2CGvlQPE4nUZD6aQA1YzHy1pVtff9+IGIH4r4kYi1uKuFLPz2SC7x9P4Qcxmpy/mO7/S9qp0nfvxUxM9E/FzEL0T8UsSvRPxaxAe6T0/vhvFrFkGf3wvjl/z4DFIP+PEFpL6qRNsbmBCqnqYlPQoS5b6vNwNhiYotItjPlWC+9VEugIn9XRHoOxEfivi9iD+ETjsvKSd+DQQ8n3Keykr/gqET8UcRfxIaxfFH6M1FnS0G4o938Xndf4xbWxrQTyDTXtRxGoJYi9k+UZkll/l0l17WP1ei5LPpiCTML5W0/0Tl+7Yef4eH9c+Qs77AP0t6WnfA+cLg0Of1z4F7QCDNiRxLD7lRW4Lvq580RNIUSUsiOmnvMaDJpgVo0gwsw6AoDpOWn2waGxbEBB3NtHnqJu0wijUQeFzSLmgo2CwrPhJEKBKumNjJFk46ZhHIwwvsgdPUGmHm3yix7Whqt+Xe0X/VrmclSUdxxmT7es5oYEq2j9aSbeSKrH7Ij8i2gbCAXyOpXCq8HNRB3onq0vwDF+RJmGxDMh6SV7KfZMcfCqKUCjX6JlCWDWPklwD1aebsCCnCGVJDe/DYT0bD+/0pmpxGPFWADofKGqvMp+WcvQhpHUNBCm2LhryUuTqf1NJozCxjLFzGNVOloRRXAoEY/ob4Pb2Mc1iZcl6ZXNhK2Nyt2o7gfTy1p8uWt9LcCuoFLWWjaelSFyG0l5/8Hop5YzfPzkcwzjEqSNCQmqN6ykSSpjr+KqElif1/CKir5ihA/7NAJmrdT1KLNCuIHzD/81ISLFlnJSmKlARITRsSJqnCprKWkxiXnVDfGa4d9W6dyKT1BZJNy0laYlJbdwJRW9UZaL8rkp5YKSzK0yYxcVYrmflbmHRhJdxo8XYPJNwLaZCkog4Vxx9Ex5OT1lo9HJaHiXoUZFFoDUr/XlGAB1R4hMdeLFqiXZTUJ8th8tAaqYqTBTaNIqWY0K/PRYaj/BxU1R9ZWphpRIR0mmcyk2lMaIqo47l/+0f/vn2Ch3H6/I8LkOYRUjGlhehveTbJ8gto9+dRLR+d1054f+hImnF5ksGYZLadIRVGJuLBkv7wFfTLqf0VvuCG6WxcSqiog7VinVHu4er3vqUX60SyGcrditioJy/1htNLvZEJl3xWTChSZhukr9UQoQpTR/TdtWmwDnl1BWpUUMb9I/3zv2uBPm4lmUCPOI/Mqvq0QUh/kNqDjvCtUcn1VnAFCagqqYIresXfJXmchKF9RlgNsOY2cs8Dz2UcC9HCQfvoTORAHJTPMY+jFMEkrmgc9xpEuiIrta8OtEdnvJzQ7gQ+6UboLXWffoXm8wqM81/nSNQ2mIkz4CYZLh+3aHG5pWcSrgJpKEuwQZK1yDAaYYHpn5i1xeII5ktQvQL2gz3VhoHWtuRJktm4n6UiOY2GPZzSl0IWwJEGUH6FDHyJMfHGLcnLjl7FojSlWw0ZY6g+rCUgsol5wL0jcligkTYvGjVtub0sJC7uNvFnebdFb+vzjeY9UIEobf3zPVR7ml6lzA4tIW6/irG1Uqq+S4sPhGVxNxyDTjAGvarJJs/UCCbS6xK/o05CL9Amvq5s0iEKnhtVGJHTSSJFQXW0pp5I7F2EKOZChnB+qcyRzrKMjJi8yXjEVkhowQizdjTJ7ng4iNL+ESQ8aUMZ5ZDW7XqTJM8yMt7vzgaQJYHMuOZDx0ZQUQ4FyyOeRMPDabT8Hxu9vzl2ZAlWX4QhjxGMSBiuGJSbDslkMJr61EVsGreRiur1Bijdn9dbknQw1yJEdXy+jhvuG/4cOKyEzaJ4BypIsmAyPcUzGdnGquqbv181mwMQIvuJq8rIylBm7SeOJsiECYkLKAQaM895eGSt3bQhTaa1eeYVTTHd2A0ZFg7U7bQgp6UiPAuQYCWIVIh2J5VJ1pp8wIkEAN0AKa4tWDVse8aa1JAL8hB5s0pBhBN3z53je4rbVvJkMtS+GodFDHKZI1cOlBmCE0e7UK1ki2QwS6uEuLKkdaTuYn69X5LU5BdXMDsqnGHo3HqvQKd8ePfSMxbObrW0Q19IY5tjr1VvmA+P8OzVbevSslXF4ZoYkWAA6gxLDiwJSBLkpXMywoN6LBBoxoOv1hDwV7No4LxR2GT7Ha0CWks10Qx/gCfe4d9CFlk/z6ZRTRfhkeRqCqZ253gpx0gLnnctgVCJCs1ZfULVGTtHNKSqR/S5N26oLdlTmcvAVpgeq+eGZ08P3HFBcynIEhRnh4UCBqY8XYzpXXE2I7vg7EaDdgzW5FcypijaI4M8LM/mpNJbu20TXROILrDvTa7K2NIZNdXhcizK1YmKgtEm5X4FdOHXygVK+ZnZqYbSbJBNq5oKrP2FSuB5ugXyDibpTHSa5XwWtY0NecZ5x5yrHQ9NFm8DCHAGk2mD7nTi6R8eAXdpK6ILvMZ70p8+ncV1tOJYBQ8exFVCQkZVNgyQcEwHdRXtxngaT+TtzbNSg3KrZGadGx5mWaoopwIsl1lVwefmsAG1Ty2Ph04+HMYK6GV2NCFCYyGJPCipO7KyBzxv7B1PvWN1Gto90gw5kFyCbQJNurqZKRcaeeIfnhrL4VNlLUymrGHY7uyynnenS4ZH/5Z1YZfUnX5187b1R73xX1LLLWDSguDjo5cPDl498t4fePLCB17ZPR4eD59mg8Hov7ynGRvhnI7m2AotYXX8/v7pI7zu8+zB4fFww3toIzgakmCsD6f7WALy5FFPScwjFqIBuHOQnFFZNFkiImjMQ6eG+MAzT1WERgrT0diLoxzgGqQTvj6QDWcTAo164r3Zf/b6PY4/FnlDcEGp0QDvM2H+QdaFZaSfZrrOeABMECvNFuMBTG6uF8tQllcg+Ue9Yb/bB7q6jTZYQED9BfAI+vyO7iIwBsbwh0u3YLjIQIQhe/Ty0YP33v5rb//do33dY0RHlJ+5iBoibBpT8tMDqGy8FN4nL5lNhfeXN45gHaS6X+0/fOTte6+eHb7ff/HoX9RrYP8T7wtWAhgeCe8zG4+lIyrxFG+2AYf+L0n0epdNUzQ5bgj/l0r+l0qYSkSNnD2g4wdy5sBOIDzpEYK9QLCHiLZ8lx4j2AOEhwlFEuLC5NWiJT1doJeL1n9RbvZ1sdny0LGFxx4u8Dt6zGjveNJ9xqb8sKlcXtRlzR3piGJLg4OOLKDT3A9sjXxptLkifvbYOQc62ECQ2puegoI/IKy2Vw6G12PXHTY8VN1mXba3W/iITVApBURDAeGxp4+W9PbB9cuSTVXStK+7DM2Q7w0CdEe6/SCstdlXSMvqFpcSnlX3rvnS2vWwAY8chHDvG7KDLQZzsy1bbFiOTLY27SHZkmDsSO8kLYZ/a0vVrUe7IXPL0aUxwKxURDk8oXZWzV0eXBqWLVOp0x0NuVUxeWLpmA5ISpPuVXYVklVXd00t2CPqSSWcm3IM26rvTVNK04shZMU6uF0CapdquW3js2mGluqU0HDnFGgyI3WIhlrBLmcZUWyHUVVN6zYCDawd07juKQ1Tx561PPHURGPPMNvSS8y2nIgNemagOrI5WQE5tHHGTJIxDYeFgy01c7Ab6DoH3dxsqXFCdrMl6alA0Yp4rTHjSbBdNW+act50bLp3ZtwDhcEdMwZbW8h7DZoVInH6mAmLjFnitWkmYctx3WPxMXTM05BOdIi9NpgeWw3i4l9sJmURtD3VP1tEWRrPUpsWV1az1+GRmpi2TMtbTVwmQDweDV+CMjiLellY9A/1N8VkulxaMrK7SmqW6nM0nIZSnB8omMJaPqNT2HyG26TZkPxr/AoxM4rYPkjbvIsLD/ksuFKKxkKBMZEwXfeVTiSbn1g6kNWHF/VsCMpWhoYEtdvOlgt23P1crQxbhi4V+qXJftu5XV5UOMlQVCqcpkyF/pTi1X6UGrU9jURQno1HOTtsuK7xKC6cvyd9kXwL/1dV+V8h9BpVRd2q71dTnaGZ5JtlEZFsh6ssOHiDErpBdl7boinYGMqui+1YDbcSy3D3MlhpEGXN9/KOQXFvjP2CuFsi+44VRMOeJ4OwIU3e4jNrf1JuwEJJZUJ1VtoM5Y27QZgM1ptFk7uk2rDsXJqyVV08o92Iqg+QNBqzpf9N8mgLOMDjV5x3tZsU6ich2vJWHRyTYd2E7R0nRWCclOqm3SxXNVTyiVbEn173klGII31PD17Z7k1mxHuB7zLcpj3Eiz0Sg1aKNB5X5k8eG+32U7U9nHwPkzEWW3OL4X3kdTosbOyVrYGM2ahIlAFQkoe2mTP6hSSCkF+B2nMCT1+CmWXaeaT0R6Bgmhby0kcrM12gUZlnoWPF55Hx+vWWyiREfKzjdywiuwPf3d1DziX3DQMno7Uhy7loF7aQB7dK+StuklZUIBc5mUevrYFrbz1K6A6Kb41jrRasvgzB1dE11UAipFisfB+CC8lrbAgAoGeUuJB09YUY+MoviL5k5HES2eZ/xQNtjyqg9yD46pP1ceGCwSe63YX2mCKZiWQq3GEf4OJzX9HJRBArzxVBXUjC9aLHvmORqmmcbTIlvi/RXIy/4Kvaf+Y6EJi15CL4oxWG0nwB679AdwmWTXsyF8kiRDgnZCA4rphvPAFAvJTVcJFVHjiID3yoRA7Co9Cz/lkkF4LqClZZ9idLzT5+hFUMUXf5h/b4+qM+mk1pSTYpeJcLF7s19ayvYJaE6WQ/VJmOmifSEPK+bVstv1oc60GY3K8vGhvJPvxV9TzExCUlLnXiI5E8DuO3WMlkgZ9Gi/XkgcDXJb0u15OHQrkCS56EETR4nxoMNG9gs8onrq1l8oSI8yh5cvLVTx6tN6EloEBPkbwzRM6tPVXx01C2VNcniU0Apd/1d2DgnjqEBHmfakL6gO3ZI835caCTxzjMT69ofMU9o8PTLGefYXT0FnVgYiYzUJkm8kMtKA6gOpmdTMOf32dZvgxrNUGmWGh9pO+SNNlkC37pqunWZclKA83LlGsnVT+9K+YivW4c4e7eBjp9PXHcMATGnQa5fEL/opB8h1w/BevtFvtgUL47mjvsHre1WzNpnZ1i2h+TdXLlEziH+q8evf7wlX2ESWddHt0gfiB9GUMRdoZwKVyHWeRvgFPZ5YJ0vUApo+E0BwH8TTTMBviF3+mbdIxATni0QwT84Loek+4E8IO6FwiJyh8CJlsuway7//RlClJ5H/0s1CbqkdLta4cMwGQ5kXaUl+VxJEPEjA/WxXdrMGmA6UCZj5K+g8yLIk3ALAM+HgCT5xzFLCsMe7Iox0PeW+jtpM4Wg/CgiA6fmeqAEpuiqY0/vpMZpQ+fiWKlqcd3vEZeJu+SpVw0OPPTfi7SbMwWvMY2AWXhgmkC5LQd74zOKlqwrRWwUHDLW2GtQF+lsYIy08EFyzIIQNC0uY06JeynaTYMLQ5jGYDaFgyhtmCADyzwkT2J9eragtjGBNwKrWRrajzuNhuNknUB3V8wFxmUJTTXVKAfRpeq7khXTHZ0tCxTRgKOLNih/yHVe6mNC8h+gu5EkhUojhvAxTXTcHJBTF9vBlfYJMhBke7B5JhoZmBZkahOQE70znWTbsis6A8MH1snl07LBCew1saKuUA2ojAyYzkbNOct+gXDq3FWmoYksKfOOtUkJ4aVfldNKdMfmmBWFmMwbCXeC1VWqJlu1a+uYEPmWG+WjKlcDz24asLA59lwGtzSVEg3yMtzDEkAV1kcO3ldF7dE9nn5UJ+CUiFXQ6Z8loVuMTdDg7OFcqbyGq5hEkidMpPrttmqWZXGNywZvWR+A0WRQ2E552qsJy/x3pKWcvHArm0lDuewpmeMRDL2CaqwJDtInFmqGYg27YLK9KqqK1yjAryiQvuCr+RMDIusHovWbtfqiEmubA2e7lEero9yoFMwzMJszKfPG60gcC1EqQ5KWeF3Q0s50vFG7VAnLMJNuoA8N049Nht0ZXMzEKcmUd4wbgfsfqO1ye43dqrc7c37Q5FYC8gcKkq0C41Ee9Bgb140J+zZjK3gJ5r5DfYCxh4j0KoUKit7inBc9pUKNFcWIP3pSR4tZSHyEEi+KFApuHOzQtQSbnTNN7avaMsGjtrBzHqtViO8sRsEQb3u+0/qCUyn6V/9SR8d1ZAa10FKfIySa5aiUoqu+vCu3P9bY+9TN8RJ6+/gpCVqeGvvN8pYMvyc/bhAHR9xct6kErrKNpqDYK0YqyMdDA3jhY8bTesTTtNQr0jDE7WUawZqL9lxLxyGDpu/ZgfGLty9qnDlloxd+jQadMMCkvi7Hino2roZrW5PxD2dRY4LZ/F9zZfp8oWlKjQ7fGXGQ7+cekGgbMSstI5mGLQUVZlvIZhoR17ROn5a11BabHcDvzhFHJlDq1bRdDYJ1RQwiwC6g1fnAQgLrQS+XtFRVeQHe/f9jrrR5RL7aZHYe0Bh19D6qWDQFOcOri0L/WJO+ABBcVkh2ovGs+l0NLR4okW/y422lK6Wd9t00eBe2NbihNx2sOi5StDGLVpqIgxb/J0kCauU0jc87UfGpdzKQsZK3Za8hkaA406D8jUaDNxeo37ALJyeDIKAJgtLBayKmgbUQx2IV+tBxY1irukNnoG4VbHv4orKfMu95RF56GLt1zRhAByNlwUAZ1Cp0rBUnWTCOzPyotojcGpUgH831b/ICrWfZUulSMGjjH8SA6+YjKMkK9TvLBdNAbKArSyqoTX1zMbKahoGAmZxZSb0T25lW5ELRLssryITizQsgqm4IFN20nlZ6S1OaezmBtrjZy8fhSYOgdLjKcqBdtj0pK7SFZc3KXRRQXFt68wcKw48+7QcU+iYnMWyrmtQimSETv4As3jC1ad7g3636KA28Lrq4FxfP5qaHTYlqGvopsaG3ZJocX8DfUaqbCr9wcHLg3eH4c/aEg9r50DJiBf6kdvB8DzuD3EvZJSjHTk80HJUK29r8EmaRg7e1mJkST3dvlKA8Oh7OHX2B6vkXyx4tIZ/UfUbWkb5FtYtDM8LGJa7C3xiLQyeDZax7sDG7EoNYHIKsi9CG5S3OcawDGc+OTnGHPWFoJ8l/8z55xRFK/iEf5f0d05/T50uXeHRmoZsqeVt3LRCWVu2uAxlm/NQtnrKD6fSud2mcm4nvdnhR8pxSdeAVwvcN5C4jeDDC9kRtUzPJ5a4wrR1y7uB9K3WeHknuz9U842JaNzPEtrroSEhsqlym0hOE9HlsN4JB31yGlJpljrybJxRhAVo4GiNfpDWMJteqWUhlTTHfY/ZECiJP4R8c9i+LrJm13dyL5zLGV9oBehcFbIvq9s7DpR3A7dadN/7fKNYfsOuaSGjv8HLf1NwU/0TFPv7YSjz8sHJP1QC4l5giV6SeK6XUYw88UvJE668oRwlT8Om6WtxU4/5lGYYdKRniE26hJmGfecCj8kQcvmjaPrHGj/CONjzV7Muu2+V4oUmvNAiQRAwSpVVSRpXiRqVFVOghnLVFpBXixi6KkfGME0BKVbWXpI2rhI3rpQ3KrplJA6eQFeIB5VIwQmvS1ZKB1ePRpGEYQlwOhZU4+TS2qiHT+61cliNrBuM87692ME8mxNL1yseLgDyjFeydyMNHeFHdk+Lfa6+zIjL0tC+Rf+VVpuVKyxuq2PdVKO6epcV1l2z1sn63ZZlPfRJiUVKA1mj5v7oWM46cLGRNMaMJNRCxiLcXB/+2cbdovUhhltowCKzg2yeqjni2mjxH5GabK/CKyJrJM/Q/gE9rklnigfkLxMvklsuk6CxT9DW50vXwxNurilfgBjTztl0U/4Si0YN2nngBd8tFMq5V6kA+9BT+feF8rtXrpnVTqtmdjUotyzZfxXZKrmddL1PJc+lD58iil7oyHt4bEl3laT3kEr7p5f6jPtViGWRhbzifYlXkkIrHe3przCRcxA2j0rZT0TyquCIT6UUgXitnf4cVE8ppvDkQOOQe8THwQeFhsl7oU49nw2mfYW8lUf9b/zkLQdqo0P7tyTZvA1V/Lqi5RF8cu+eJm9V2T4X/aUCyJWMlDAIB18l+xV+W53n7BdH3FC+Ra4PPtdbGXyOfa794BrtFn8ANy7gJHknQyme28HYADu2b9cgKPjzGhhooYKw2pzt0DgQH6L7TaxCrhNr++t4FLePUemqfB4m73Ws0OuDAuIwkO3BxS8nLmClG7fkg0j+svF2Gk0eRtPIooYP2pjjryuiOF4bbxBrmGtPEgsrgiN5QijQWgHKjyL5ZI5UWR0VCzV3P4vki/lKZ3zwUcH/UcP/ST991k9fKvu0CIshEWVTX2l6/QdDIkKNP4o0eGF5IE0bIm0WqngZxdmAa0kb1hxpFhx9pU0dghLqTO2Alj/RSiecCmLr4UL00zD5KgZYcegnF2jY5ZzHNFvBZQVhppv+QiRflT+9zkr+tcpneLol0g7ZTHYs4zRy9v8V41aM2DYslkHoKDu65JbL0Q4Z3D1LlYRlarH8D1dWkMxyPH97peqR7w9lddKQc4fNNrGZfMpeLNMt6ZXEh6GjaQ99hzrtR8BIFeO8kdlmug2TA/GZ7oRrBolFH3Wd0Hw7SndOlJhiMCBXCepAx4oGoKl36JKLP8SO2VxpQVxpQVwpUF6c7QhIcSe4YllJd6UBL7kpvlBTDq06yWq7kvdLsmiHwPNkTlVF2pameMYFQtrml1+hTpZZgHiiZ6nhy5Czn3I2/lQMA/DoGyyf0vEwRwIgW074HSLShz0Q2CkaGCjVxFXr3rusm2cTOoL0pCE2z0YVscfEDnAWN5g1CnBBcAVXwbLvqRlB9hcyPMFIut4mIIFpg96OcnwqfSFM6t5hJB1e0Yh5/al0WeVlWDueeFRAZ13nsHgOlRCF4ehdhUErVKVmITuNIFgVyFnLFkBh1BpWE6a7JZqK/GvcCaZxuNr7NM2rJGyItvIkOEEnf4Zr/dwVbdHcurR41rcwjTfS5M9mm1gCuSGkSXUTv4GOmXuGgRrErnheJYumqZJFgTErP6q/ES2YpwwvCm17HzbtirQnRzN5IzTlcdau9lKSygFNs6PpSZi2KyTG33SdWaFM6MCk0IqkJ8m6UtrVg09I5VGvOK8VY+iHkfGhm7L3tKr5DjX0rVc7C32ieUi2vakUVYHxqsYCnqS22iNLF2cqkqn3gN2PrJyr5OPhmtn6LuNbIOz8C7eGKC9eJ4r4agtrMNKxqAR/hfdR1qY00LLHylIc3mih1/Hg0cizpx1kyGy/TL4CS6XapPRi3JyWqt9T6AvVaO4VQaogsfSbJP6pCeMHPAcoLP12tJZ+Q5WZDgD2LHO59FtFdG1ItCcHkbV8O9u7xgGwS7mSgEhkCuUGU3qGPnMdlzo0JmfqMyMDZhsjAxIYGWr+UYpEBi0CvNejmA7wkBCYnSofGFe97CiYIKMw5MJpSPq0l5ALR8zTU99p1/IHXPRaqxhXZA8QhdhC8x+8aVSjmL5yf+bcxv7AOAY7h1ZCdm5cdAbZTxfh2jlbdd/SW6N9exzlV+0CaVqPEtybHuco3EmyhWr6XsnBkXO9StYDoi7INeInVlKbjnq9QYbXC9h7Xk3wfs5jKwXDvk3CGshaNQ4YSM3YDooKp3LT/BAWPGnCKZ1CzuQVMGlJUHEnVJ/ehT9lJClo1LoMu8M3ttXdV7q7T7d8a+IVKvk0plRiU97j3uK7yXR91rqbq246tzZr4jUdmtXYR4CqVt3659v+NcFbRVS1uqevrg3vyhKbtcsqIlCGqsqp1dXDCmKCog5443CWHOH+8REkZMMTtrmo8/1YmUcfvk2syrk2qhs3W8OJLDOhInsTp3bKERrTZzwf4L5q1G2ae+mAcKyJrEGwpDlZ05SH/+nGxPwQr4JynHR4IJs5DH8e2ORCn8gQ/D2edWiasc9Pu+h1dfoeBtkfAfD4Gwhaik2oRWnGwln92h/NxgTIuXRmbJqTy5bdYhU0fD8ZA9xNpof6qzqVdVPD6V7JkepVQSXn/enpIfxJQK5xZwxtNxsVh8BYo8TC9REs5exTz6YCT3vQ3LuliRIwX0WXkPloDf4gX6U8VFKLlfhGZfE6Df7MnZjJ+Wh0TsJms7WBWQlITLzbvhJEvgaj9tL7hb107KTlVJF8oMoo7ZrB0RTBazJr9EPLAjG0CSET1wXcY8c4tP0hMHr5MjnFuOr0Jh/Z3Z5hgPTNeuXvNFvwtI0l39qfXo2tpNhMygra/f4dbfFI6T/wtR6A9dL5rjaVarWCS/cEH9exG1VGG/3Nk0KFxvyyhR6GzzfagSYn3tnA1Hthhzrh1zCELbaJFlIX0lWyd+EBJ7bJgpZbDKhYk9sjvMwu1MCv8fs8lA88uPT3UhM/1FU5D+9H+Su8kl1YLbIJcHQiEHV6Op1IT8yKk2aVfFZZ7i7W6QcAXG82yCUrByfGegqeU0sXN84yf3IKUhWfBWlIVKT1sKU57gooLG/VeHTHh9tY4kxcGKGO7lXRGS9kOjo7CS8s8yyCvq/3cYzUQLnrZgLpKxK4Eb90VoDMWmH0BQDKhgLEr1BeupGCrK72aM084/hzxZW3AZS7VquKRcj4t4yCKvsicwv6mYcL0d5bhIv1tipnG2/StKBatDgu6zQOv/+Y/OnXNwL4+W8ZAVnfipCzQ4+pxCETM6WqeU0n0mz9aGZGzRSxwF0zdRDg/MFCDVPO0Rr/IiIxS9GD8gJtUdXRm0ElEWEjUJiQO9/MmuHL7q60hsGkezQP5Zpg8rQCY49fykY5mkE58jFDy34k7bk6y7tmniJPDVSMv5+XZl7o2TuVOkyFNMST1CEIXioAVbQKATpx/sLkVQRki88YbIdfcXdUbZlPGNG8jOmpLVUJtGzozlMRzyZLnvzC+rsnz2p5fzCJVGQTp5STgTwJ3CrItQVhtrDOySlq77P8rGEToDLf5x/20EMiqPRV09qhm2cABHx+PMrnUZ6yH7BNx0tVc8dkzjMMAwC53qkH4+lHuZBx/dxQsVOKk1x7yj/soYu8zWgvXZSNjQfx8JQe+Boci+jtHSMZtzfxCxTAMrhU4cZAmqKfCVmEPJO1dixHR01ZpIa2cTXhG4xjAnvxTnHdJbMVyPtOJr8apdlN8rPLNBLYG0ofsJwP2U57trYIEvS2geMzGp3JR3KiZgZIuW/iwdL6ApZl3UzU3shfRhL11PGWRpmRdGp0YjyECcHZ0Y+SVnW2jWMsHrjapYp9Qo56QRRgLbAoEk2yMXsOtlRrLfZnR+0T9MBz1DrBqJZYCxIvEw6p/ED6codFlbH1AnK7hHIQaA6jcc1MilG3G/qyOiJytV2FL3h9Xn5DytaBZeZpcGuFSAfMBwU6LMWS2FTqpOj1HYd5mF1wRLVhf6AiJt1SDIXkF45bzSy/5pFnVbRRWIDY0nEkFuTlnVtl3oXcxbp1Lfmbs6Cf4/dEr+ReAovhgheH+nxPgZPYtje5V2HmkJ5bIVPYcusj2w7aplxKEurOV5qhSIvJuSXPsvHq/FdoKpYGlRTSGerXWf3uXGpY1jJxgLcBBkteC1K8bKXUfXqRIK3aB+lWboRU6Mbdouhi73uU9iysaxpKb/av220INDlvSZ9x2pNaU/o422obp4M8DVnot/ZGrnLaLHeLKgYOt8l4JNJhcWxoV1dpJ64Jzo32UNQkJ0tSrS+kUvcwIXQABlfRKMUomeZyz9zJxzaqhZgjU2nKVWh1mgfO5U3p8Tta0Pmt0TK36AZZqyHhWqNq1lv3VE4Nm6wf/2qVh7NsbAZ0+61WaEzNeNwnxGJKoFP+fEaT7L21E2JvBFnuJiWvJuyRLZmpIlv0p8UaNpWLP7WBojwgNi0vcG1rRS5TmrVaK7+U2pVdw9rO2mSgHgEUnkuXjgSCyGNmCuyBek07pxZ5gCzNvFXjhI2HzRIiTCXY6dKeocIEZTT6Em4b2CbilbyhJBIW3cQntrJT4Lqew3ZZWr+JhvRb6pHWja5RjKi/R2v4l7g9pakNU2c2uBlplYLB6ZbU7K1VqrVaRAq7SFhjYJQKw2mqDQNSJTf1BqM4GhBnt0/PrHCv6dgdO5ZA0nFJlpcjrxbJbCkukBb1ccYYi54fwQcYtIgtTs7VkDGJEYB3vs9QHOIt6bfw7JnwySg5adq8rFhDEC7lK+VcDd+5Gb4+n6KY4LTnTpi0Yncr0ESRYnVxyG4dGRQGpbjdEc/4Wu5e5QjpiM03q8zWz9KBSIdBENwcFBjIoNJ64bsM25lsgmAwvtJcIT4LIRcJZXtcYsVSbZFHd15cGUlY4b0pEFokMtiXB0X10WmJ8SUSrA6Ko/zzxGerHZWdIbqzgYNtNIr8pe0tVS7SY6qz4fHgvKpMOhvbPcbD4bm2z3TLX+ijWt91U1XlLSqwG2Hhd6UhocwzR7p3gOkV0a+O73valCfuVdjS0CG1G9ke8hnzGgc421Lz2nat0+qqhhF3YQnHuKtydf2Ys8eY7TlTjHvIBvbBShLpFSAqmmdZbX8Po6W0Q0U7c4UW1cPvLoUUK1YOaiSkCqO9bHLkvJ6QSvtrlXFqVdXGx41jqKFqZeZoXtPFya+CwfHNaFfFCy1PhWSQRQ6uJlXTf8LTfzJfyQoNbXv/GcBYU78ZAVUMlgXbDQfNOknOQ4QXl4DctcJEJSCXAexXjUGhdxbLsLtHtkQVTIiO+QtlbTuV6mDQZdxos7veFRPXZg/STUelER7v0f8zwx9pyKeO+h17PpVIZn3qxbLuqzBXrDZZVNi1rP6dIVWuNnLLLvrQhyEtMUg8Vbfatgwe7zWcpsrc5jc5aZFvubOzP3bGHRg8psWjKE/NnLkmQngKwgQPw5RFQjo1Qgsj+c7y7RX0VdaWr5Fg7bpUKyyIqmbl2HeQzKjM19oquavC8NZXlV70s7ndlck4S/rRoFYdT/1aTM389CJYKVVXRFW3pVlLwkpd36gss11JuhLR86uk+hu1D9I7EzY92g61/l2T6QCiY4i3oMtfR1aJlnaaiSZzqQyklc6PYAkKZQ1Wd+weLC0jcYPYH0iCMsd+2GxURajHMXT7QtfnuOl9sy+R7os1+XF9c903fV7jx3WK+tgI6BOdMxNCmjJZuxfUdfaHWOfb+lxBeD98idAsRJO2QFK8BqGG8r5oCYRAQbveKkVansX3RwvQgFUYM2Vh/ESbkpR9TI4XYrwU43kIqDoPrjA3UqepYWhVx3V8FV8FVfBzETa1Voq5LrWn+TVOWG+puGnheLE+nuPEM3Eyqc6FfS1WBoS0DESXoRWnUuNxvFzvbzTJyxBeoQ1MkEi6dSytaa4yzn6gzU0fhrjlKl8ehQfIgNjm5wHdjtXfHov0SZg+qsdR/rgn+OF+D7s0mtQTdhl59029O4BV4QNdI2aa4nJPRPqYIPmLLkejKWxT0LfgCZf+RGfqu3sffDqsw1zW5tuL+w/rvMtUe/cBzzUeva7J8h98VQMUKduwyFyyF09p4lRN/odKpScd3Z65z0KYbyGp+sQ6n8mePVVqr8z3PEyfqeeXYfqcOewjmMeJtAlNn+xVbxp8QB6DM8FxR9PuBCvc/2BIPi5D8UN/v1SrWGpzN7AzivRlYJ2bpC9Uf4oue9LHexp4+OG9mvQFlS/zrVcVS1zyXG3++ilfv0tfVax2zpC8vs48ily4MCmtpa/ZrU29Dk+WvyIkC7UcPuWGn67YzgGGlB4gR0rf4NRPnwZ/+el9wH16gH8wvcrxDT4HljGYb9UjsDGySXxSP8VovSL9XsWSVLagZCqntquHoawhDOkGHrEseJ7S5JRnHH9x2+t9bL25wi8s4Qz61eKc8kBBLm/pPjo6W1mQHdJCYcgny9fu1cRoeK2np0KeKldShZgNk4WYLMVkLianYtIP9WoA44KK1EJ1eYLTY7LEP5T3JkPk1q0G53AW4/hYRtNAMv8hAvnLIYvVnsk+yHzubG8Gd/JsDGtrUHK3VFl8PX2zUZz77VIdzvga/02ys2+rJNW3PIXe0tz95W5/QAklR9MtjHcFoeRp0bVzehgiqO/2CntwHyRWDws9aKgebLSuw4McPy22WKOYDUOWIuVB0twsvw2k/2bbOAzXBwhKhOLjJSkC0HTU0zJ9x4fOQ+dkJrmQM2s6p1CLlHp3qrxqmI3wel12FruIPkWmc2l5ZmYd4YS5L5+m+dT2tZMvMO8GX6WilXOSjgysYUEEtRCM2tHjk6Ljus3iYZ+12HgVMASqyh2sEUmATwVRAjhaP0ER4Gjj5Dr3eKqSTQbrkyngEHiepXpqKwJ8jydnNM8tJYgpXIn+mASD+1Zq+PgqRQMo/Ke12VGgK1hNswLLA+irsGAuhUoqc3aY0W2A0V4hU+0Qo9A8UMprTTrwppvwWqWVKylmf4pX8Ux2xWQNQfnp+3o9uQjMEgDTC1b3Ih1Ah7HHhSkKKc56W+Toe0aZcqloQyoZcujxyUUY8s0qfFU2UTENrTmPnhPZHLTQT9MPyFKvYx7DZDbWIPGK1fA3enbVilrS/yxZ6gvfBZJvXx2fCFnDUhCzpv3SChtFdSBr/5bjhGxTKQXZVohlkRFsMWq3rnKcoL8qxwml7CcCKio4TpApRSA6fpDE/8R5An8wm3O4P6ktcrTbMydL5T3Y5IAlZZ1T9i6M5m5pod+QUwR/x3lDSQteDhMOykBBgIztjIqw7bhQucptC5sfWI5bJKpoWLWBWcFSYjI11oGO/URVhPbJVO+BshmGbURBu6EUh911/UZHyFWR3C3PmOfjkHMko2ESyTyidtyoafc90PbX7uQQ8/4KqUjJvakehaKT0slU06vtv6+qLB4IhW5h+aI9OXtWfUghEiuIHaIKncd2Ya9pQcB/fV5vt+rp7eN+0TLbtOdYibMv93IdtvvKvnvHzXhTt/DJ6JTOTq247leZB90gcnu2rZnMjhuXSB1tZjulXR4nn71FNgizHRUu6xmQCdbR5U3i7qDqCABZ2g6bUwFbQEtB9Qb5yVS6eocpxe14yOJcXSc9Wd1phY96cx6fS3fV6eqq+VK8aM09/J+4pm56ATM4y3P7EvhEOZ6QfRMSH8ZDRFAIb1CGWEvMUHfVvXDaLjQ7+XL1dgeOVxknyfVChPeH3QNayG14d6nuyiE27l5WFZakuRvKDCohsn2HGH/o2W6gMBZYt+wB0pyQgyF1IJPOs+qWvUJlFJcHLYut+9kTkSVV11uzRE78bJfrVglZtAePdLsUVhIyOaUUukkgwcJ3zRvcQYAKEwppaXLsAUDOhVJsXu5cJB0OSSdBTa9avYF5XuEcBL5OrNhkultOMnZFJWD3XjudStk8LvR1Hu3wwzKiltmNJNZRwkeWXQl+ViV8SC04HllFIacjQFCQQHUteaQ6GMkOZkXpAZRlnagXjDIDX7UnnHX9rHcFy1XsFh97HJuldrumorPg0KvU42OdvOqQHpBZiG2lJh/UwpwhehRk5JkF1v1wTX5eb+7ZRdV1JtLoVZ670SNHpz8NX/q6JoxFpesCKM1LoCFwOFt2utHE0e9pCqAP2WlgWrynWqyuAnuCBKN7ozfyLVCy0/U1wP/q87OsX7HpQusgbfpl/cK+C6dZ5HC1EdNOqHKbA/p4x5WE4F1JQtanE7XM5Z5ivm/y0ZS+6WPfMlu2vsAjRpzh5Y+f610UCWHSvH93+BT7Yh0h27T2WxRoOu0KCj/RPW3W5wgyshVp19kTmgJ7uI3oUt5lcaj0bIKhIuOKLH+I63CuhZlv0sVY5TLRDYQbXOf2s/Ool5GjXxOOOPumzrqMmpJ9CwqurETNKuvNowmXQD/UKsCr5Qawbu9WnOHahDchkFdC1aI2rYmvj17/he0CqN1seOHrBT87865sGqWUCN/TO55teGs5h2k1Atv/TDaQokd2ZlZC5TwsG6AlCasIN2yXO6cWzEoHbbD8DkU21Cd4ltkFkhQNWSHNr8kRLsaJNsu1ugHzeuTJvAgVLJdDVgoqRC/cvxuFZfJRyB6saCMbVdQ1Ftl3EWUKmwNiNuLU9mc3DATfjn9Bl4coAPIwoDVPNTle0aSR577rkezg0a/0mo9lv19XNsqCYMWK9LU/2R+PDxN/HCh/EaGM0rhZlxGkIcOzFDLIvvcLh0aoD2GSjLnJYThVIuWjOJsmCU2uqsgDRLiJmsJTbT7guhCZ+oFxIjLWClU2PVrL6HZefKEX3/irz14yPYofDOM3NZHs2HGW7r5yk8mS065+XxETFvgsOoN5P6L6VW4h/SQj7744AcnC8Rt6iWNAK9r0nrwmmUkRTdrm0IcqzMz8bEuTylZJLSp1NHriq22fwHQ5zYNq8C27oUCBVAThwk8vRDbXUMwlf4RkZbyKqwy+9IfdkX5JZ+NBP8EgdiolGvSjiX5j87hgpXmpqZ6H5pkPQKjjId2alprmFf5Y9bx4kk29Z5jd8c7qkfYlHL7Jk/dxnmWH6IYY10CMg1PzMMzhxAN1Lwu071XTqOPVtaJZyKlu/fqc17u+bSjEPpNuAoDl/FVbTq+p8NGQj8b5WtCoFoIqPsMUsu2t13205aKbzKjL1SZ077EKDDQStGA4DZMtHDZ1o8WKeHAamPhch+hWn0SPxt51ICo1xUVdtjA4qoKrZE6HduVnfiVC5Izyb4wE69jSEDaxgzJeYClklEgY/SvnCuLId2tBSaw46oHjrDVbhr5VB7F0mPbRWbaPCVKO1E2idhwooFY6oJN8dBmUXCkxoS5wkJb22gd5yaNysgOPgvIGRp+i3XVSVJntVNq2WXux+Wz4chbRAjoOolfwBzczsDCdQeQZnjErzyn85ldFYc15x+bxoR/wBu9DK8y7H+ypWsvNf8gHOti0H3yd8WtVTmYxHNBTi6Y/fk80daKCqoPPpAWyI2l4P1RdSkL9EVi76xz2EdKYc7ZcifPHConTutiQtIoE4MIDFdI8cFIdmRDv7jofr5eRbRELZLNz3BbDK+y9HIuQwZTvHK6qTGiK5HzmAyr6TNbhvs76gPSNN6MJWRSqGZOq3ThAVb8wB2g2+1f5Til0dALUNC6K46nek2s1QIgLblDrG7zVDlheenTQNdKa/ojvKh0c4sX2IBhN6uPZYPDoApiiX4O8fKz0rkSZYzSHlPEY8dJxlBu/KLxHI1P5uuE7fuFrgIens6n3cDTHC4C/c9wx0bHuzTV63v9RJwSaxAgEmAbok285muXKgZ/yrYnhevvDGXvXNFF8nK1vqAyydfsY6Ziqq+oR+wtMZChhGOv5v6xOyiBEpRxGmsLG1SkVxdrh7mJHIMNFVhGnAljNMK2PB9Hy9WjuO0DlNponAAECoC7S5hpiVCPwKD0egeTF7jswQRWwotCQW6q90o7/PtoFqyWqcM3SWj7m5fvg0o+FHkXL1GDVBW8M8MA3vEts3Voor7rDdQUcVzVKrrAdGFdDoGOBS/txKHLH7B9eQeGshjj+l/op2v1zlbuBEkp/H1s4rCty0IaL9OMaY8PvR49zmBMUaaLgLvGq/u7K/srLuv+BDjcblUe3CFdhg7QAyrYE5bw//I8AshNYKEaLlhtD0mxKUHDGAbf5z+ClZcEjK/493CifY/853ECB2ZBwQzBU0dIKuFS4EfTjJ+UsN0iak1MFdrVzyjQ3J8dxt7JRuHc3T2Kqir65n/gSp1WcArYXimNMeC59XvgiQ8Dzx5H7UYWBtyqXYeLdfM6FrWhQQIR7Py4aFz4XLpzIyBzmMnIhuw4MryTdorRp51ZLi8xrr//MTJwBkytPRWaLN117HcWO+hxm+6XdhPu4mxCPBG9r8GKk3S3RUYx2VhGP5D01xsxDXx7TVG7j68HI5sqbk363VGMp2xVWFtlnyHswlPoArpYVbVTswxRPEh6E2vBGWmTU0FSMxHJ0LXQwHCz97EHR3fHrbO6hKlY8e8Z9w40RlDECcqHFIZ50zob977OMFa8HwkEFCupYO6o49ekC9+34XSqPJcfkRtKxsWphEfqC6iQqGUOmi2hCjmBfcNg83uekwJaSjaxULE237a3rUk/VeWD6DoR1+1SvYPSkrhnk8kBPLrolUyg8z6s6ptjiYwoOq4WnFZhBn1LId+eogrwEXLH6WrSJ7qZtGSd7WHHolD3kncSHN7gVDLr+ozC672cPV+KXxGmpvZvdkkdBUMXfzW4bz0SL87Ed1CN0TAHzcMWex7WTODu3J7FTw6otEL3Bpxx1ftW7Eddsdv7+JkjFdqi3csdR4Ufvbemu4oSTk8tS6Xxrr0shwWxa1ap2oiCb3vfC3aiRdXqH7s5QxcwWK3ahZlPykFUYk+RQN17YNBJpGxkJlEOlW+daRVhvQFfCjF5ha0jflcW4EGjD8Ml++ew4AGFX3DKbUFmUB/EvlR7Ev9QXYRhzoCN4WcKLPArQ21GlGkvbUs50tTeolOmEtSvl3WzhKy50j3mhYxaKPl9m0isKvYwKt6FLJ8YrrkNnT/Qda30tmt0MOJdWzgTwecnNdQ4R93hhQFACyzxwMVW/+uo/EALulijjZbrsBd9XLb2/5cpAxCucGUBF35059RQzUphKnacKsOwpSbhQ8UYz0GtWosRKqCPPOCifqkZAXlye9P1x2pPgTUlIk9FS/6R98F7BtGUv2od6ivzzP+VzwcIR2oUNqrBThYMrm7gaPWcwSQbZNDu0W9OE/9uNlVu4Mjt0XCdQkFGhX0EMU2aZezqRQypeh/2C2E1ZVrukuB6rFYWu6Cfg0w+uhjh7wsv8E+ss074aH/6EzgMHmeQJ2b3KjByRwGZnnB4IWnpCs/kr0y8VU1bL1VWNSJ7PjcjFR1asFrfLVUJOkf89Uyyr0usFiQa91UHq8HyxPJccxzFmiJ3kIuexlzlkitD/XnGYmZ/WZXxVzRTloN6R6cQAVxwLF/l39nxlQ9lzz6LJq/hl9ABwILLnemFd4SQEZrAMxGBl1+QXpakPiavI8QZD+QLELJG9VEvQq9D4JMLTqK3QMgam4ycUIxBjuvN+9kqdm3lQ0UqZgtBfFiigtL0svHZMMVfKCdKkT66MUKpoL0nK3OuyRIILxdh343iK9t8527KsGVcZBh7Y+7K0faZZVpWWWthjK2QpSYGUF6SAmlOYdq1d7d++6xT1/eDvCT1vyFbAqPbWsavCdy47wqYNpR0mwqEG+B/rSfDZVvyUwqa5cLESZ16Zc3Rf18NLmPPKKzgaT1qN7Qv77b55ozUubIr4DP5pOOiCz1pRm1XWIkhqZRUWGtxyLFLZcCYP0fCyUBPeTXBzH+V2cGAc4JWBezBAj03b3j+TjN8SkbzTREJ3/+zhPqwa7kMeqcOqC7BQwnK+pLLK+2jvrKuDUNzcEQrlpz2dat0c0Wls3mOXC/Sbc7dIpxrzYJMxyUdAeo1iyqdy0mdIivBO7pSnOO1OlMFZ4J8l/pnjnxKIJT6QRUPXZ1z2Xl8ve++w1w+21ww71Fv2vj7faAe3dwPai8nda8bwtbQVk2yyxroQ6gkWh816L++neAabi+wDq1vvXbSIQgIgRTBazOL1t2jvL81tgYSy8/F0abGoK1wQnrGMcKZDpFimEViLx0GZce8u42fcu6MG6jW5RWbOJt0yhegybzL4HQISB0uPI495f6Rkg/LHhO+fyBb+VWMmUjBKsQ4qYR0mENjYS21pBDdB1EetcX5SGmfGmnz26QqvXumun30K/v/m1gt6/fMG4cAuHalrRUzKQ+IpXuRJMzFpKaFuF6GR/Zgcsk88PvnxgKQm09URJ82YfpaM15xG+3LBrRkJBHcm1A4cajbaXA9lM/1WuU7/huM9mSSXRJA85PU4OwmhjbYsqxDF4Dkk70UxJK86OdsKQuXa/T8AnDnOKIBoPviy6Y7jHPVmwBrvYQ60v+2uzHG4W4S54oOCebsE8xUyV9G87SbS006oRJ+9DDgfhkXz3kQpba3skPwk5C/dezACVQkkOjUKrfvRL8PixWh94CJzzDXvUlasVffUyDSi6oN1WFX1WW3xVXyzpozewH7ml3Jq1apQ88EqiJSAXfVNyVVV3/5aUSEfwBlPjmQ06bm2izabR/7OVri0RFx14+mLH3fEc1Gv17XC37nylkzSCuPO0fMTNWmSFm6LuaG/V0bVxQ297Ksx44K2rZalpknVk2RmmO/+mI8AEObiOUnc0c7t7Xwc9WNo23d9v3EoXglp0S4RmToeQkz4nKvgzfxcG7+n6Jccx4edmqdLB6Xnzh00O84Ozvw3IzxQXgh0yYPvoJ6jZ7DFHrnzXqIcYRkaXAfA4h5G0yFaWdxVcXUUEZ3TPVsFXboMMWFP+YrAEbAXIYreVyWWmK5oz98OquTNBRAcFirHKu9F5xweYSIhvheqp7uTxbpcB5aQyq4Hl3cny/XJqS0X96fhpH+03JgsdUTwvgyV/d3vTwkn+FXKK2zANfwVGh9H6jxNvYd0U3qokg0+KENNbxnYaCvFALSrw1YR+TbY5wtxvhTn0isf+siDcdPDBqOmun6ueh6eL9eVO3MXAdl5qPydLzfOl+puGt14RydCGhnZubSBwpEJMa97yx2vyeMn3XWAXtVMH07ID5ekcytZItetRePYQXBI3/ZKTa3Asr43L6tEZBLlURBWM5EcIwHkkIIwLA323FP+mnIi/nvH/K7tYPUhf60m1KIrj/nZnNA56CebQvuo/5blRcLcQXcsG7EXVs1c0Csf+3tXn/sbrwQSM9W31yuO//H+ejUKClvfQ9OdOQrfWmv9JNYwr/lMnillwNyFtjwdL0qKLl4bJT+RUN86pC02NgNCyrjaVyQ6ify8ARmXeLQisUdL3Wef3WFiTZIIKGHV5iIBrJAmo9RdX0CHfMAdIhOaA6+MJzswElQDDQBe5Xc2cSARtyixBv4pmEPY18+xNBtGUD3mBie9OiYSOqVsJHGrMiqiDK6N5awBc9qS9rXu3Vc63SiS00M6yKLoWDKfN2G80R2OAlmp+YoEzdXhFNKXZihJKfyOAxZr6kzk4Rmhx6aAMq0r4K6idLyBpmuSA6PIIV5oLNE2qmP5XBAlHkxhxVN8yVCFjpVS2OQzsVLiv/wLydHkYo4EcOHER7UnpQovrZaCROocBPAPyVFMqBjvJ4fcsJiSyGfD0LCgIou1uJCCC9rnmDFObcgDb1IX5SvWdHnLBJVUZMfxIvqWEwy8f0MxIq00dQXH9NoaJhV4hME8oIB1BRCTZ5ydYLm0CKhA7xos05KMytY6CWUDyoGF2wR7j/k/ML3ZF82lBVpbg6aIv9B7e/brwi4XdM38FcMXp2FzW8iAbi1iX8l0Ef60AtmIeYjZTkU1nwcSIFYfBKKauYPYRE6AAx1M15pkCcrOFbMMBVQARAPEkqAtQFly87kRnG1RB1aT8/ry5JaO1+rpGHxo8OkH1fMe7zwhRFXAaD/O5bsJf/nn5OgWmqS/c/i/2pkndcz484SiWFAXU5Hg8djeGWZHag1McPfCatBt+N2miD+K+FMQveBN108qiGr88R6HBlavd0M79GjBoTHfLig6vKm+pQGpp1DlICOVyOf2SUHfJhhW3u1gD3iAYyVearrgOtyc3WYYtkwwNha440/3wpZjvYPCqznhvNbkG9GC1t4LhRV6Wce/c90Cvqn2KMOSMkgNh5qsOh61pWq1rhR7po2AnIHSfqORYTYzeSlC+lY3Zrh0HvlC+lBEK+/AmHmX9tK4BTvST2ulx2lHY03HgYILvSkrRJGzZvijYji3pB9q1z4MYEYX1V05cnzq3W0VtVlWwPZcfWyPJktPO4srdEgpyBIftprOWLaQ5hXwoZzcdK6jjbhjeozP6/DHEAa8aLrAZ/zq6L3dzTB9B3gv3TuJO3QGLnNthdE2Jum9nno8ymFlHPAttpQGr7ul+9vdNDainfpwRNHvNPUQnGaa06uM/K6Ihu7Hsdlu3BH9IW/Aq5CkcrZxFVCErjzI2d0RFnLhG0/thzBOjGdSbJxk1cpoEcYfNxAaMVqG8Sd8XF7ahkidikhSqveE6opGr6ld1wwd7v9A1xw25ooRODcl0sJQj/VG07NBoBHeaBYgeYeVZxoWujnwCeDhp88Ajhjl/d5HrGJOj0/x8dSCbzQkBDvE01H9WPfLJNHkcAa8VViTxWtCIuGKEqLbEd1mgUNYAdYqDrHlHuN31/cSVeqkSLMR5dmBo/3gTRo6oXezsnchAmmPZef4gmlL2MoolGch6ntgWyN1t0MakgtAzuc9h2C721cE0Ele+wEImfFFIH2PxhPJalZKeAAWdYt6wrKdBkpKdvK9LNeVl7AijFpYlvD+UoYfMg3rhbT3Ku0mcciceGBGClbeOVaFCyt8Rmtnx7/HP0KdEYxvgjzHh5HZqob5bkI6SELYUaG+09EslkLI4TjLyLdho76l9tZ38VLS5Az9x9FIugMCXQq7u8zwehtZ627YlV7FZGdB1cCemwv83QhAn/oBokUZ3V24Xqm60b0m407iDYWiJrSzl7XCqKe27pvGa8uXCq8tSfNoLWlyNMokjL8oVvfFsLovIEUuGiElLemXGCuOkBTqE5BOYWmVK6lI89H4fZT3smkogzMXeQFZaEHXZPc1shgnjfDnookMbtlE5rZo0TP8/XS54kijG8tVWfb0f27lVeGWOkUbPTd0moEscSG7qDSJM+zJOQqyHOdc00qKC7w+1wNwbZdm3SyMnpoM3S56OGMn3jXU7+SZXLcXcmxtH72csbkHM3ViozLTaSnT51KmGISf92FzvdsTXTZ7eT8ar3dPVS/gu+bC8CzzfIT8G9sBFLW+vldf74+m09E5VLLxGRYZqPi0EhF9XLC630T3THQH1vEWsrJOlYVSJWKvwCHS6re7tLR0v91ToNPr2V3TW0645wDvVTWIw++Ohr0QnYfdb+ul8ZAfQV8/Wy+Ng3TO+M4mtJ3CLazsnbkQQ8xFO4U9gk/ITU+c9XAk0sMwyn22Deue3wu7fGmlew68bLTOC053CEL8oXy8C4/rn12t7J3rjNHyOv8OurLRWtd9UWfd70LL+V767oRgV9ZjN+tCqfHr5tLYT37IySg/fdc8NLlvoTX5YcI3dL8fJffr2sOwseBT1YPiqJgUojA34nZe5ShTlkJCRn4MmRZQFH+XxC6/3VOL/TcYgRxjafPr2b2wLZ/ow+mGo8J2pyHMkW6u5sh3gmZqj9NPAkdC81Xt8KH0CcVop6Q7FVPi72TYzp6cLy19s5v/CgE52iVAVb0YBE9ValWWW/YCl9cMWKiZK7Y5MxidVTgXcmDAtforTTYBq153ZkGwr5WUWdlv1U0rqdXKtZRtsq6vB0qTtVJFbTwsNNAzI+eRH5fvR5Yrmxr6x2BB6+T32q6s49LZVtD7I6VKQUirFRBy/cy7MFtMlgpuFHUy3+aDwv4QIxmrlKJyXthZ6pA+IO23SuGIzTei3TloS6j8SWHki9+dowaESaQAdedyKs7ry4qdEKjwYjSYnWemDimJ/QidbxQFwpokbwDBw2zwMrvIBj5/wOb4iZuUz8uyBw/TuNHA7cYfh84nrGbPTZFqOuo90bb/WO/KPHbUfXxrlxtlRfWQWHe5z/ZXtcB2JINQNLDA92jRnwBtL1g9YV2TVm5WVFXepR2eBorBLE/OXmbD3vQUUTQ9nZ3H/KoY+I/wpd9d4MdeHsW6DO2Uum/rXRXtp7sfdpf3GiTrdH9sOLmC292lZ0tF90PLHLe7/yfkBvC4y+ugJwQ82LKD2iBe+aX7QVLLfWmO+gzfZG5KLY3zkzpz0ft0Icay6eqE9qcKaYbFjbhQrighPhDdh3rHQ2FflquDPA7YfFAWS0SzIk0Ld6VPgapwSRU+LIsytvS48qMUDEvflTj8UsSvRPxaxAdhfN/XnWgK3bx5XLRMaksh45HoPgYBQKj9zPTdVdJVpcQUP/EpRaCsJFAwEhZcLKd0H6GAwxwNGuw+Jvf5RmqxXA/DR3xlc3bISKvAI8sCo0QuxEH7wx5fFn+mTy70NK3Ksgc0OEF1kB5QGVTk/i20OJNKPAstFmVIT6aUhWn+EBQlXVsUXqWMlCTglYU+lws9Ed2nYfccQT1fNER3SE9L2ijqPvkVNkh2f/pLGZTjV9JuiyLdsxAZpEKDxSV1knxQwhkumApBKvunuyZJPoDIppp4HnafKR/UhT4WZUCliSgp0NJFtDhozxgc1NFsSlyfxIZnhIDnpfBuIWHMUu0OUUWL5WWE01kvExvmsSpx7xrhmSo17sHhFWTpBUxxowceyiSrZcr6HtOXTtYPMskaqRei+1J0X4nu6xBUZUl4HIn1vui+2EAl9OVGfBhAbyHtAPJuoOr5eiP+EFwDvBL7+TpFSGCup/f3nPRlSDCtpwf2VVNGO61wFSrg32i3slFznf5H3dqaUWTN1GEpPdKqf8UiXy3WmG/YSm8BWGQOMcIAmYVYr2pWYAxXzL3E3MQ6RkvREtaJL57yqklhRXwtwsQ75M5VmZ2w8BX90FOr7BafdszXAUb0q0876kJmALL6SGDK9wX7yCcYTNmn6wCxKvvZKvuUgJbvSxPb16LGgwoD7u4BCxoHFRbkyI50+jwbgFie8T5sV0VNQubtyZSi+Hrgiq8HuH8Pf1fs36Nke4CHAquzdJuFgYgdWbP7Jowne903FtdUPcdtG7owVEHbUKAQDLH7VnTf0UpzH+kISQQelhWcKH7j29v6OAs4hAfdqu++vRu/kweJPSM7AjTxu43uW+Ves/v2XnxYyAYsBrMd2tne3Y3ltSzojKntFGDZ6L4z2e7FHwrZsDbI9kFms45FVmKCu7LQWFjv9vY4jTZnCSHrci8Myrlbrwrth9X7F3Y73UPav0husHFBZPbbmxZm++G3ti7o1WxYBObKkdq0cHv9dzcv6JrlFTXdeLvC4uy5Z/Hx6svQlO/wKP5yom+e/+XHX+y9YL4yXQz2E+9DtmA1AlzFPv7CO/ZVQVEKjD5TftAbLOgDJMS1A0ggQT3+JIgxV8vXWKwpMC/9BYGaygU3usIKYjI5Z8eDN/yzWK84rAs2moJP5hwZ+ooLD933lfsKV9mtkz2QPII0UUGVGZBMk9bmCRvr25b7tKR/3FNGQliWTbGNqTlaJWDaNXYIlo06Q6OrIBjpHf8fmYwnbJm+wuxB2nm4JhIuBM4dBDnb+gWVASNxUpci3jahZw4sS5i60tCdMYbW7uvn8w0+F+e0uzJNeTmGViyPmPW61YyKZ+vUtVNRV8fUxYOgI6r6jl9Ju3bgM772f+l8qGy22apoV1k/qU6wG1O3D8oNwWcfchF/qr701f1QkLKQAX5g7vgB5C3JaT7IvSL5sAzpI772lny1kS23KnbEnKSwUgAs7ms5SVTkQF4DflOPs2zsNzeDG2wVFRKr267e1ur+5e5ruXta+mzxL7m7pY0tom0fEsnNptzm4ldHi9NJxrwF+EQKKjJZxLBBBmcSGH49x+NjkgcxKHvuN+rNreCyejg/VomAUnf7CBLcqxEkfxg7ff0U2p/87kcS5z6SOPfxKnHuI4lzH68Q57D1T0ULun+6e1CVqIZEKx92Bz+HthqCMH1mjHzWO/F6VZPpIAeVt/pLsTeU2mQMH5P7K+Ju2Ic4xtuc3H3/zDL6Z1f2UVIGiukrIIXVmoCVViYI4KuRcf9XCZ8OtWeDVPDlgpAjWt+PONqegFa0dIIY7CkE6lTtzyrZxfB8FnlipV5ll71Sl1EcsofuSwhZzHZu9jK021S2CPuh6ulRUy6e3a+i1xC9pui1RK8tepuooHe/KNeXW6xIdr8AlffaG8k+KgJURuXosPIIOZbrvU3KseT6gv85NLOnnJ6JDPeyAq1KiQEAe1vrpJ8jeLjlZHUANBz43lknVR2/LyU6AvY1gd4YsqUgXei3R0udxNDipLd7nMnrjAnaZfwDrNnRe5RdqZQSvzuXgGyHPbtqp5Y3m+K3tHOAA+3gDJUdHFsHUfF3cvSzK6hs0dGPfbcz23Uupa4YV47+5OxvXAH58p9BjnSz+0u7QTKEw76LqrrkVRGAjtVhVI/iWLv+OWzWXjxHsFOkboPb4VJONN9sty5V6r9h6bZ2ovC/fb1C2tsuKaR/f0WQ5Dq5vtlsopr9KffUhNxGu1S4Je3b+IaTGrpQWjkXcnfeOI7WNU3jsnjfgr9wu5u+6W2D5PplCXm0syb93eWqmqcrt1EvV44I65FUzPSKDtOVxzHni+yvGUcTL9g9iv6sB4DcEahwWzbTUnh1mNYVI7W3YnArPGpqDmfy6hBlVlJFyYLFpJW5EH4GOml9hKWFvI575Hbca9Ubtau8XO+GK2v6W6taFQmVSOuKaWisJwyHI6q9WqSwtvcsweCzfWT0VgoHn1lO32iDiCConL22onDAOZYbLRARuM4Vq+u1DNazvceVLNT3ikbbliVr1tA804l6lGSQnYMc9XYCE/97paPZB6HyotHb5YWuys+m5bSnyhzX9uMj3b49CJ3UPai95AiirUIXf7OYWG+HwOQ4TWb79nmYfdOLZbDSI/rzq9ycy0unWBPewyb3eMaLSC9CN9vuFeexqM1jHcSxp8IGI1vws0eiof2ey+CQ31hhLPijSNph0kbW87xer5Xid0rG29ut9FDIN59ct4TDIKBrv+yQ0GHiHCgraRcvpcJgDSfdLNdyWLsqaha643mDdyd0EM8exdfWnkTVkpuAkjZODrNsaGKuZ+QEgVP31EOYkfODXqJ3qqYRWT6Pw16sWFkvNrXgs5XLYZyyRMHuxw59hJ5Y2Ffw8BrCh45V9Tcvx2zOvYJrUb8XS1DrozGKBtBgTSZQdGv0fjnk5eQOiHvJqV/799G/j/Pj4cmfREx5MXBzzkFFcxncWFgZYH6KpijNnTC3gjHnKq4zP4S5HTk5odjLAHi9bqUngaogTNbX4Gthl0R6bnV8rtq78zRsBg2/JBp4fnz2pVOcCmuTKuRxqWGoEGg77hwyOkOlEhUOi27iKnUYaP/BN3HEWpG94GfYdbo6LDld1cWVq9mii1mOV1S1vdyD8od+EDX8IEHXbh26hUmsKlmyj6OGwygeiPiRORHSO+aLlnWKbafKYg9F/Ngpxlvsy0IxnRq1fWwKij2CkoL9+aUPMLyevpCqrvvpW5R4lSbavde4MloB3nSqywvC0a5osqcqyMzB/aIWXxFU4f7CXlbCWfcfOSG+xgFxkVScjzKyzFeytnM/zfLBVyderkVOKmyOk8ohctyMGHVnWUizI+76hXTjJUzRpOd6Jh9ES1h35Ly23VsiIu1UnIgUB8JJHeej8/E0WBmT3gIHXay5s4V8oh4MkfHi01/9SR/GXtvx65aXYwSxVONgFn2F9nsOH1ClzApimiP2Bu2x0qcv0/XUpr2lw/cKfN/UXpaAej1rueqhMBiim8OqyXzq9/rBNUEOrSiGVUEOrRiIMsih2koQvW9mBj/e2BSbMHl3VY/ORG9g2xFCjvh7cLsVrLvePkcbvW+cvEfEM5v2BxOaeyADDbIUnSr1zqBQb4B/ztax4cF675twALyiLGTnchtNLgm/lX03URshe4savEkExcPPh+8fvfLuH7y67214h6M8XwovUh5BSFjzRglQQ07Rwq9ori2b0+IZjJ5cRQH6zauKQq9afyvcI8boWxnh8f9MfExDuV9n4/Rd9v1DPhD4eH/WH6QkxuFF/0Yptjgw2peYRPmMfP03IqBqGXssw05bQU/HDrexA2ifonaK560+COqlEPIVBQbhKYn+LxEqkv1PWWLX/gOmo+HsPM5yf6BFtz82/thQsThVKNP6hofB01PP/yNdD/4bRy/3KmN7f01Os+TsSX+qQncpIKdT3Vd8BrhAj5lMS64HuL5ZWMNckzu3b8P0qvf609NZDEtcjisQEAzi+vYwO5+l+bLZbm/fpuVgNLl9DhPzNkcTuy01nclvDpGMeHqY5eRJC92rjQuBaSfjcmDayThwYkSrsZrowXIuoOPafuoqZnpw1Ok65NHD4hM+/gUI+eNwPaD6zjWTP7/TJWcDnw8+vPv64fDROxSiKRoatTgLXRd6ckxmqvLb/11TGWfkBxYzmclBiefRsN+FAfvXNASNDiZvNh5h2dk0qUl90B5XYYpXxV/vnfvBQR2j9/q4m8APUF2QJD7FQK4KYwxgo4XWy2jYm0U9KWbaKX5guycFtoArfS/KY/iGHkldr4vud78m32s2g0jPQsUHesPCGWWz3gAwUWR5CVJu6f5rb1TIf8BywMMM/bQFQWmmGJ70vuJEtN1oBNhD4HKDzEu/eHqvoDcOfzrMNMDt1oLfkG5/ANzQ70kiVbiSNXwPe+Oj5glfD8moEsiJ6st37fFT74bY8q508GDfPbfDnVaIp3xTdF4t5Shtz9JVAbAWRSVJ2EygqEfR9zBhVa+sfpZNW3rjJKTYlXY/zeBtSHENx/SeO2R/tvA6AnfwutG1arEoQ5Kn05oioHtNXfeNKY3P97slRyM9c1yxp0aRjtlr0nGEfRjPkh2hMSx8qlMhRwHbLeWR92Gc833jvyQ5uOo+cXIAwuSuVxUEIt4tRLTqGV2z0CEJfG/4u/jD+Q3/QRiUtJFjgKLuYDY5fcPdkWEi5edJ6EP2P9ph2KAFADkV7uWS6Y9cc6Ml6DUPKMqzMgrC6SiLSVw6mSpDttMJE6azAYBMrihddHDTkydKuDlmocwpRCHScwoXVyAfTHvCuHuAKbKAX6CrymF4A5iLJqeEc5uonHR5X8ukEK1cP7ajfzLvXBUsZKblaGUWu3yw/+7R+6LWhoB1b4QFdMtCxjhPQZwozC3zoTyzelM3hyLJmRMX5vrp1Juae3E9ecvPnUgI84w9Kjz3ObuAH7oyBb9pP2cF+U9MpIMk2e/p/9fb0fU2DQP/ShReEtFFK0NiEgoIIQRoDyDgATGmKE3dNFK3VmmSbi/8dny+i3220zYtEi9pc0nO9vnrvnyXDPvqXF7T6asbXOLc3rwHt5tMeXiRe/4lrusTeb1S15d38fBX4AdDH3WjP+pzQix+jP4ECW+ZPKuhjB0Van8ryXZwRyzxKxIVOIsjMJzgvjU0VKSooysIMBwdErpNVmLRvG9qFYuJw+uqXOIDtGhmxrrgorYyaXapwgKPu6Eiur34uZZD7pjUSCzKiRumw4zdiKeo7DR995LR+GSxdbPcmcXSD2Yzz5RiR1e4sKr/yDlvV6c9lAENNcMxp8vjyapp2QCedWdfpU0RHXkanvpd3lsTeJQeO56NHeulV3VPj9dRhWxziCvZIlFbBJZC4td8/gHgZPB6FcUn4DaYxLbIN2KgQcgynIMSEoJuN3nhHmLxTBvi2jVESIjqbvlL/c3fsTpc1SjSL6r4b/EbK26byFL+/BlhhxxK+C+lX1KyiOziRZwkHCiyWKNI5fPpuJE21Isw0f1JbkGW63vBAbcg+IVW+AqPjhaB9Iy1S+1pS+1gR5hcAl5M9VJsV3MQRfUQGaJ6uJ77uFQDHVTTwHmLWu28Zgo6qQuGZjgNWL51qNymY1c0K/Gp/nwi9xv2/vmZT4/V1k0iIkGkSV+u66Zom2AQKptmPEia2MvQiDIcRp5qwNU3PkC7+e627O700gMP2giBcW+Eo9uBJnHK3wjrCEP5OMnnqd695VO5dXewtpUY5ChXzDIOdLlHuWnTFz+HqcUV6Pa6yoWptUr8cSwttW4NixKijkmUFOKx9DNxKnagWOZ2hnjYyX05/hSeR8oDJmzMsaBzLOJYbHNJgMbikYz/XT/+FiT6H2whxD3OGrL2h0RC2y/ELYOpNEaShlva97N1oGzOVDBDQvwtipWeQQlxOp5hFB+VdbQKiCLAHtAIeUokHzHXx5wmS8juNrJc8cUY2PQNyQPIZfKC5JK1k7SAiVWoM5QKUd/joAaixQrewmbuWjO5PHll1wZ7Ra/tRr4s6ixv59U6U6nB/q3R7wARJjPb33K4thCQgmyM4cHmG5Th0daPbTeoW7NtWxRii6ngjco1cEYTQfVwIr2uOeYIlVUyErhriK2rqJYgW1UNAEtZXc9SbUtgauvfD8xuEIKuhOu0rWc9oi61vu9EvQWNcUQ6PUQTfpM8SC75sqvkktT8q1nqWmigMeh/Uc/+pCvz17L2GLIYA1A9e+2Z93thR+e7+75eNLu8FgFOvnASkukgTJK6U/ntZ/B3BvauPh3GUxJ8RjP525AFk/4IMbDRDqGnstwSS9vv2O//RV6t2lqc3f89Y+uPKNhfvGJiXOSVPf4TmHSce4ln4kvcZgifU1i+2bCi6M4pyC0iGFkEywy0O7QuQGAjVQmbLYMtEia5inIEz+UKN0QAw5zBF2ZKDxwqZdVX3p99teEmw5xWPcgkBBwAZXPR5AX5cIOeUusDaXX5P8bWETZiSC6JTrrI9wTLfNWg7ZofOyif0kdkgcv7yVzM2lIFFRIg/jkeiOCIoOJL/QU=]==]},
{".slimeos/lib/startmenu.lua", 776, 2828597659, [==[jVE9b4MwEN35FadMoBhUkk6VMnfq1LWLgQOsGB8ypoR/37NDCWkyVEII7u593DtNpdTg8OIE1EprOEGWZVGawqdWHUKHZowsutEaqEdTOkUmvgiYBUwCWgHKYTfwF32jFYBGFhqrJAJm+GAsaKLzGzQW58AFk3ItSNCqaR046gGrBkGaiouVtGcoyDnqQjkKlu7kStJkh6zQsjyvf1PLLljTr7FMD84q02QW+3j3lR/zHRMkKyCov1s5P1DUZEEJvxQoA6qXyg5x2DGBiiLgfXxgliZOat4rrqg6hJAN2INr0XBpcbLPhZ/86+b1xbtJD//xA6gH9IxXXTIsu4QcbCW3XkuOmzzhwwz3OJ3UrV003PUzvr3GOCLwxlvRG6J+gggjHhIvQtuDbKjWjYLB3zOGMPjhXOpGsKVkE9Zh6Ycwfe1tGIs491Edky0ATRVdX+vB922aP8R8vD96sC6eGPRUPw==]==]},
{".slimeos/lib/pixelbox.lua", 11820, 2997099701, [==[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]==]},
}
]=]},
{"SlimeOS.disk1", [=[
11]=]},
},
{
{"Loader", [=[
local a,b,c=string.byte,string.char,math.floor;local d=table.concat;local e={}do local f="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"for g=1,64 do e[a(f,g)]=g-1 end end;local function h(i)i=i:gsub("[^%w%+/]","")local j,k,l={},{},0;for g=1,#i,4 do local f,m,n,o=a(i,g,g+3)local p=e[f]*262144+e[m]*4096+(n and e[n]*64 or 0)+(o and e[o]or 0)l=l+1;if o then k[l]=b(c(p/65536),c(p/256)%256,p%256)elseif n then k[l]=b(c(p/65536),c(p/256)%256)else k[l]=b(c(p/65536))end;if l==1024 then j[#j+1]=d(k,"",1,l)l=0 end end;if l>0 then j[#j+1]=d(k,"",1,l)end;return d(j)end;local q={}for g=0,32 do q[g]=2^g end;local r={3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}local s={0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0}local t={1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577}local u={0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13}local v={16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15}local w={}for g=0,255 do w[g]=b(g)end;local function x(y,l,z)z=z or 0;local A,B,C={},{},{}for D=0,15 do A[D]=0 end;for E=0,l-1 do local F=y[z+E]A[F]=A[F]+1 end;C[1]=0;for D=1,14 do C[D+1]=C[D]+A[D]end;for E=0,l-1 do local F=y[z+E]if F~=0 then B[C[F]]=E;C[F]=C[F]+1 end end;return{count=A,symbol=B}end;local G,H;local function I()if not G then local F={}for g=0,143 do F[g]=8 end;for g=144,255 do F[g]=9 end;for g=256,279 do F[g]=7 end;for g=280,287 do F[g]=8 end;G=x(F,288)local o={}for g=0,29 do o[g]=5 end;H=x(o,30)end;return G,H end;local function J(K)local L,M,N=1,0,0;local k,l={},0;local j,O,P={},"",0;local Q=8192;local function R()local S=d(k,"",1,l)j[#j+1]=S;O=O..S;P=P+l;l=0 end;local function T(U)local V=M;while N<U do local m=a(K,L)if not m then error("unexpected end of compressed data",0)end;L=L+1;V=V+m*q[N]N=N+8 end;M=c(V/q[U])N=N-U;return V%q[U]end;local function W(X)local A,B=X.count,X.symbol;local Y,Z,_=0,0,0;for D=1,15 do Y=Y+T(1)local n=A[D]if Y-n<Z then return B[_+Y-Z]end;_=_+n;Z=(Z+n)*2;Y=Y*2 end;error("invalid Huffman code",0)end;local function a0(a1,a2)while true do local E=W(a1)if E<256 then l=l+1;k[l]=w[E]if l==Q then R()end elseif E==256 then return else E=E-256;if not r[E]then error("invalid length symbol",0)end;local D=r[E]+T(s[E])local a3=W(a2)+1;if not t[a3]then error("invalid distance symbol",0)end;local a4=t[a3]+T(u[a3])if a4>P+l then error("distance too far back",0)end;for a5=1,D do l=l+1;local a6=l-a4;if a6>0 then k[l]=k[a6]else k[l]=w[a(O,P+a6)]end;if l==Q then R()end end end end end;local function a7()local a8,a9,aa=T(5)+257,T(5)+1,T(4)+4;local y={}for g=0,18 do y[g]=0 end;for g=1,aa do y[v[g]]=T(3)end;local ab=x(y,19)local ac=0;while ac<a8+a9 do local E=W(ab)if E<16 then y[ac]=E;ac=ac+1 else local ad,ae=0,0;if E==16 then ad=y[ac-1]ae=3+T(2)elseif E==17 then ae=3+T(3)else ae=11+T(7)end;for a5=1,ae do y[ac]=ad;ac=ac+1 end end end;return x(y,a8,0),x(y,a9,a8)end;local af;repeat af=T(1)local ag=T(2)if ag==0 then M,N=0,0;local D=a(K,L)+a(K,L+1)*256;L=L+4;for g=0,D-1 do l=l+1;k[l]=w[a(K,L+g)]if l==Q then R()end end;L=L+D elseif ag==1 then a0(I())elseif ag==2 then a0(a7())else error("invalid block type",0)end until af==1;if l>0 then j[#j+1]=d(k,"",1,l)end;return d(j)end;local function ah(S)local f,m=1,0;for g=1,#S do f=(f+a(S,g))%65521;m=(m+f)%65521 end;return m*65536+f end;local ai=_ENV or getfenv()local function aj(ak,al,am)local an,ao;if type(loadstring)=="function"and type(setfenv)=="function"then an,ao=loadstring(ak,"@"..al)if an then setfenv(an,am or ai)end else an,ao=load(ak,"@"..al,"t",am or ai)end;return an,ao end
local bootUI = {}
do
local exts = {
{ "S", colors.blue },
{ "G", colors.lightBlue },
{ "W", colors.cyan },
{ "V", colors.green },
{ "F", colors.orange },
{ "D", colors.purple },
{ "A", colors.red },
{ "N", colors.yellow },
}
local function readSoundLevel()
local lv = 5
if fs.exists("/.slimeos/prefs.tbl") and not fs.isDir("/.slimeos/prefs.tbl") then
local f = fs.open("/.slimeos/prefs.tbl", "r")
if f then
local s = f.readAll() or ""
f.close()
local n = tonumber(s:match("soundLevel%s*=%s*(%d+)"))
if n then lv = n end
end
end
return lv
end
function bootUI.chime()
local lv = readSoundLevel()
if lv <= 0 then return end
-- soft F# major chord with a long fade, in the spirit of classic computer start-up sounds
local buf
for _, name in ipairs(peripheral.getNames()) do
local ok, ptype = pcall(peripheral.getType, name)
if ok and ptype == "speaker" then
local okM, methods = pcall(peripheral.getMethods, name)
local pcm = false
for _, m in ipairs(okM and methods or {}) do if m == "playAudio" then pcm = true end end
if pcm then
if not buf then
buf = {}
local len = 76800
for i = 1, len do buf[i] = 0 end
for _, v in ipairs({ {92.5, 26}, {138.59, 20}, {185, 24}, {233.08, 17}, {277.18, 17}, {369.99, 15} }) do
local step, amp, sin = 2 * math.pi * v[1] / 48000, v[2], math.sin
for i = 1, len do
local a = step * i
buf[i] = buf[i] + amp * (sin(a) + 0.25 * sin(2.003 * a))
end
end
local env, fall = 1, math.exp(-2 / 48000)
for i = 1, len do
local edge = math.min(1, i / 1200, (len - i) / 9600)
buf[i] = math.floor(math.max(-128, math.min(127, buf[i] * env * edge)))
env = env * fall
end
end
pcall(peripheral.call, name, "playAudio", buf, math.min(2, lv / 5))
else
local vol = math.max(0.4, math.min(1.5, (lv / 7) * 1.4))
for _, note in ipairs({ {"bass", 0}, {"bass", 7}, {"harp", 0}, {"harp", 4}, {"harp", 7}, {"harp", 12} }) do
pcall(peripheral.call, name, "playNote", note[1], vol, note[2])
end
end
end
end
end
local pixelbox=(function()
local pixelbox = {initialized=false,shared_data={},internal={}}
pixelbox.url     = "https://pixels.devvie.cc"
pixelbox.license = [[MIT License
Copyright (c) 2024 9551Dev
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:
The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.
THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
]]
local box_object = {}
local t_cat  = table.concat
local sampling_lookup = {
{2,3,4,5,6},
{4,1,6,3,5},
{1,4,5,2,6},
{2,6,3,5,1},
{3,6,1,4,2},
{4,5,2,3,1}
}
local texel_character_lookup  = load("return {"..string.rep("false,",599).."[0]=false}","=pb_preload","t")()
local texel_foreground_lookup = load("return {"..string.rep("false,",599).."[0]=false}","=pb_preload","t")()
local texel_background_lookup = load("return {"..string.rep("false,",599).."[0]=false}","=pb_preload","t")()
local to_blit = {}
pixelbox.internal.texel_character_lookup  = texel_character_lookup
pixelbox.internal.texel_foreground_lookup = texel_foreground_lookup
pixelbox.internal.texel_background_lookup = texel_background_lookup
pixelbox.internal.to_blit_lookup  = to_blit
pixelbox.internal.sampling_lookup = sampling_lookup
local function generate_identifier(s1,s2,s3,s4,s5,s6)
return  s2 * 1 +
s3 * 3 +
s4 * 4 +
s5 * 20 +
s6 * 100
end
local function calculate_texel(v1,v2,v3,v4,v5,v6)
local texel_data = {v1,v2,v3,v4,v5,v6}
local state_lookup = {}
for i=1,6 do
local subpixel_state = texel_data[i]
local current_count = state_lookup[subpixel_state]
state_lookup[subpixel_state] = current_count and current_count + 1 or 1
end
local sortable_states = {}
for k,v in pairs(state_lookup) do
sortable_states[#sortable_states+1] = {
value = k,
count = v
}
end
table.sort(sortable_states,function(a,b)
return a.count > b.count
end)
local texel_stream = {}
for i=1,6 do
local subpixel_state = texel_data[i]
if subpixel_state == sortable_states[1].value then
texel_stream[i] = 1
elseif subpixel_state == sortable_states[2].value then
texel_stream[i] = 0
else
local sample_points = sampling_lookup[i]
for sample_index=1,5 do
local sample_subpixel_index = sample_points[sample_index]
local sample_state          = texel_data   [sample_subpixel_index]
local common_state_1 = sample_state == sortable_states[1].value
local common_state_2 = sample_state == sortable_states[2].value
if common_state_1 or common_state_2 then
texel_stream[i] = common_state_1 and 1 or 0
break
end
end
end
end
local char_num = 128
local stream_6 = texel_stream[6]
if texel_stream[1] ~= stream_6 then char_num = char_num + 1  end
if texel_stream[2] ~= stream_6 then char_num = char_num + 2  end
if texel_stream[3] ~= stream_6 then char_num = char_num + 4  end
if texel_stream[4] ~= stream_6 then char_num = char_num + 8  end
if texel_stream[5] ~= stream_6 then char_num = char_num + 16 end
local state_1,state_2
if #sortable_states > 1 then
state_1 = sortable_states[  stream_6+1].value
state_2 = sortable_states[2-stream_6  ].value
else
state_1 = sortable_states[1].value
state_2 = sortable_states[1].value
end
return char_num,state_1,state_2
end
local function base_n_rshift(n,base,shift)
return math.floor(n/(base^shift))
end
local real_entries = 0
local function generate_lookups()
for i = 0, 15 do
to_blit[2^i] = ("%x"):format(i)
end
for encoded_pattern=0,6^6 do
local subtexel_1 = base_n_rshift(encoded_pattern,6,0) % 6
local subtexel_2 = base_n_rshift(encoded_pattern,6,1) % 6
local subtexel_3 = base_n_rshift(encoded_pattern,6,2) % 6
local subtexel_4 = base_n_rshift(encoded_pattern,6,3) % 6
local subtexel_5 = base_n_rshift(encoded_pattern,6,4) % 6
local subtexel_6 = base_n_rshift(encoded_pattern,6,5) % 6
local pattern_lookup = {}
pattern_lookup[subtexel_6] = 5
pattern_lookup[subtexel_5] = 4
pattern_lookup[subtexel_4] = 3
pattern_lookup[subtexel_3] = 2
pattern_lookup[subtexel_2] = 1
pattern_lookup[subtexel_1] = 0
local pattern_identifier = generate_identifier(
pattern_lookup[subtexel_1],pattern_lookup[subtexel_2],
pattern_lookup[subtexel_3],pattern_lookup[subtexel_4],
pattern_lookup[subtexel_5],pattern_lookup[subtexel_6]
)
if not texel_character_lookup[pattern_identifier] then
real_entries = real_entries + 1
local character,sub_state_1,sub_state_2 = calculate_texel(
subtexel_1,subtexel_2,
subtexel_3,subtexel_4,
subtexel_5,subtexel_6
)
local color_1_location = pattern_lookup[sub_state_1] + 1
local color_2_location = pattern_lookup[sub_state_2] + 1
texel_foreground_lookup[pattern_identifier] = color_1_location
texel_background_lookup[pattern_identifier] = color_2_location
texel_character_lookup[pattern_identifier] = string.char(character)
end
end
end
pixelbox.internal.generate_lookups = generate_lookups
pixelbox.internal.calculate_texel  = calculate_texel
pixelbox.internal.make_pattern_id  = generate_identifier
pixelbox.internal.base_n_rshift    = base_n_rshift
function pixelbox.make_canvas_scanline(y_coord)
return setmetatable({},{__newindex=function(self,key,value)
if type(key) == "number" and key%1 ~= 0 then
error(("Tried to write a float pixel. x:%s y:%s"):format(key,y_coord),2)
else rawset(self,key,value) end
end})
end
function pixelbox.make_canvas(source_table)
local dummy_OOB = pixelbox.make_canvas_scanline("NONE")
local dummy_mt  = getmetatable(dummy_OOB)
function dummy_mt.tostring() return "pixelbox_dummy_oob" end
return setmetatable(source_table or {},{__index=function(_,key)
if type(key) == "number" and key%1 ~= 0 then
error(("Tried to write float scanline. y:%s"):format(key),2)
end
return dummy_OOB
end})
end
function pixelbox.setup_canvas(box,canvas_blank,color,keep_content)
for y=1,box.height do
local scanline
if not rawget(canvas_blank,y) then
scanline = pixelbox.make_canvas_scanline(y)
rawset(canvas_blank,y,scanline)
else
scanline = canvas_blank[y]
end
for x=1,box.width do
if not (scanline[x] and keep_content) then
scanline[x] = color
end
end
end
return canvas_blank
end
function pixelbox.restore(box,color,keep_existing,keep_content)
if not keep_existing then
local new_canvas = pixelbox.setup_canvas(box,pixelbox.make_canvas(),color)
box.canvas = new_canvas
box.CANVAS = new_canvas
else
pixelbox.setup_canvas(box,box.canvas,color,keep_content)
end
end
local color_lookup  = {}
local texel_body    = {0,0,0,0,0,0}
function box_object:render()
local term = self.term
local blit_line,set_cursor = term.blit,term.setCursorPos
local canv = self.canvas
local char_line,fg_line,bg_line = {},{},{}
local x_offset,y_offset = self.x_offset,self.y_offset
local width,height      = self.width,   self.height
local sy = 0
for y=1,height,3 do
sy = sy + 1
local layer_1 = canv[y]
local layer_2 = canv[y+1]
local layer_3 = canv[y+2]
local n = 0
for x=1,width,2 do
local xp1 = x+1
local b1,b2,b3,b4,b5,b6 =
layer_1[x],layer_1[xp1],
layer_2[x],layer_2[xp1],
layer_3[x],layer_3[xp1]
local char,fg,bg = " ",1,b1
local single_color = b2 == b1
and  b3 == b1
and  b4 == b1
and  b5 == b1
and  b6 == b1
if not single_color then
color_lookup[b6] = 5
color_lookup[b5] = 4
color_lookup[b4] = 3
color_lookup[b3] = 2
color_lookup[b2] = 1
color_lookup[b1] = 0
local pattern_identifier =
color_lookup[b2]       +
color_lookup[b3] * 3   +
color_lookup[b4] * 4   +
color_lookup[b5] * 20  +
color_lookup[b6] * 100
local fg_location = texel_foreground_lookup[pattern_identifier]
local bg_location = texel_background_lookup[pattern_identifier]
texel_body[1] = b1
texel_body[2] = b2
texel_body[3] = b3
texel_body[4] = b4
texel_body[5] = b5
texel_body[6] = b6
fg = texel_body[fg_location]
bg = texel_body[bg_location]
char = texel_character_lookup[pattern_identifier]
end
n = n + 1
char_line[n] = char
fg_line  [n] = to_blit[fg]
bg_line  [n] = to_blit[bg]
end
set_cursor(1+x_offset,sy+y_offset)
blit_line(
t_cat(char_line,""),
t_cat(fg_line,  ""),
t_cat(bg_line,  "")
)
end
end
function box_object:clear(color)
pixelbox.restore(self,to_blit[color or ""] and color or self.background,true,false)
end
function box_object:set_pixel(x,y,color)
self.canvas[y][x] = color
end
function box_object:set_canvas(canvas)
self.canvas = canvas
self.CANVAS = canvas
end
function box_object:resize(w,h,color)
self.term_width  = math.floor(w+0.5)
self.term_height = math.floor(h+0.5)
self.width       = math.floor(w+0.5)*2
self.height      = math.floor(h+0.5)*3
pixelbox.restore(self,color or self.background,true,true)
end
function pixelbox.new(terminal,bg,modules)
local box = {
modules = {module_functions={}}
}
box.background = bg or terminal.getBackgroundColor()
local w,h = terminal.getSize()
box.term  = terminal
setmetatable(box,{__index = function(_,key)
local module_fn = rawget(box.modules.module_functions,key)
if module_fn then
return box.modules[module_fn.id].__fn[module_fn.name]
end
return rawget(box_object,key)
end})
box.__pixelbox_lite = true
box.term_width  = w
box.term_height = h
box.width       = w*2
box.height      = h*3
box.x_offset = 0
box.y_offset = 0
pixelbox.restore(box,box.background)
if not pixelbox.initialized then
generate_lookups()
pixelbox.initialized = true
end
return box
end
return pixelbox
end)()
local BG = colors.cyan
local oldBG
local function drawLogo(ox,oy)
local box=pixelbox.new(term.current(),colors.white)
box:resize(16,6)
box.x_offset,box.y_offset=ox-1,oy-1
for y=1,18 do for x=1,32 do
local dx,dy=math.abs(x-16.5),math.abs(y-9.5)
local col=colors.white
local d=(dx/13)^4+(dy/8.6)^4
if d<=1 then
col=colors.lime
if d<0.5 then col=colors.green end
if x>=8 and x<=12 and y>=6 and y<=9 or x>=21 and x<=25 and y>=6 and y<=9 then col=colors.black end
if (x==9 or x==22) and y==6 then col=colors.white end
if x>=16 and x<=20 and y>=12 and y<=13 then col=colors.black end
if x>=6 and x<=10 and y==3 or x==6 and y<=5 and y>=3 then col=colors.white end
elseif y>=17 and dx<13 then col=colors.lightGray end
box:set_pixel(x,y,col)
end end
box:render()
end
local icons = {
{"kkkkkkkk","kwwwwwwk","kbbbbbbk","kbbbbbbk","kbbbbbbk","kwwwwwwk","kwwwkkwk","kkkkkkkk","........"},
{"kkkkkkkk","kbbbbyyk","kbbbbyyk","kbbbbbbk","kbbggbbk","kbggggbk","kggggggk","kkkkkkkk","........"},
{"kkkkkkkk","kbbbbbbk","kkkkkkkk","kwwwwwwk","kwkkkwwk","kwwwwwwk","kwkkkkwk","kkkkkkkk","........"},
{"kkkkkkk.","kbggggbk","kbggkgbk","kbbbbbbk","kbwwwwbk","kbwkkwbk","kbwwwwbk","kkkkkkkk","........"},
{"kkkkkkkk","kllkwwwk","klkkwkwk","kllkwwwk","klkkkwwk","klwwwwlk","kllkkllk","kkkkkkkk","........"},
{".k.kk.k.","kkkkkkkk",".kggggk.","kkgyygkk",".kgyygk.","kkggggkk",".kkkkkk.",".k.kk.k.","........"},
{"...rr...","..rrrr..",".rrwwrr.","rrwrrwrr",".rwwwwr.","..wrrw..",".kkkkkk.","kkkkkkkk","........"},
{"..kkkk..",".kbggbk.","kbggbbbk","kgggbggk","kbgbbggk","kbbbbgbk",".kbbbbk.","..kkkk..","........"},
}
local pal = {k=colors.black,w=colors.white,b=colors.blue,l=colors.lightBlue,g=colors.lime,y=colors.yellow,r=colors.red}
local function drawIcon(i,ox,oy)
local box=pixelbox.new(term.current(),BG)
box:resize(4,3)
box.x_offset,box.y_offset=ox-1,oy-1
for y,row in ipairs(icons[i]) do for x=1,8 do
box:set_pixel(x,y,pal[row:sub(x,x)] or BG)
end end
box:render()
end
local function fillRect(x, y, w, h, bg)
term.setBackgroundColor(bg)
local line = string.rep(" ", w)
for row = 0, h - 1 do
term.setCursorPos(x, y + row)
term.write(line)
end
end
local function center(y, text, x, w, fg, bg)
text = text:sub(1, w)
term.setCursorPos(x + c((w - #text) / 2), y)
term.setTextColor(fg)
term.setBackgroundColor(bg)
term.write(text)
end
local drawnBg = false
local termW, termH = 51, 19
local cardX, cardY, cardW, cardH = 1, 1, 36, 12
local perRow, iconRows, iconY, shownIcons = 8, 1, 16, 0
local function bootRu()local p="/.slimeos/prefs.tbl"if not fs.exists(p)or fs.isDir(p)then return false end;local f=fs.open(p,"r")if not f then return false end;local s=f.readAll()or""f.close()return s:match('language%s*=%s*"ru"')~=nil end
local function bootTr(s)if not bootRu()then return s end;local t={["Welcome to SlimeOS"]="\196\238\225\240\238 \239\238\230\224\235\238\226\224\242\252 \226 SlimeOS",["Starting Up..."]="\199\224\239\243\241\234...",["Loading System..."]="\199\224\227\240\243\231\234\224 \241\232\241\242\229\236\251...",["Loading Finder..."]="\199\224\227\240\243\231\234\224 Finder..."};return t[s]or(s:gsub("^Loading (.*)%.%.%.$","\199\224\227\240\243\231\234\224: %1..."))end
function bootUI.draw(progress, status, extCount)
status = bootTr(status)
if not drawnBg then
termW, termH = term.getSize()
if term.setCursorBlink then term.setCursorBlink(false) end
if term.setPaletteColour then
oldBG = { term.getPaletteColour(BG) }
term.setPaletteColour(BG, 0x6668B4)
end
perRow = termW >= 39 and 8 or 4
iconRows = math.ceil(#icons / perRow)
iconY = termH - iconRows * 3 + 1
cardW = math.min(termW - 2, 36)
cardH = math.max(5, math.min(12, iconY - 1))
cardX = c((termW - cardW) / 2) + 1
cardY = c((iconY - 1 - cardH) / 2) + 1
drawnBg = true
fillRect(1, 1, termW, termH, BG)
fillRect(cardX + 1, cardY + 1, cardW, cardH, colors.gray)
fillRect(cardX, cardY, cardW, cardH, colors.white)
if cardH >= 12 then
drawLogo(cardX + c((cardW - 16) / 2), cardY + 1)
end
if cardH >= 7 then
center(cardY + cardH - 5, "SlimeOS 3.0", cardX, cardW, colors.black, colors.white)
end
center(cardY + cardH - 4, bootTr("Welcome to SlimeOS"), cardX, cardW, colors.gray, colors.white)
end
local barW = cardW - 8
local barX = cardX + 4
local barY = cardY + cardH - 3
local filled = c(barW * math.max(0, math.min(1, progress or 0)) + 0.5)
term.setCursorPos(barX - 1, barY)
term.blit("\149", "f", "0")
term.blit(string.rep("\143", filled), string.rep("b", filled), string.rep("3", filled))
term.blit(string.rep("\143", barW - filled), string.rep("8", barW - filled), string.rep("8", barW - filled))
term.blit("\149", "0", "f")
local st = tostring(status or "Starting Up..."):sub(1, cardW - 2)
fillRect(cardX, barY + 1, cardW, 1, colors.white)
center(barY + 1, st, cardX, cardW, colors.gray, colors.white)
local want = math.min(#icons, extCount or 0)
for i = shownIcons + 1, want do
local row = c((i - 1) / perRow)
local col = (i - 1) % perRow
local step = math.min(5, c(termW / perRow))
local x0 = c((termW - (perRow * step - (step - 4))) / 2) + 1
drawIcon(i, x0 + col * step, iconY + row * 3)
end
if want > shownIcons then shownIcons = want end
end
function bootUI.finish()
if oldBG then term.setPaletteColour(BG, (table.unpack or unpack)(oldBG)) oldBG = nil end
end
end
local function ap()os.queueEvent("slimeos_boot")os.pullEvent("slimeos_boot")end
do
if fs.exists("/.slimeos/update/previous") and not fs.exists("/.slimeos/update/journal") then
pcall(fs.delete, "/.slimeos/update/previous")
end
local bp = "/SlimeOS_Boot.lua"
if fs.exists(bp) and not fs.isDir(bp) then
local f = fs.open(bp, "r")
if f then
local cur = f.readAll() or ""
f.close()
if cur:find("Welcome to SlimeOS", 1, true) or cur:find("{6,10,13}", 1, true) or cur:find(" [==] ", 1, true) then
local w = fs.open(bp, "w")
if w then
w.write([===[local function a(b,c,d)term.setBackgroundColor(colors.lightGray)term.setTextColor(colors.black)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local w,h=term.getSize()local bw=math.min(w-4,42)local bx=math.max(2,math.floor((w-bw)/2)+1)local by=math.max(2,math.floor((h-7)/2)+1)for r=0,6 do term.setCursorPos(bx+1,by+r+1)term.setBackgroundColor(colors.gray)term.write(string.rep(" ",bw))term.setCursorPos(bx,by+r)term.setBackgroundColor(r==0 and colors.blue or colors.white)term.write(string.rep(" ",bw))end;term.setCursorPos(bx+2,by)term.setBackgroundColor(colors.blue)term.setTextColor(colors.white)term.write("SlimeOS")term.setBackgroundColor(colors.white)term.setTextColor(colors.black)term.setCursorPos(bx+2,by+2)term.write((b or""):sub(1,bw-4))if c then term.setCursorPos(bx+2,by+3)term.write(c:sub(1,bw-4))end;if d then term.setCursorPos(bx+2,by+5)term.setTextColor(colors.gray)term.write(d:sub(1,bw-4))end end;local e={"BBBBBBBBBBB.","BBLLLLLLBBBB","BBLLLBBLBBBB","BBLLLBBLBBBB","BBLLLLLLBBBB","BBBBBBBBBBBB","BBBBBBBBBBBB","BWWWWWWWWWWB","BWBBBBBBBBWB","BWWWWWWWWWWB","BWBBBBBBWWWB","BBBBBBBBBBBB"}local f={["."]=colors.lightGray,B=colors.blue,L=colors.lightGray,W=colors.white}local function g(cx,cy)local bg,fg,bits=nil,nil,{}for py=0,2 do for px=0,1 do local c=f[e[cy*3+py+1]:sub(cx*2+px+1,cx*2+px+1)]if not bg then bg=c elseif c~=bg and not fg then fg=c end;bits[#bits+1]=c end end;if not fg then fg=bg end;local br=bits[6]local z=0;for i=1,5 do if bits[i]~=br then z=z+2^(i-1)end end;return string.char(128+z),(bg==br and fg or bg),br end;local function N(O)local w,h=term.getSize()term.setBackgroundColor(colors.lightGray)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local cx,cy=math.max(1,math.floor((w-6)/2)+1),math.max(1,math.floor((h-4)/2)+1)for j=0,3 do for i=0,5 do local ch,fg,bg=g(i,j)term.setCursorPos(cx+i,cy+j)term.setTextColor(fg)term.setBackgroundColor(bg)term.write(ch)end end;term.setCursorPos(cx+2,cy+2)term.setTextColor(O and colors.blue or colors.white)term.setBackgroundColor(colors.white)term.write(O and"?"or" ")end;local function W()local X=nil;for _,U in ipairs(peripheral.getNames())do local Y,Z=pcall(peripheral.getType,U)if Y and Z=="drive"then local _,a0=pcall(disk.hasData,U)if _ and a0 then local a1,a2=pcall(disk.getMountPath,U)if a1 and type(a2)=="string"and a2~=""then local a3=fs.combine(a2,"SlimeOS.lua")if fs.exists(a3)and not fs.isDir(a3)then local a4=fs.combine(a2,"System Folder/System")if fs.exists(a4)and not fs.isDir(a4)then return a3 end;local a5=fs.combine(a2,".slimeos/System.pack.lua")if not X and fs.exists(a5)and not fs.isDir(a5)then X=a3 end end end end end end;return X end;local function a6(a7)local a8=true;local a9=a7 and os.startTimer(0.65)or nil;while true do local aa={os.pullEventRaw()}if aa[1]=="terminate"then return false end;if a7 and aa[1]=="timer"and aa[2]==a9 then a8=not a8;N(a8)a9=os.startTimer(0.65)elseif aa[1]=="disk"or aa[1]=="disk_eject"or aa[1]=="peripheral"or aa[1]=="peripheral_detach"or aa[1]=="key"then return true end end end;while true do local ab=W()if ab then local ac,ad=pcall(shell.run,"/"..fs.combine("",ab))a("SlimeOS has stopped.",ac and"Press a key to restart it."or tostring(ad):sub(1,38),"Ctrl+T returns to the shell.")if not a6(false)then return end else N(true)if not a6(true)then return end end end]===])
w.close()
end
end
end
end
end
bootUI.chime()
bootUI.draw(0.05, "Starting Up...", 0)
local aq=shell.getRunningProgram()or"SlimeOS.lua"local ar=fs.getDir(aq)local as=loadfile
bootUI.draw(0.15, "Loading System...", 1)
local at=fs.combine(ar,"System Folder/System")local au,av=as(at,"t",_ENV or getfenv())if not au then error("Cannot load SlimeOS System pack: "..tostring(av),0)end;local aw,ax=pcall(au)au=nil;if type(collectgarbage)=="function"then collectgarbage("collect")end;if not aw or type(ax)~="table"then error("SlimeOS System pack is damaged: "..tostring(ax),0)end
bootUI.draw(0.25, "Loading Finder...", 2)
local ay=fs.combine(ar,"System Folder/Finder")local az,aA=as(ay,"t",_ENV or getfenv())if not az then error("Cannot load SlimeOS Finder: "..tostring(aA),0)end;local aB,aC=pcall(az)az=nil;if not aB or type(aC)~="table"then error("SlimeOS Finder is damaged: "..tostring(aC),0)end;for a5,aD in ipairs(aC)do ax[#ax+1]=aD end;aC=nil;local aE,aF={},0;for a5,aD in ipairs(ax)do if type(aD)~="table"or type(aD[1])~="string"or type(aD[2])~="number"or type(aD[3])~="number"or type(aD[4])~="string"or aE[aD[1]]then error("Invalid entry in SlimeOS System pack",0)end;aE[aD[1]]=aD;if aD[1]:match("^%.slimeos/lib/")then aF=aF+1 end end;if aF==0 then error("SlimeOS System pack has no libraries",0)end
local LAZY={}for _,n in ipairs({"clipboard","clock","about","devices","calculator","slimecloud","music"})do local k=".slimeos/lib/apps/"..n..".lua"if aE[k]then LAZY[k]=true;aF=aF-1 end end
if aE[".slimeos/lib/pixelbox.lua"]then aF=aF-1 end;local PBX
local totalLibs=aF
local function aG(aD)if not aD or type(aD[4])~="string"then return nil,"Missing packed system component"end;local aH=aD[4]aD[4]=nil;local ak=J(h(aH))aH=nil;if#ak~=aD[2]or ah(ak)~=aD[3]then return nil,"Checksum mismatch: "..aD[1]end;return ak end
local aI=ai.loadfile or as;local aJ
aJ=function(aK,aL,am)
local aM=tostring(aK):gsub("^/+","")
local aN=aM:find("%.slimeos/lib/")
local aO=aN and aM:sub(aN)or nil
local aD=aO and aE[aO]
if aD and aD[4]then
if aO==".slimeos/lib/pixelbox.lua"then if not PBX then local keep=aD[4]local src,e1=aG(aD)aD[4]=keep;if not src then return nil,e1 end;PBX=aj(src,aK,am or ai)()end;return function()return PBX end end
if LAZY[aO]then local keep=aD[4]local src,e1=aG(aD)aD[4]=keep;if not src then return nil,e1 end;return aj(src,aK,am or ai)end
local ak,aP=aG(aD)
if not ak then return nil,aP end
local an,ao=aj(ak,aK,am or ai)
ak=nil
if not an then return nil,ao end
aE[aO]=nil
aF=aF-1
local doneLibs=totalLibs-aF
local libLabel=aO:match("([^/]+)%.lua$")or"module"
bootUI.draw(0.25+0.70*(doneLibs/totalLibs),"Loading "..libLabel.."...",2+c(doneLibs/3))
if doneLibs%4==0 or aF<=0 then ap()end
if aF<=0 then
bootUI.draw(1,"Welcome to SlimeOS",8)
if type(sleep)=="function"then sleep(0.15)end
bootUI.finish()
ax=nil
if type(collectgarbage)=="function"then collectgarbage("collect")end
end
return an
end
return as(aK,aL,am)
end
local aQ=aE["SlimeOS.lua"]local aR,aS=aG(aQ)if not aR then error(aS,0)end;local aT,aU=aj(aR,aq,ai)aR=nil;aE["SlimeOS.lua"]=nil;if not aT then error(aU,0)end;ai.loadfile=aJ;local aV,aW=xpcall(aT,debug.traceback)ai.loadfile=aI;if not aV then error(aW,0)end
]=]},
{"Finder", [=[
return {
{".slimeos/lib/finder.lua", 14129, 4244599381, [==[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]==]},
{".slimeos/lib/finderutil.lua", 5938, 1511037168, [==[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]==]},
}
]=]},
{"Imagewriter", [=[
--builtin:imagewriter
local a={}function a.text(b,c,d)if not b.newPage()then return false,"The printer is out of paper or ink."end;b.setPageTitle(c)local e,f=b.getPageSize()local g,h=1,1;for i in(d.."\n"):gmatch("([^\r\n]*)\r?\n")do local j={}if i==""then j[1]=""end;for k=1,#i,e do j[#j+1]=i:sub(k,k+e-1)end;for l,m in ipairs(j)do if g>f then b.endPage()if not b.newPage()then return false,"Out of paper or ink after "..h.." page(s)."end;h=h+1;b.setPageTitle(c.." ("..h..")")g=1 end;b.setCursorPos(1,g)b.write(m)g=g+1 end end;b.endPage()return true end;function a.image(b,c,n,o,p)if not b.newPage()then return false,"Printer needs paper and ink"end;local e,f=b.getPageSize()local u=string.char(127)b.setPageTitle(c)local sc=math.max(1,o/e,p/f)local dw=math.max(1,math.min(e,math.floor(o/sc)))local dh=math.max(1,math.min(f,math.floor(p/sc)))local ox=math.floor((e-dw)/2)local oy=math.floor((f-dh)/2)for gy=1,dh do local y0=math.floor((gy-1)*sc)+1;local y1=math.min(p,math.max(y0,math.floor(gy*sc)))local z={}for gx=1,dw do local x0=math.floor((gx-1)*sc)+1;local x1=math.min(o,math.max(x0,math.floor(gx*sc)))local hit=false;for py=y0,y1 do local row=n[py]if row then for px=x0,x1 do local v=row[px]if v and v~=colors.white then hit=true;break end end end;if hit then break end end;z[gx]=hit and u or" "end;b.setCursorPos(ox+1,oy+gy)b.write(table.concat(z))end;if not b.endPage()then return false,"Could not finish print page 1"end;return true,"Printed 1 page(s)"end;return a
]=]},
{"Updater", [=[
local trU;do local ru=false;local p="/.slimeos/prefs.tbl"if fs.exists(p)and not fs.isDir(p)then local f=fs.open(p,"r")if f then ru=(f.readAll()or""):match('language%s*=%s*"ru"')~=nil;f.close()end end;local W={["SlimeOS System Update"]="\206\225\237\238\226\235\229\237\232\229 \241\232\241\242\229\236\251 SlimeOS",["A previous update did not finish."]="\207\240\238\248\235\238\229 \238\225\237\238\226\235\229\237\232\229 \237\229 \231\224\226\229\240\248\229\237\238.",["Put the previous System files back?"]="\194\229\240\237\243\242\252 \239\240\229\230\237\232\229 \244\224\233\235\251 \241\232\241\242\229\236\251?",["Previous files restored."]="\207\240\229\230\237\232\229 \244\224\233\235\251 \226\238\241\241\242\224\237\238\226\235\229\237\251.",["Could not restore:"]="\205\229 \243\228\224\235\238\241\252 \226\238\241\241\242\224\237\238\226\232\242\252:",["HTTP is turned off on this server or computer."]="HTTP \226\251\234\235\254\247\229\237 \237\224 \241\229\240\226\229\240\229 \232\235\232 \234\238\236\239\252\254\242\229\240\229.",["Checking for updates..."]="\207\240\238\226\229\240\234\224 \238\225\237\238\226\235\229\237\232\233...",["Your System software is up to date."]="\211 \226\224\241 \239\238\241\235\229\228\237\255\255 \226\229\240\241\232\255 \241\232\241\242\229\236\251.",["Download and install it?"]="\209\234\224\247\224\242\252 \232 \243\241\242\224\237\238\226\232\242\252?",["Not enough free space on the computer's drive."]="\204\224\235\238 \236\229\241\242\224 \237\224 \228\232\241\234\229 \234\238\236\239\252\254\242\229\240\224.",["Not enough free space on the System Disk."]="\204\224\235\238 \236\229\241\242\224 \237\224 \228\232\241\234\229 \241\232\241\242\229\236\251.",["Installing..."]="\211\241\242\224\237\238\226\234\224...",["The previous System software was put back."]="\207\240\229\230\237\255\255 \241\232\241\242\229\236\224 \226\238\231\226\240\224\249\229\237\224.",["Could not put back everything:"]="\194\229\240\237\243\242\252 \243\228\224\235\238\241\252 \237\229 \226\241\184:",["The computer will restart now."]="\202\238\236\239\252\254\242\229\240 \239\229\240\229\231\224\227\240\243\231\232\242\241\255.",["The update server sent an unreadable manifest."]="\209\229\240\226\229\240 \239\240\232\241\235\224\235 \237\229\247\232\242\224\229\236\251\233 \236\224\237\232\244\229\241\242.",["Press any key..."]="\205\224\230\236\232\242\229 \234\235\224\226\232\248\243...",["earlier version"]="\240\224\237\237\255\255 \226\229\240\241\232\255",["unknown"]="\237\229\232\231\226\229\241\242\237\238",["copy is incomplete"]="\234\238\239\232\255 \237\229\239\238\235\237\224\255",["file and its backup copy are missing"]="\237\229\242 \244\224\233\235\224 \232 \229\227\238 \234\238\239\232\232"};local P={{"^Cannot save (.*) on the computer's drive%.$","\205\229 \241\238\245\240\224\237\232\242\252 %1 \237\224 \228\232\241\234\229."},{"^Copies are in (.*)$","\202\238\239\232\232 \226 %1"},{"^Installed: (.*) %(build (%d+)%)$","\211\241\242\224\237\238\226\235\229\237\238: %1 (\241\225\238\240\234\224 %2)"},{"^Installed: (.*)$","\211\241\242\224\237\238\226\235\229\237\238: %1"},{"^Server: (.*)$","\209\229\240\226\229\240: %1"},{"^This address is not allowed: (.*)$","\192\228\240\229\241 \231\224\239\240\229\249\229\237: %1"},{"^New: (.*) %(build (%d+)%), (%d+) KB$","\205\238\226\224\255: %1 (\241\225\238\240\234\224 %2), %3 \202\193"},{"^Downloading (.*)%.%.%. $","\199\224\227\240\243\231\234\224 %1... "},{"^Cannot download (.*)$","\205\229 \241\234\224\247\224\237\238: %1"},{"^Cannot write (.*)$","\205\229 \231\224\239\232\241\224\242\252 %1"},{"^Cannot back up (.*)$","\205\229\242 \234\238\239\232\232: %1"},{"^Verification failed: (.*)$","\207\240\238\226\229\240\234\224 \237\229 \239\240\238\233\228\229\237\224: %1"},{"^Update failed: (.*)$","\209\225\238\233 \238\225\237\238\226\235\229\237\232\255: %1"},{"^Copies of the old files are in (.*)$","\209\242\224\240\251\229 \244\224\233\235\251 \226 %1"},{"^System updated to (.*)$","\209\232\241\242\229\236\224 \238\225\237\238\226\235\229\237\224: %1"},{"^The update manifest is incomplete (.*)$","\204\224\237\232\244\229\241\242 \237\229\239\238\235\237\251\233 %1"},{"^(.*) arrived damaged or the server is still updating%. Try again later%.$","%1 \239\238\226\240\229\230\228\229\237 \232\235\232 \241\229\240\226\229\240 \238\225\237\238\226\235\255\229\242\241\255. \207\238\226\242\238\240\232\242\229 \239\238\231\230\229."}};trU=function(s)s=tostring(s)if not ru then return s end;if W[s]then return W[s]end;for _,x in ipairs(P)do local r,c=s:gsub(x[1],x[2])if c>0 then return r end end;return s end end;local a="https://raw.githubusercontent.com/nemudry1337/slimeos/main/update/"local b=".slimeos/update"local c,d,e=b.."/new",b.."/previous",b.."/journal"local f={{"Finder","System Folder/Finder"},{"Imagewriter","System Folder/Imagewriter"},{"Updater","System Folder/System Update"},{"System","System Folder/System"},{"Loader","SlimeOS.lua"}}local g=...local h=fs.combine("",type(g)=="string"and g or fs.getDir(fs.getDir(shell.getRunningProgram())))if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))then for _,sn in ipairs(peripheral.getNames())do local okT,tp=pcall(peripheral.getType,sn)if okT and tp=="drive"then local okD,hd=pcall(disk.hasData,sn)if okD and hd then local okM,mp=pcall(disk.getMountPath,sn)if okM and type(mp)=="string"and mp~=""then if fs.exists(fs.combine(mp,"SlimeOS.lua"))or fs.exists(fs.combine(mp,"System Folder/System"))or fs.exists(fs.combine(mp,".slimeos/System.pack.lua"))then h=fs.combine("",mp)break end end end end end end;if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))and(fs.exists("SlimeOS.lua")or fs.exists("System Folder/System"))then h=""end;local function i(j)local k,l=1,0;for m=1,#j do k=(k+j:byte(m))%65521;l=(l+k)%65521 end;return l*65536+k end;local function n(o)if not fs.exists(o)or fs.isDir(o)then return nil end;local p=fs.open(o,"rb")if not p then return nil end;local q=p.readAll()p.close()return q end;local function r(o,q)local s=fs.getDir(o)if s~=""and not fs.exists(s)then fs.makeDir(s)end;local p,t=fs.open(o,"wb")if not p then error("Cannot write "..o..": "..tostring(t),0)end;p.write(q)p.close()end;local function u(o,v,w)local x=n(o)return x~=nil and#x==v and i(x)==w end;local function y(z)print(trU(z))end;local function A(o)local B=fs.getFreeSpace(o)return type(B)=="number"and B or math.huge end;local function C(D)write(trU(D).." (y/n) ")while true do local E,F=os.pullEvent("char")F=F:lower()if F=="y"or F=="n"then print(F)return F=="y"end end end;local function G()print("")print(trU("Press any key..."))os.pullEvent("key")end;local function H()local p=fs.open(fs.combine(h,"System Folder/System"),"r")if not p then return 0,"unknown"end;local I=p.readLine()or""p.close()local J,K=I:match("^%-%- SlimeOS System (.-) build (%d+)$")if K then return tonumber(K),J end;return 0,"earlier version"end;local function L()local z=n(e)if not z then return true end;local M={}for E,B in ipairs(f)do local N=z:match("\n"..B[1].." (%d)")or z:match("^"..B[1].." (%d)")local O=fs.combine(h,B[2])local P,t=pcall(function()if N=="1"then local Q=d.."/"..B[1]if fs.exists(Q)then if fs.exists(O)then fs.delete(O)end;fs.copy(Q,O)if fs.getSize(O)~=fs.getSize(Q)then error("copy is incomplete",0)end elseif not fs.exists(O)then error("file and its backup copy are missing",0)end elseif N=="0"and fs.exists(O)then fs.delete(O)end end)if not P then M[#M+1]=B[2].." ("..tostring(t)..")"end end;if#M==0 then fs.delete(e)end;return#M==0,M end;local function R(S,T)local p,t=http.get(S..T.."?t="..os.epoch("utc"),nil,true)if not p then error("Cannot download "..T..": "..tostring(t),0)end;local U=p.getResponseCode and p.getResponseCode()or 200;local q=p.readAll()p.close()if U~=200 or not q then error("Cannot download "..T.." (HTTP "..tostring(U)..")",0)end;return q end;local function V(z)local W={files={}}for I in z:gmatch("[^\r\n]+")do local X,Y=I:match("^(%S+)%s*(.*)$")if X=="slimeos-update"then W.format=tonumber(Y)elseif X=="build"then W.build=tonumber(Y)elseif X=="version"then W.version=Y elseif X=="file"then local T,v,w=Y:match("^(%S+) (%d+) (%d+)$")if T then W.files[T]={size=tonumber(v),sum=tonumber(w)}end end end;if W.format~=1 or not W.build or not W.version or W.version==""then error("The update server sent an unreadable manifest.",0)end;for E,B in ipairs(f)do local Z=W.files[B[1]]if not Z or Z.size<1 or Z.size>200000 then error("The update manifest is incomplete ("..B[1]..").",0)end end;return W end;local function _()y("SlimeOS System Update")y("---------------------")if fs.exists(e)then y("A previous update did not finish.")if C("Put the previous System files back?")then local P,M=L()if P then y("Previous files restored.")else y("Could not restore:")for E,B in ipairs(M)do y(" "..B)end;y("Copies are in /"..d)end;G()return else fs.delete(e)end end;local K,a0=H()y("Installed: "..a0 ..(K>0 and" (build "..K..")"or""))local S=a;local a1=n(fs.combine(h,"System Folder/Update Server"))if a1 and a1:match("^https?://")and not a1:find("YOUR_USER",1,true)then S=a1:match("^(%S+)")end;if not S:match("/$")then S=S.."/"end;if not http then y("HTTP is turned off on this server or computer.")return G()end;y("Server: "..S)local a2,a3=http.checkURL(S.."manifest")if not a2 then y("This address is not allowed: "..tostring(a3))return G()end;y("Checking for updates...")local W=V(R(S,"manifest"))if W.build==K then y("Your System software is up to date.")return G()end;local a4,a5,a6,a7=0,{},0,0;for E,B in ipairs(f)do local Z=W.files[B[1]]local O=fs.combine(h,B[2])local a8=fs.exists(O)and not fs.isDir(O)and fs.getSize(O)or 0;a4=a4+Z.size;a7=a7+Z.size-a8;if a7>a6 then a6=a7 end;a5[#a5+1]={name=B[1],target=O,info=Z,had=fs.exists(O)}end;y("")y("New: "..W.version.." (build "..W.build.."), "..math.ceil(a4/1024).." KB")if not C("Download and install it?")then return end;if A("")<a4*2+8192 then error("Not enough free space on the computer's drive.",0)end;if A(h)<a6+256 then error("Not enough free space on the System Disk.",0)end;fs.delete(c)fs.makeDir(c)for m,a9 in ipairs(a5)do write(trU("Downloading "..a9.name.." ("..m.."/"..#a5 ..")... "))local q=R(S,a9.name)if#q~=a9.info.size or i(q)~=a9.info.sum then error(a9.name.." arrived damaged or the server is still updating. Try again later.",0)end;r(c.."/"..a9.name,q)if not u(c.."/"..a9.name,a9.info.size,a9.info.sum)then error("Cannot save "..a9.name.." on the computer's drive.",0)end;print("ok")end;y("Installing...")fs.delete(d)fs.makeDir(d)local aa={}for E,a9 in ipairs(a5)do aa[#aa+1]=a9.name.." "..(a9.had and"1"or"0")end;r(e,table.concat(aa,"\n").."\n")local P,t=pcall(function()for E,a9 in ipairs(a5)do if a9.had then local ab=d.."/"..a9.name..".tmp"fs.copy(a9.target,ab)if fs.getSize(ab)~=fs.getSize(a9.target)then error("Cannot back up "..a9.name,0)end;fs.move(ab,d.."/"..a9.name)end end;for E,a9 in ipairs(a5)do local td=fs.getDir(a9.target)if td~=""and not fs.exists(td)then fs.makeDir(td)end;if fs.exists(a9.target)then fs.delete(a9.target)end;fs.copy(c.."/"..a9.name,a9.target)if not u(a9.target,a9.info.size,a9.info.sum)then error("Verification failed: "..a9.name,0)end end end)if not P then y("Update failed: "..tostring(t))local ac,M=L()if ac then y("The previous System software was put back.")else y("Could not put back everything:")for E,B in ipairs(M)do y(" "..B)end;y("Copies of the old files are in /"..d)end;return G()end;if fs.exists("/SlimeOS_Boot.lua")and not fs.isDir("/SlimeOS_Boot.lua")and not(n("/SlimeOS_Boot.lua")or""):find("/SlimeOS/SlimeOS.lua",1,true)then pcall(r,"/SlimeOS_Boot.lua",[===[local function a(b,c,d)do local p="/.slimeos/prefs.tbl"local f=fs.exists(p)and not fs.isDir(p)and fs.open(p,"r")if f then local s=f.readAll()or""f.close()if s:match('language%s*=%s*"ru"')then local t={["SlimeOS has stopped."]="SlimeOS \238\241\242\224\237\238\226\235\229\237.",["Press a key to restart it."]="\205\224\230\236\232\242\229 \234\235\224\226\232\248\243 \228\235\255 \231\224\239\243\241\234\224.",["Ctrl+T returns to the shell."]="Ctrl+T - \226\251\245\238\228 \226 shell."};b,c,d=t[b]or b,c and(t[c]or c),d and(t[d]or d)end end end;term.setBackgroundColor(colors.lightGray)term.setTextColor(colors.black)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local w,h=term.getSize()local bw=math.min(w-4,42)local bx=math.max(2,math.floor((w-bw)/2)+1)local by=math.max(2,math.floor((h-7)/2)+1)for r=0,6 do term.setCursorPos(bx+1,by+r+1)term.setBackgroundColor(colors.gray)term.write(string.rep(" ",bw))term.setCursorPos(bx,by+r)term.setBackgroundColor(r==0 and colors.blue or colors.white)term.write(string.rep(" ",bw))end;term.setCursorPos(bx+2,by)term.setBackgroundColor(colors.blue)term.setTextColor(colors.white)term.write("SlimeOS")term.setBackgroundColor(colors.white)term.setTextColor(colors.black)term.setCursorPos(bx+2,by+2)term.write((b or""):sub(1,bw-4))if c then term.setCursorPos(bx+2,by+3)term.write(c:sub(1,bw-4))end;if d then term.setCursorPos(bx+2,by+5)term.setTextColor(colors.gray)term.write(d:sub(1,bw-4))end end;local e={"BBBBBBBBBBB.","BBLLLLLLBBBB","BBLLLBBLBBBB","BBLLLBBLBBBB","BBLLLLLLBBBB","BBBBBBBBBBBB","BBBBBBBBBBBB","BWWWWWWWWWWB","BWBBBBBBBBWB","BWWWWWWWWWWB","BWBBBBBBWWWB","BBBBBBBBBBBB"}local f={["."]=colors.lightGray,B=colors.blue,L=colors.lightGray,W=colors.white}local function g(cx,cy)local bg,fg,bits=nil,nil,{}for py=0,2 do for px=0,1 do local c=f[e[cy*3+py+1]:sub(cx*2+px+1,cx*2+px+1)]if not bg then bg=c elseif c~=bg and not fg then fg=c end;bits[#bits+1]=c end end;if not fg then fg=bg end;local br=bits[6]local z=0;for i=1,5 do if bits[i]~=br then z=z+2^(i-1)end end;return string.char(128+z),(bg==br and fg or bg),br end;local function N(O)local w,h=term.getSize()term.setBackgroundColor(colors.lightGray)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local cx,cy=math.max(1,math.floor((w-6)/2)+1),math.max(1,math.floor((h-4)/2)+1)for j=0,3 do for i=0,5 do local ch,fg,bg=g(i,j)term.setCursorPos(cx+i,cy+j)term.setTextColor(fg)term.setBackgroundColor(bg)term.write(ch)end end;term.setCursorPos(cx+2,cy+2)term.setTextColor(O and colors.blue or colors.white)term.setBackgroundColor(colors.white)term.write(O and"?"or" ")end;local function W()local X=nil;for _,U in ipairs(peripheral.getNames())do local Y,Z=pcall(peripheral.getType,U)if Y and Z=="drive"then local _,a0=pcall(disk.hasData,U)if _ and a0 then local a1,a2=pcall(disk.getMountPath,U)if a1 and type(a2)=="string"and a2~=""then local a3=fs.combine(a2,"SlimeOS.lua")if fs.exists(a3)and not fs.isDir(a3)then local a4=fs.combine(a2,"System Folder/System")if fs.exists(a4)and not fs.isDir(a4)then return a3 end;local a5=fs.combine(a2,".slimeos/System.pack.lua")if not X and fs.exists(a5)and not fs.isDir(a5)then X=a3 end end end end end end;return X end;local function a6(a7)local a8=true;local a9=a7 and os.startTimer(0.65)or nil;while true do local aa={os.pullEventRaw()}if aa[1]=="terminate"then return false end;if a7 and aa[1]=="timer"and aa[2]==a9 then a8=not a8;N(a8)a9=os.startTimer(0.65)elseif aa[1]=="disk"or aa[1]=="disk_eject"or aa[1]=="peripheral"or aa[1]=="peripheral_detach"or aa[1]=="key"then return true end end end;while true do local ab=W()if ab then local ac,ad=pcall(shell.run,"/"..fs.combine("",ab))a("SlimeOS has stopped.",ac and"Press a key to restart it."or tostring(ad):sub(1,38),"Ctrl+T returns to the shell.")if not a6(false)then return end else N(true)if not a6(true)then return end end end]===])end;fs.delete(d)for _,ob in ipairs({".slimeos/System.pack.lua",".slimeos/Finder.pack.lua",".slimeos/lib"})do local op=fs.combine(h,ob)if fs.exists(op)then pcall(fs.delete,op)end end;local usp=fs.combine(h,"System Folder/Update Server")if not fs.exists(usp)or(n(usp)or""):find("YOUR_USER",1,true)then pcall(r,usp,S.."\n")end;fs.delete(e)fs.delete(c)y("")y("System updated to "..W.version.." (build "..W.build..").")y("The computer will restart now.")G()os.reboot()end;local P,t=pcall(_)if not P then print("")print(tostring(t))G()end
]=]},
{"SlimeOS.disk2", [=[
11]=]},
},
}
-- Platinum (Mac OS 9 style) interface, 51x19 color terminal
local ui = {}
local W, H = term.getSize()
assert(term.isColor() and W >= 51 and H >= 19, "An Advanced Computer is required")
local PAL = { [colors.white] = 0xFFFFFF, [colors.black] = 0x000000, [colors.lightGray] = 0xDDDDDD,
  [colors.gray] = 0x808080, [colors.lightBlue] = 0x7070B4, [colors.blue] = 0x5555C0,
  [colors.cyan] = 0xAAAAEE, [colors.lime] = 0x55CC33, [colors.green] = 0x115533 }
local saved = {}
for c, rgb in pairs(PAL) do
  saved[c] = { term.getPaletteColour(c) }
  term.setPaletteColour(c, rgb)
end
function ui.close()
  for c, v in pairs(saved) do term.setPaletteColour(c, v[1], v[2], v[3]) end
  term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
  term.clear() term.setCursorPos(1, 1)
end

local function put(x, y, s, fg, bg)
  term.setCursorPos(x, y) term.setTextColor(fg or colors.black)
  term.setBackgroundColor(bg or colors.lightGray) term.write(s)
end
local function box(x, y, w, h, bg)
  for i = y, y + h - 1 do put(x, i, string.rep(" ", w), colors.black, bg) end
end

-- 12x12 pixel icons drawn with 2x3 block characters (two colors per cell)
local KEY = { k = colors.black, w = colors.white, l = colors.lightGray, g = colors.gray,
  b = colors.blue, c = colors.cyan, m = colors.lime, d = colors.green }
local ICON = {
  floppy = { "kkkkkkkkkkk.", "kbbwwwwggbkk", "kbbwwwwggbbk", "kbbwwwwggbbk", "kbbwwwwwwbbk",
    "kbbbbbbbbbbk", "kbbbbbbbbbbk", "kbwwwwwwwwbk", "kbwggggggwbk", "kbwwwwwwwwbk",
    "kbwggggggwbk", "kkkkkkkkkkkk" },
  slime = { "............", "..dddddddd..", ".dmmmmmmmmd.", "dmmmmmmmmmmd", "dmkkmmmmkkmd",
    "dmkkmmmmkkmd", "dmmmmmmmmmmd", "dmmmmmmmmmmd", "dmmmmmkkmmmd", "dmmmmmmmmmmd",
    ".dmmmmmmmmd.", "..dddddddd.." },
}
local function icon(name, x, y)
  local art = ICON[name]
  for cy = 0, 3 do
    for cx = 0, 5 do
      local px, count = {}, {}
      for i = 0, 5 do
        local ch = art[cy * 3 + math.floor(i / 2) + 1]:sub(cx * 2 + i % 2 + 1, cx * 2 + i % 2 + 1)
        local c = KEY[ch] or colors.white
        px[i + 1], count[c] = c, (count[c] or 0) + 1
      end
      local a, b
      for c, n in pairs(count) do
        if not a or n > count[a] or (n == count[a] and c < a) then a, b = c, a
        elseif not b or n > count[b] then b = c end
      end
      b = b or a
      local last = (px[6] == a) and a or b
      local bits, v = 0, 1
      for i = 1, 5 do
        local c = (px[i] == a or px[i] == b) and px[i] or a
        if c ~= last then bits = bits + v end
        v = v * 2
      end
      put(x + cx, y + cy, string.char(128 + bits), last == a and b or a, last)
    end
  end
end

local X, Y, WW, WH = 4, 3, 45, 15
local function window(title)
  box(1, 2, W, H - 1, colors.lightBlue)
  box(1, 1, W, 1, colors.lightGray)
  put(2, 1, "\7", colors.green)
  put(5, 1, "File  Edit  View  Special  Help")
  local t = textutils.formatTime(os.time(), true)
  put(W - #t, 1, t)
  box(X + 1, Y + 1, WW, WH, colors.gray)
  box(X, Y, WW, WH, colors.lightGray)
  put(X, Y, string.rep(string.char(140), WW), colors.gray)
  put(X + 1, Y, "\4", colors.black, colors.white)
  put(X + WW - 3, Y, "\8", colors.black, colors.white)
  local s = " " .. title .. " "
  put(X + math.floor((WW - #s) / 2), Y, s)
end

-- page = { title, icon, head, lines, progress, status, buttons = { "Cancel", "Install" } }
-- the last button is the default one
local spots = {}
function ui.show(p)
  window(p.title)
  box(X + 2, Y + 2, WW - 4, 9, colors.white)
  icon(p.icon or "floppy", X + 4, Y + 3)
  put(X + 12, Y + 3, p.head or "", colors.black, colors.white)
  for i, line in ipairs(p.lines or {}) do put(X + 12, Y + 4 + i, line, colors.gray, colors.white) end
  if p.progress then
    local bw = WW - 8
    local n = math.floor(bw * math.min(1, p.progress) + 0.5)
    put(X + 4, Y + 8, string.rep(" ", bw), colors.black, colors.lightGray)
    put(X + 4, Y + 8, string.rep(" ", n), colors.white, colors.blue)
    put(X + 4, Y + 9, p.status or "", colors.black, colors.white)
  end
  spots = {}
  local x = X + WW - 2
  local list = p.buttons or {}
  for i = #list, 1, -1 do
    local label = "  " .. list[i] .. "  "
    x = x - #label
    local def = i == #list
    local bg = def and colors.blue or colors.white
    put(x, Y + 12, label, def and colors.white or colors.black, bg)
    put(x, Y + 13, string.rep(string.char(131), #label), colors.gray, colors.lightGray)
    spots[#spots + 1] = { x1 = x, x2 = x + #label - 1, i = i }
    x = x - 3
  end
end

-- returns the button number, or nil when check() became true
function ui.wait(page, check)
  ui.show(page)
  local n = #(page.buttons or {})
  while true do
    if check and check() then return nil end
    local ev, a, b, c = os.pullEvent()
    if ev == "mouse_click" and a == 1 then
      for _, s in ipairs(spots) do
        if c == Y + 12 and b >= s.x1 and b <= s.x2 then return s.i end
      end
      if c == Y and b == X + 1 then return 1 end
    elseif ev == "key" and (a == keys.enter or a == keys.numPadEnter) and n > 0 then
      return n
    elseif ev == "key" and a == keys.backspace and n > 0 then
      return 1
    end
  end
end

local TITLE = "SlimeOS Disk Copy"
local used = {}
local function freeDrive()
  for _, side in ipairs(peripheral.getNames()) do
    if peripheral.getType(side) == "drive" and disk.hasData(side) then
      if not used[disk.getID(side) or side] then return side, disk.getMountPath(side) end
    end
  end
end

local function makeDisk(n)
  local files, need, total = DATA[n], 1000, 0
  for _, f in ipairs(files) do
    need = need + math.max(500, #f[2])
    total = total + #f[2]
  end
  local warn
  while true do
    local side, m
    local pick = ui.wait({ title = TITLE, head = "Insert floppy " .. n .. " of 2",
      lines = warn or { "Use a floppy disk that", "you can write to." }, buttons = { "Cancel" } },
      function() side, m = freeDrive() return side ~= nil end)
    if pick then return false end
    warn = nil
    local list = fs.list(m)
    if fs.isReadOnly(m) then
      warn = { "That disk is read-only.", "Try another one." }
    elseif #list > 0 and ui.wait({ title = TITLE, head = "Erase this disk?",
        lines = { "The disk is not empty.", "All files on it will", "be deleted." },
        buttons = { "Cancel", "Erase" } }) == 1 then
      warn = { "Insert another disk." }
    else
      for _, name in ipairs(list) do fs.delete(fs.combine(m, name)) end
      if fs.getFreeSpace(m) < need then
        warn = { "That disk is too small.", "Need " .. math.ceil(need / 1000) .. " KB." }
      else
        local done = 0
        for _, f in ipairs(files) do
          local p = fs.combine(m, f[1])
          local h = assert(fs.open(p, "wb"), "Cannot write " .. p)
          for i = 1, #f[2], 8192 do
            ui.show({ title = TITLE, head = "Writing disk " .. n .. " of 2",
              lines = { "Do not remove the disk." }, progress = done / total, status = f[1] })
            local part = f[2]:sub(i, i + 8191)
            h.write(part)
            done = done + #part
            sleep(0.1)
          end
          h.close()
          assert(fs.getSize(p) == #f[2], "Write failed: " .. p)
        end
        disk.setLabel(side, "SlimeOS " .. n .. "/2")
        used[disk.getID(side) or side] = true
        disk.eject(side)
        return true
      end
    end
    disk.eject(side)
  end
end

local function run()
  if ui.wait({ title = TITLE, head = "Make install disks",
    lines = { "SlimeOS 3.0, build " .. BUILD, "You need two floppy", "disks." },
    buttons = { "Quit", "Continue" } }) == 1 then return false end
  if not (makeDisk(1) and makeDisk(2)) then return false end
  fs.delete(shell.getRunningProgram())
  ui.wait({ title = TITLE, icon = "slime", head = "Both disks are ready",
    lines = { "Put disk 1 in the drive", "and restart to install.", "SlimeDisks removed itself." },
    buttons = { "OK" } })
  return true
end

local ok, res = pcall(run)
ui.close()
if not ok then printError(tostring(res))
elseif res then print("Disks are ready. Put disk 1 in and type reboot.")
else print("Cancelled.") end
