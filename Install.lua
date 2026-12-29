-- Universal URL / wget-run Installer for SlimeOS / CC:Tweaked
-- Paste any "https://..." or "wget run https://..." link to download, save, or run it.

local function header(subtitle)
  term.setBackgroundColor(colors.lightGray)
  term.setTextColor(colors.black)
  term.clear()
  local w = term.getSize()
  term.setCursorPos(1, 1)
  term.setBackgroundColor(colors.blue)
  term.setTextColor(colors.white)
  term.write(string.rep(" ", w))
  term.setCursorPos(2, 1)
  term.write("SlimeOS 2.0 - URL Installer")
  term.setBackgroundColor(colors.lightGray)
  term.setTextColor(colors.black)
  term.setCursorPos(1, 3)
  if subtitle then
    term.setTextColor(colors.blue)
    print(" " .. subtitle)
    term.setTextColor(colors.black)
    print("")
  end
end

local function pauseKey()
  print("")
  term.setTextColor(colors.gray)
  print("Press any key...")
  term.setTextColor(colors.black)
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
    pauseKey()
  end
end

local function runTemp(code)
  local tmp = "/.slimeos_url_tmp.lua"
  saveData(tmp, code)
  local ok, err = pcall(runFile, tmp)
  if fs.exists(tmp) then pcall(fs.delete, tmp) end
  if not ok then error(err, 0) end
end

while true do
  header("Paste URL or 'wget run https://...' (empty = exit):")
  term.setBackgroundColor(colors.white)
  term.setTextColor(colors.black)
  write("> ")
  local raw = read()
  term.setBackgroundColor(colors.lightGray)
  if not raw or raw:gsub("%s+", "") == "" then break end

  local ok, err = pcall(function()
    local url = parseUrl(raw)
    if not url then error("Invalid URL. Must start with http:// or https://", 0) end

    print("")
    write("Downloading... ")
    local data = fetch(url)
    term.setTextColor(colors.green)
    print("OK (" .. #data .. " bytes)")
    term.setTextColor(colors.black)

    local defaultName = fileNameFromUrl(url)
    print("")
    print("Action:")
    print("  1) Run now (without saving)")
    print("  2) Save to computer / floppy")
    print("  3) Save & Run")
    print("  0) Cancel")
    write("Choice: ")
    local _, ch = os.pullEvent("char")
    print(ch)

    if ch == "1" then
      runTemp(data)
    elseif ch == "2" or ch == "3" then
      local destDir = ""
      local drives = listDrives()
      if #drives > 0 then
        write("Save to Floppy Disk? (y/n): ")
        while true do
          local _, ans = os.pullEvent("char")
          ans = ans:lower()
          if ans == "y" then
            print("y")
            if #drives == 1 then
              destDir = drives[1].mount
            else
              for i, d in ipairs(drives) do print("  " .. i .. ") " .. d.side .. " (" .. d.mount .. ")") end
              write("Drive #: ")
              local n = tonumber(read())
              if not n or not drives[n] then error("Invalid drive.", 0) end
              destDir = drives[n].mount
            end
            break
          elseif ans == "n" then
            print("n")
            break
          end
        end
      end

      write("File name [" .. defaultName .. "]: ")
      local custom = read()
      local fname = (custom and custom:gsub("^%s+", ""):gsub("%s+$", "") ~= "") and custom:gsub("^%s+", ""):gsub("%s+$", "") or defaultName
      if not fname:lower():match("%.lua$") then fname = fname .. ".lua" end
      local fullPath = fs.combine(destDir, fname)
      saveData(fullPath, data)
      term.setTextColor(colors.green)
      print("Saved to /" .. fullPath)
      term.setTextColor(colors.black)

      if ch == "3" then
        runFile(fullPath)
      else
        pauseKey()
      end
    end
  end)

  if not ok then
    print("")
    term.setTextColor(colors.red)
    print("Error: " .. tostring(err))
    term.setTextColor(colors.black)
    pauseKey()
  end
end

term.setBackgroundColor(colors.black)
term.setTextColor(colors.white)
term.clear()
term.setCursorPos(1, 1)
