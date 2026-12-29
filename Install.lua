-- Universal URL / wget-run Installer for SlimeOS 2.0 / CC:Tweaked
-- Paste any "https://..." or "wget run https://..." link to download, save, or run it.

-- @slimeos-icon-begin
-- ..########..
-- .#........#.
-- .#..####..#.
-- .#..####..#.
-- .#..####..#.
-- .#.######.#.
-- .#..####..#.
-- .#...##...#.
-- .#........#.
-- .#.######.#.
-- .#........#.
-- ..########..
-- @slimeos-icon-end

local W, H = term.getSize()
local winW, winH, winX, winY

local function calcWindow()
  W, H = term.getSize()
  winW = math.min(W - 2, 46)
  winH = math.min(H - 2, 16)
  winX = math.max(2, math.floor((W - winW) / 2) + 1)
  winY = math.max(2, math.floor((H - winH) / 2) + 1)
end

local function fillRect(x, y, w, h, ch, fg, bg)
  if w <= 0 or h <= 0 then return end
  term.setBackgroundColor(bg)
  if fg then term.setTextColor(fg) end
  local line = string.rep(ch or " ", w)
  for r = 0, h - 1 do
    term.setCursorPos(x, y + r)
    term.write(line)
  end
end

local function writeAt(x, y, text, fg, bg)
  term.setCursorPos(x, y)
  if fg then term.setTextColor(fg) end
  if bg then term.setBackgroundColor(bg) end
  term.write(tostring(text or ""))
end

local function drawWindow(subtitle)
  calcWindow()
  if term.setCursorBlink then term.setCursorBlink(false) end

  -- Platinum desktop
  fillRect(1, 1, W, H, " ", colors.gray, colors.lightGray)
  -- Drop shadow
  fillRect(winX + 1, winY + 1, winW, winH, " ", colors.gray, colors.gray)
  -- White window body
  fillRect(winX, winY, winW, winH, " ", colors.black, colors.white)
  -- Platinum inner border
  fillRect(winX, winY + 1, 1, winH - 2, " ", colors.gray, colors.lightGray)
  fillRect(winX + winW - 1, winY + 1, 1, winH - 2, " ", colors.gray, colors.lightGray)
  -- Mac OS 9.0 striped blue title bar
  fillRect(winX, winY, winW, 1, "=", colors.lightBlue, colors.blue)
  local title = " URL Installer 2.0 "
  writeAt(winX + math.floor((winW - #title) / 2), winY, title, colors.white, colors.blue)

  -- Subtitle bar
  fillRect(winX + 1, winY + 1, winW - 2, 1, " ", colors.black, colors.lightGray)
  if subtitle then
    writeAt(winX + 2, winY + 1, subtitle:sub(1, winW - 4), colors.blue, colors.lightGray)
  end

  -- Footer bar
  fillRect(winX, winY + winH - 1, winW, 1, " ", colors.gray, colors.lightGray)
  writeAt(winX + 2, winY + winH - 1, "SlimeOS Release 2.0", colors.gray, colors.lightGray)

  term.setBackgroundColor(colors.white)
  term.setTextColor(colors.black)
  term.setCursorPos(winX + 2, winY + 3)
end

local function pauseKey()
  local y = winY + winH - 2
  writeAt(winX + 2, y, "Press any key to continue...", colors.gray, colors.white)
  os.pullEvent("key")
end

local function parseUrl(input)
  local s = tostring(input or ""):gsub("^%s+", ""):gsub("%s+$", "")
  s = s:gsub('^["\']', ""):gsub('["\']$', "")
  s = s:gsub("^wget%s+run%s+", "")
  s = s:gsub("^wget%s+", "")
  s = s:gsub('^["\']', ""):gsub('["\']$', "")
  s = s:gsub("^%s+", ""):gsub("%s+$", "")
  if not s:match("^https?://") then return nil end
  return s
end

local function fileNameFromUrl(url)
  local clean = url:match("^([^?#]+)") or url
  local name = clean:match("([^/]+)$") or "program.lua"
  if name == "" then name = "program.lua" end
  if not name:find(".", 1, true) then name = name .. ".lua" end
  return name
end

local function listDrives()
  local out = {}
  for _, side in ipairs(peripheral.getNames()) do
    local okT, tp = pcall(peripheral.getType, side)
    if okT and tp == "drive" then
      local okD, has = pcall(disk.hasData, side)
      if okD and has then
        local okM, mp = pcall(disk.getMountPath, side)
        if okM and type(mp) == "string" and mp ~= "" and fs.isDir(mp) then
          out[#out + 1] = { side = side, mount = fs.combine("", mp) }
        end
      end
    end
  end
  table.sort(out, function(a, b) return a.side < b.side end)
  return out
end

local function fetch(url)
  if not http then error("HTTP API is disabled.", 0) end
  local okCheck, checkErr = http.checkURL(url)
  if not okCheck then error("URL blocked: " .. tostring(checkErr), 0) end
  local res, err = http.get(url)
  if not res then error("Download failed: " .. tostring(err), 0) end
  local code = res.getResponseCode and res.getResponseCode() or 200
  local data = res.readAll()
  res.close()
  if code ~= 200 or not data then error("HTTP error " .. tostring(code), 0) end
  return data
end

local function saveData(path, data)
  local dir = fs.getDir(path)
  if dir ~= "" and not fs.exists(dir) then fs.makeDir(dir) end
  local h, err = fs.open(path, "w")
  if not h then error("Cannot write " .. path .. ": " .. tostring(err), 0) end
  h.write(data)
  h.close()
end

local function runFile(path)
  term.setBackgroundColor(colors.black)
  term.setTextColor(colors.white)
  term.clear()
  term.setCursorPos(1, 1)
  local ok, runErr
  if shell and shell.execute then
    ok, runErr = pcall(shell.execute, "/" .. fs.combine("", path))
  elseif shell and shell.run then
    ok, runErr = pcall(shell.run, "/" .. fs.combine("", path))
  else
    ok, runErr = pcall(dofile, "/" .. fs.combine("", path))
  end
  if not ok then
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.red)
    print("\nError: " .. tostring(runErr))
    term.setTextColor(colors.white)
    print("\nPress any key...")
    os.pullEvent("key")
  end
end

local function runTemp(code)
  local tmp = "/.slimeos_url_tmp.lua"
  saveData(tmp, code)
  local ok, err = pcall(runFile, tmp)
  if fs.exists(tmp) then pcall(fs.delete, tmp) end
  if not ok then error(err, 0) end
end

local function drawOption(y, keyLbl, text, bg, fg)
  writeAt(winX + 3, y, " " .. keyLbl .. " ", fg or colors.white, bg or colors.blue)
  writeAt(winX + 7, y, text:sub(1, winW - 9), colors.black, colors.white)
end

while true do
  drawWindow("Paste URL or 'wget run https://...'")
  writeAt(winX + 2, winY + 3, "URL (empty = Exit):", colors.black, colors.white)
  fillRect(winX + 2, winY + 4, winW - 4, 1, " ", colors.black, colors.lightGray)
  term.setCursorPos(winX + 3, winY + 4)
  term.setBackgroundColor(colors.lightGray)
  term.setTextColor(colors.black)
  if term.setCursorBlink then term.setCursorBlink(true) end
  local raw = read()
  if term.setCursorBlink then term.setCursorBlink(false) end

  if not raw or raw:gsub("%s+", "") == "" then break end

  local ok, err = pcall(function()
    local url = parseUrl(raw)
    if not url then error("Invalid URL. Must start with http:// or https://", 0) end

    writeAt(winX + 2, winY + 6, "Downloading...", colors.blue, colors.white)
    local data = fetch(url)
    writeAt(winX + 2, winY + 6, "Downloaded: " .. #data .. " bytes        ", colors.green, colors.white)

    local defaultName = fileNameFromUrl(url)
    writeAt(winX + 2, winY + 8, "Choose action:", colors.gray, colors.white)
    drawOption(winY + 9, "1", "Run now (wget run)", colors.blue, colors.white)
    drawOption(winY + 10, "2", "Save as .lua", colors.cyan, colors.white)
    drawOption(winY + 11, "3", "Save as .lua & Run", colors.green, colors.white)
    drawOption(winY + 12, "0", "Cancel", colors.gray, colors.white)

    local ch
    while true do
      local _, c = os.pullEvent("char")
      if c == "1" or c == "2" or c == "3" or c == "0" then ch = c; break end
    end

    if ch == "1" then
      runTemp(data)
    elseif ch == "2" or ch == "3" then
      drawWindow("Save Program (" .. defaultName .. ")")
      local destDir = ""
      local drives = listDrives()
      local row = winY + 3

      if #drives > 0 then
        writeAt(winX + 2, row, "Save to Floppy Disk? (y/n)", colors.blue, colors.white)
        row = row + 1
        while true do
          local _, ans = os.pullEvent("char")
          ans = ans:lower()
          if ans == "y" then
            if #drives == 1 then
              destDir = drives[1].mount
              writeAt(winX + 2, row, "Target: /" .. destDir, colors.green, colors.white)
              row = row + 1
            else
              for i, d in ipairs(drives) do
                writeAt(winX + 2, row, i .. ") " .. d.side .. " (/" .. d.mount .. ")", colors.black, colors.white)
                row = row + 1
              end
              writeAt(winX + 2, row, "Drive #: ", colors.blue, colors.white)
              local n = tonumber(read())
              if not n or not drives[n] then error("Invalid drive.", 0) end
              destDir = drives[n].mount
              row = row + 1
            end
            break
          elseif ans == "n" then
            writeAt(winX + 2, row, "Target: Computer (/)", colors.gray, colors.white)
            row = row + 1
            break
          end
        end
      end

      row = row + 1
      writeAt(winX + 2, row, "File name [" .. defaultName .. "]:", colors.black, colors.white)
      fillRect(winX + 2, row + 1, winW - 4, 1, " ", colors.black, colors.lightGray)
      term.setCursorPos(winX + 3, row + 1)
      term.setBackgroundColor(colors.lightGray)
      term.setTextColor(colors.black)
      if term.setCursorBlink then term.setCursorBlink(true) end
      local custom = read()
      if term.setCursorBlink then term.setCursorBlink(false) end

      local trimmed = custom and custom:gsub("^%s+", ""):gsub("%s+$", "") or ""
      local fname = (trimmed ~= "") and trimmed or defaultName
      if not fname:lower():match("%.lua$") then fname = fname .. ".lua" end
      local fullPath = fs.combine(destDir, fname)
      saveData(fullPath, data)

      writeAt(winX + 2, row + 3, ("Saved: /" .. fullPath):sub(1, winW - 4), colors.green, colors.white)

      if ch == "3" then
        sleep(0.4)
        runFile(fullPath)
      else
        pauseKey()
      end
    end
  end)

  if not ok then
    drawWindow("Error")
    writeAt(winX + 2, winY + 3, tostring(err):sub(1, winW - 4), colors.red, colors.white)
    pauseKey()
  end
end

term.setBackgroundColor(colors.black)
term.setTextColor(colors.white)
term.clear()
term.setCursorPos(1, 1)
