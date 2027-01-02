-- Surf for SlimeOS: a web browser in a system window
--[==[ Pine3D and betterblittle by Xella
MIT License

Copyright (c) 2022 Xella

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
]==]
local function loadPine3D(window, term)
local betterblittle = (function()
local floor = math.floor
local min = math.min
local concat = table.concat
local colorMap = {}
for i = 1, 16 do colorMap[2 ^ (i - 1)] = i end
local colorChar = {}
for i = 1, 16 do colorChar[i] = ("0123456789abcdef"):sub(i, i) end
local colorDistances
local function getColorsFromPixelGroup(p1, p2, p3, p4, p5, p6)
local freq = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
freq[p1] = 1
freq[p2] = freq[p2] + 1
freq[p3] = freq[p3] + 1
freq[p4] = freq[p4] + 1
freq[p5] = freq[p5] + 1
freq[p6] = freq[p6] + 1
local c1 = p1
local c2 = p1
local totalColors = 0
local highestCount = 0
for color = 1, 16 do
local count = freq[color]
if count > 0 then
totalColors = totalColors + 1
if color ~= c1 then c2 = color end
if count > highestCount then
c2 = c1
c1 = color
highestCount = count
end
end
end
if totalColors <= 2 then return c1, c2 end
local bestC2 = p1
local lowestError = 99
local c1Dists = colorDistances[c1]
for c2 = 1, 16 do
if c2 ~= c1 and freq[c2] > 0 then
local c2Dists = colorDistances[c2]
local err = min(c1Dists[p1], c2Dists[p1]) + min(c1Dists[p2], c2Dists[p2]) + min(c1Dists[p3], c2Dists[p3])
+ min(c1Dists[p4], c2Dists[p4]) + min(c1Dists[p5], c2Dists[p5]) + min(c1Dists[p6], c2Dists[p6])
if err < lowestError then
lowestError = err
bestC2 = c2
end
end
end
return c1, bestC2
end
local function sRGBtoOklab(r, g, b)
local function f(v) return v >= 0.04045 and ((v + 0.055) / (1 + 0.055)) ^ 2.4 or (v / 12.92) end
r, g, b = f(r), f(g), f(b)
local l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ^ (1 / 3)
local m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ^ (1 / 3)
local s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ^ (1 / 3)
return
0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
end
local function computeColorDistances(window, colorSpace)
colorDistances = {}
for c1 = 1, 16 do
local r1, g1, b1 = window.getPaletteColor(2 ^ (c1 - 1))
if colorSpace ~= "sRGB" then r1, g1, b1 = sRGBtoOklab(r1, g1, b1) end
local distances = {}
for c2 = 1, 16 do
local r2, g2, b2 = window.getPaletteColor(2 ^ (c2 - 1))
if colorSpace ~= "sRGB" then r2, g2, b2 = sRGBtoOklab(r2, g2, b2) end
distances[c2] = (r2 - r1) ^ 2 + (g2 - g1) ^ 2 + (b2 - b1) ^ 2
end
colorDistances[c1] = distances
end
end
local char = string.char
local allChars = {}
for i = 1, 32 do allChars[i] = char(i + 127) end
local function getCharFomPixelGroup(p1, p2, p3, p4, p5, p6)
local c1, c2 = getColorsFromPixelGroup(p1, p2, p3, p4, p5, p6)
local c1Dist = colorDistances[c1]
local c2Dist = colorDistances[c2]
if c1Dist[p6] < c2Dist[p6] then
local charNr = (c1Dist[p1] < c2Dist[p1] and 31 or 32)
- (c1Dist[p2] < c2Dist[p2] and 2 or 0)
- (c1Dist[p3] < c2Dist[p3] and 4 or 0)
- (c1Dist[p4] < c2Dist[p4] and 8 or 0)
- (c1Dist[p5] < c2Dist[p5] and 16 or 0)
return allChars[charNr], c2, c1
else
local charNr = (c1Dist[p1] < c2Dist[p1] and 2 or 1)
+ (c1Dist[p2] < c2Dist[p2] and 2 or 0)
+ (c1Dist[p3] < c2Dist[p3] and 4 or 0)
+ (c1Dist[p4] < c2Dist[p4] and 8 or 0)
+ (c1Dist[p5] < c2Dist[p5] and 16 or 0)
return allChars[charNr], c1, c2
end
end
local function drawBuffer(buffer, window, wx, wy)
wx = wx or 1
wy = wy or 1
local height = #buffer
local width = #buffer[1]
if not colorDistances then computeColorDistances(window) end
local maxX = floor(width / 2)
local setCursorPos = window.setCursorPos
local blit = window.blit
local colorChar = colorChar
for y = 0, floor(height / 3) - 1 do
local oy = y * 3 + 1
local r1 = buffer[oy] -- first row from buffer for this row of characters
local r2 = buffer[oy + 1] -- second row from buffer for this row of characters
local r3 = buffer[oy + 2] -- third row from buffer for this row of characters
local blitC1 = {nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil}
local blitC2 = {nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil}
local blitChar = {nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil}
for x = 1, maxX do
local ox = (x - 1) * 2 + 1
local p1 = colorMap[r1[ox]]
local p2 = colorMap[r1[ox + 1]]
local p3 = colorMap[r2[ox]]
local p4 = colorMap[r2[ox + 1]]
local p5 = colorMap[r3[ox]]
local p6 = colorMap[r3[ox + 1]]
if p1 == p2 and p2 == p3 and p3 == p4 and p4 == p5 and p5 == p6 then
local c = colorChar[p1]
blitC1[x] = c
blitC2[x] = c
blitChar[x] = "\x80"
else
local char, c1, c2 = getCharFomPixelGroup(p1, p2, p3, p4, p5, p6)
blitC1[x] = colorChar[c1]
blitC2[x] = colorChar[c2]
blitChar[x] = char
end
end
local con = concat
local c1 = con(blitChar)
local c2 = con(blitC1)
local c3 = con(blitC2)
setCursorPos(wx, wy + y)
blit(c1, c2, c3)
end
end
return {
drawBuffer = drawBuffer,
recomputeColorDistances = computeColorDistances
}
end)()
local require = function() return betterblittle end
return (function(...)
local libFolder = (...):match("(.-)[^%.]+$")
local betterblittle = require(libFolder .. "betterblittle")
local min = math.min
local max = math.max
local floor = math.floor
local ceil = math.ceil
local function newBuffer(x, y, w, h)
local buffer = {
width = w * 2,
height = h * 3,
colorValues = {},
depthValues = {},
blitWin = window.create(term.current(), x, y, w, h, false),
backgroundColor = colors.lightBlue
}
function buffer:setSize(x, y, w, h)
self.width = w * 2
self.height = h * 3
self.blitWin.reposition(x, y, w, h)
self:clear()
end
function buffer:clear()
self.colorValues = {}
self.depthValues = {}
local colors = self.colorValues
local depths = self.depthValues
local bigNeg = math.huge
local width = self.width
local color = self.backgroundColor
for y = 1, self.height do
colors[y] = {}
depths[y] = {}
local colorsY = colors[y]
local depthsY = depths[y]
for x = 1, width do
colorsY[x] = color
depthsY[x] = bigNeg
end
end
end
function buffer:clearDepth()
local depths = self.depthValues
local bigNeg = -math.huge
local width = self.width
for y = 1, self.height do
local depthsY = depths[y]
for x = 1, width do
depthsY[x] = bigNeg
end
end
end
function buffer:fastClear()
local bgColor = self.backgroundColor
local colors = self.colorValues
local width = self.width
for y = 1, self.height do
local colorsY = colors[y]
for x = 1, width do
colorsY[x] = bgColor
end
end
end
function buffer:setPixel(x, y, c)
x = floor(x + 0.5)
y = floor(y + 0.5)
if x >= 1 and x <= self.width then
if y >= 1 and y <= self.height then
self.colorValues[y][x] = c
end
end
end
function buffer:image(x, y, image)
local width = self.width
local colors = self.colorValues
for yImage, row in pairs(image) do
local drawY = yImage + y
local colorsY = colors[drawY]
if colorsY then
for xImage, value in pairs(row) do
if value and value > 0 then
local drawX = xImage + x
if drawX >= 1 and drawX <= width then
colorsY[drawX] = value
end
end
end
end
end
end
function buffer:drawLineNoInterp(x1, y1, x2, y2, c, depthInverted)
local colors = self.colorValues
local depths = self.depthValues
local frameWidth = self.width
local frameHeight = self.height
local dx = x2 - x1
local dy = y2 - y1
if dx ~= 0 then
for x = max(ceil(min(x1, x2)), 1), min(floor(max(x1, x2)), frameWidth) do
local xRatio = (x - x1) / dx
local y = floor(y1 + xRatio * dy + 0.5)
if y > 0 and y <= frameHeight and depthInverted >= depths[y][x] then
colors[y][x] = c
depths[y][x] = depthInverted
end
end
end
if dy ~= 0 then
for y = max(ceil(min(y1, y2)), 1), min(floor(max(y1, y2)), frameHeight) do
local yRatio = (y - y1) / dy
local x = floor(x1 + yRatio * dx + 0.5)
if x > 0 and x <= frameWidth and depthInverted >= depths[y][x] then
colors[y][x] = c
depths[y][x] = depthInverted
end
end
end
end
function buffer:drawLineInterp(x1, y1, x2, y2, c, z1Inv, z2Inv)
local colors = self.colorValues
local depths = self.depthValues
local frameWidth = self.width
local frameHeight = self.height
x1 = x1 + 0.5
x2 = x2 + 0.5
y1 = y1 - 0.5
y2 = y2 - 0.5
local dx = x2 - x1
local dy = y2 - y1
local slopeZInv = z2Inv - z1Inv
if dx ~= 0 then
for x = max(ceil(min(x1, x2)), 1), min(floor(max(x1, x2)), frameWidth) do
local xRatio = (x - x1) / dx
local y = floor(y1 + xRatio * dy + 0.5)
local zInv = z1Inv + xRatio * slopeZInv
if y > 0 and y <= frameHeight and zInv >= depths[y][x] then
colors[y][x] = c
depths[y][x] = zInv
end
end
end
if dy ~= 0 then
for y = max(ceil(min(y1, y2)), 1), min(floor(max(y1, y2)), frameHeight) do
local yRatio = (y - y1) / dy
local x = floor(x1 + yRatio * dx + 0.5)
local zInv = z1Inv + yRatio * slopeZInv
if x > 0 and x <= frameWidth and zInv >= depths[y][x] then
colors[y][x] = c
depths[y][x] = zInv
end
end
end
end
local defaultOutlineColor = colors.black
function buffer:drawTriangleNoInterp(x1, y1, x2, y2, x3, y3, c, outlineColor, depth)
if x1 < 0 and x2 < 0 and x3 < 0 or y1 < 1 and y2 < 1 and y3 < 1 then return end
local frameWidth = self.width
if x1 > frameWidth and x2 > frameWidth and x3 > frameWidth then return end
local frameHeight = self.height
if y1 > frameHeight and y2 > frameHeight and y3 > frameHeight then return end
if y1 > y2 then
y1, y2 = y2, y1
x1, x2 = x2, x1
end
if y2 > y3 then
y3, y2 = y2, y3
x3, x2 = x2, x3
end
if y1 > y2 then
y1, y2 = y2, y1
x1, x2 = x2, x1
end
local floor, ceil = floor, ceil
local min, max = min, max
local minY = min(max(1, ceil(y1)), frameHeight)
local midY = min(max(0, floor(y2)), frameHeight)
local maxY = min(max(1, floor(y3)), frameHeight)
local colors = self.colorValues
local depths = self.depthValues
local depthInverted = 1 / depth
if y1 ~= y2 and y1 ~= y3 then
local slopeX_YA = (x2 - x1) / (y2 - y1)
local slopeX_YB = (x3 - x1) / (y3 - y1)
for y = minY, midY do
local dy = y - y1
local xA = x1 + dy * slopeX_YA
local xB = x1 + dy * slopeX_YB
if xB < xA then xA, xB = xB, xA end
local xABounded = floor(xA + 0.5)
local xBBounded = floor(xB + 0.5)
if xABounded < 1 then xABounded = 1 end
if xBBounded > frameWidth then xBBounded = frameWidth end
local colorsY = colors[y]
local depthsY = depths[y]
for x = xABounded, xBBounded do
if depthInverted > depthsY[x] then
depthsY[x] = depthInverted
colorsY[x] = c
end
end
end
end
if y3 ~= y2 and y1 ~= y3 then
local slopeX_YA = (x2 - x3) / (y2 - y3)
local slopeX_YB = (x1 - x3) / (y1 - y3)
for y = midY + 1, maxY do
local dy = y - y3
local xA = x3 + dy * slopeX_YA
local xB = x3 + dy * slopeX_YB
if xB < xA then xA, xB = xB, xA end
local xABounded = floor(xA + 0.5)
local xBBounded = floor(xB + 0.5)
if xABounded < 1 then xABounded = 1 end
if xBBounded > frameWidth then xBBounded = frameWidth end
local colorsY = colors[y]
local depthsY = depths[y]
for x = xABounded, xBBounded do
if depthInverted > depthsY[x] then
depthsY[x] = depthInverted
colorsY[x] = c
end
end
end
end
local outlineColor = outlineColor
if outlineColor or self.triangleEdges then
local loadLine = self.drawLineNoInterp
local c = outlineColor or defaultOutlineColor
loadLine(self, x1, y1, x2, y2, c, depthInverted)
loadLine(self, x2, y2, x3, y3, c, depthInverted)
loadLine(self, x3, y3, x1, y1, c, depthInverted)
end
end
function buffer:drawTriangleInterp(x1, y1, x2, y2, x3, y3, c, outlineColor, d, z1, z2, z3)
if x1 < 0 and x2 < 0 and x3 < 0 or y1 < 1 and y2 < 1 and y3 < 1 then return end
local frameWidth = self.width
if x1 > frameWidth and x2 > frameWidth and x3 > frameWidth then return end
local frameHeight = self.height
if y1 > frameHeight and y2 > frameHeight and y3 > frameHeight then return end
if y1 > y2 then
y1, y2 = y2, y1
x1, x2 = x2, x1
z1, z2 = z2, z1
end
if y2 > y3 then
y3, y2 = y2, y3
x3, x2 = x2, x3
z3, z2 = z2, z3
end
if y1 > y2 then
y1, y2 = y2, y1
x1, x2 = x2, x1
z1, z2 = z2, z1
end
local floor, ceil = floor, ceil
local min, max = min, max
local minY = min(max(1, ceil(y1)), frameHeight)
local midY = min(max(0, floor(y2)), frameHeight)
local maxY = min(max(1, floor(y3)), frameHeight)
local colors = self.colorValues
local depths = self.depthValues
local z3Inv = 1 / z3
local z2Inv = 1 / z2
local z1Inv = 1 / z1
if y1 ~= y2 and y1 ~= y3 then
local y2_min_y1 = y2 - y1
local y3_min_y1 = y3 - y1
local slopeX_YA = (x2 - x1) / y2_min_y1
local slopeX_YB = (x3 - x1) / y3_min_y1
local slopeZ_YAInv = z2Inv - z1Inv
local slopeZ_YBInv = z3Inv - z1Inv
for y = minY, midY do
local dy = y - y1
local xA = x1 + dy * slopeX_YA
local xB = x1 + dy * slopeX_YB
local yRatioA = dy / y2_min_y1
local yRatioB = dy / y3_min_y1
local zAInv = z1Inv + yRatioA * slopeZ_YAInv
local zBInv = z1Inv + yRatioB * slopeZ_YBInv
if xB < xA then
xA, xB = xB, xA
zAInv, zBInv = zBInv, zAInv
end
local xABounded = floor(xA + 1.5)
local xBBounded = floor(xB + 0.5)
if xABounded < 1 then xABounded = 1 end
if xBBounded > frameWidth then xBBounded = frameWidth end
xA = floor(xA + 0.5)
xB = floor(xB + 1.5)
local xLength = xB - xA
local colorsY = colors[y]
local depthsY = depths[y]
local slopeZ_XInv = zBInv - zAInv
for x = xABounded, xBBounded do
local xRatio = (x - xA) / xLength
local zInv = zAInv + xRatio * slopeZ_XInv
if zInv > depthsY[x] then
depthsY[x] = zInv
colorsY[x] = c
end
end
end
end
if y3 ~= y2 and y1 ~= y3 then
local y2_min_y3 = y2 - y3
local y1_min_y3 = y1 - y3
local slopeX_YA = (x2 - x3) / y2_min_y3
local slopeX_YB = (x1 - x3) / y1_min_y3
local slopeZ_YAInv = z2Inv - z3Inv
local slopeZ_YBInv = z1Inv - z3Inv
for y = midY + 1, maxY do
local dy = y - y3
local xA = x3 + dy * slopeX_YA
local xB = x3 + dy * slopeX_YB
local yRatioA = dy / y2_min_y3
local yRatioB = dy / y1_min_y3
local zAInv = z3Inv + yRatioA * slopeZ_YAInv
local zBInv = z3Inv + yRatioB * slopeZ_YBInv
if xB < xA then
xA, xB = xB, xA
zAInv, zBInv = zBInv, zAInv
end
local xABounded = floor(xA + 1.5)
local xBBounded = floor(xB + 0.5)
if xABounded < 1 then xABounded = 1 end
if xBBounded > frameWidth then xBBounded = frameWidth end
xA = floor(xA + 0.5)
xB = floor(xB + 1.5)
local xLength = xB - xA
local colorsY = colors[y]
local depthsY = depths[y]
local slopeZ_XInv = zBInv - zAInv
for x = xABounded, xBBounded do
local xRatio = (x - xA) / xLength
local zInv = zAInv + xRatio * slopeZ_XInv
if zInv > depthsY[x] then
depthsY[x] = zInv
colorsY[x] = c
end
end
end
end
local outlineColor = outlineColor
if outlineColor or self.triangleEdges then
local loadLine = self.drawLineInterp
local c = outlineColor or defaultOutlineColor
loadLine(self, x1, y1, x2, y2, c, z1Inv, z2Inv)
loadLine(self, x2, y2, x3, y3, c, z2Inv, z3Inv)
loadLine(self, x3, y3, x1, y1, c, z3Inv, z1Inv)
end
end
function buffer:drawBuffer()
local blitWin = self.blitWin
betterblittle.drawBuffer(self.colorValues, blitWin)
blitWin.setVisible(true)
blitWin.setVisible(false)
end
function buffer:depthInterpolation(enabled)
self.drawTriangle = enabled and self.drawTriangleInterp or self.drawTriangleNoInterp
self:clear()
end
function buffer:useTriangleEdges(enabled)
self.triangleEdges = enabled
end
buffer:depthInterpolation(true)
return buffer
end
local function computePolyCamDistance(polygons, objectX, objectY, objectZ, camera)
local camX = camera[1]
local camY = camera[2]
local camZ = camera[3]
local rx = objectX and (objectX - camX) or 0
local ry = objectY and (objectY - camY) or 0
local rz = objectZ and (objectZ - camZ) or 0
for i = 1, #polygons do
local polygon = polygons[i]
local avgX = rx + (polygon[1] + polygon[4] + polygon[7]) / 3
local avgY = ry + (polygon[2] + polygon[5] + polygon[8]) / 3
local avgZ = rz + (polygon[3] + polygon[6] + polygon[9]) / 3
polygon[16] = avgX * avgX + avgY * avgY + avgZ * avgZ -- relative distance
end
end
local rad = math.rad
local sin = math.sin
local cos = math.cos
local function rotatePolygonX(x, y, z, rotS, rotC)
local z2 = rotC * z - rotS * y
local y = rotS * z + rotC * y
local z = z2
return x, y, z
end
local function rotatePolygonY(x, y, z, rotS, rotC)
local z2 = rotC * z - rotS * x
local x = rotS * z + rotC * x
local z = z2
return x, y, z
end
local function rotatePolygonZ(x, y, z, rotS, rotC)
local y2 = rotC * y - rotS * x
local x = rotS * y + rotC * x
local y = y2
return x, y
end
local function rotateCollapsedModel(model, rotX, rotY, rotZ)
local rotXS, rotXC = 0, 1
local rotYS, rotYC = 0, 1
local rotZS, rotZC = 0, 1
if rotX == 0 then rotX = nil end
if rotX then rotXS, rotXC = sin(rotX), cos(rotX) end
if rotY == 0 then rotY = nil end
if rotY then rotYS, rotYC = sin(rotY), cos(rotY) end
if rotZ == 0 then rotZ = nil end
if rotZ then rotZS, rotZC = sin(rotZ), cos(rotZ) end
local rotatedModel = {}
for _, polygon in pairs(model) do
local x1, y1, z1 = polygon[1], polygon[2], polygon[3]
local x2, y2, z2 = polygon[4], polygon[5], polygon[6]
local x3, y3, z3 = polygon[7], polygon[8], polygon[9]
if rotY then
x1, y1, z1 = rotatePolygonY(x1, y1, z1, rotYS, rotYC)
x2, y2, z2 = rotatePolygonY(x2, y2, z2, rotYS, rotYC)
x3, y3, z3 = rotatePolygonY(x3, y3, z3, rotYS, rotYC)
end
if rotZ then
x1, y1 = rotatePolygonZ(x1, y1, z1, rotZS, rotZC)
x2, y2 = rotatePolygonZ(x2, y2, z2, rotZS, rotZC)
x3, y3 = rotatePolygonZ(x3, y3, z3, rotZS, rotZC)
end
if rotX then
x1, y1, z1 = rotatePolygonX(x1, y1, z1, rotXS, rotXC)
x2, y2, z2 = rotatePolygonX(x2, y2, z2, rotXS, rotXC)
x3, y3, z3 = rotatePolygonX(x3, y3, z3, rotXS, rotXC)
end
rotatedModel[#rotatedModel + 1] = {x1, y1, z1, x2, y2, z2, x3, y3, z3}
rotatedModel[#rotatedModel][10] = polygon[10]
rotatedModel[#rotatedModel][11] = polygon[11]
rotatedModel[#rotatedModel][12] = polygon[12]
end
return rotatedModel
end
local transforms = {}
function transforms.invertTriangles(model)
if not model or type(model) ~= "table" then
error("transforms.invertTriangles expected arg#1 to be a table (model)")
end
for i = 1, #model do
local triangle = model[i]
model[i] = {
x1 = triangle.x1,
y1 = triangle.y1,
z1 = triangle.z1,
x2 = triangle.x3,
y2 = triangle.y3,
z2 = triangle.z3,
x3 = triangle.x2,
y3 = triangle.y2,
z3 = triangle.z2,
c = triangle.c,
forceRender = triangle.forceRender,
outlineColor = triangle.outlineColor,
}
end
return model
end
function transforms.setOutline(model, col)
if not model or type(model) ~= "table" then
error("transforms.invertTriangles expected arg#1 to be a table (model)")
end
for i = 1, #model do
local triangle = model[i]
if type(col) == "table" then -- colormap
triangle.outlineColor = col[triangle.c] or triangle.outlineColor
else
triangle.outlineColor = col
end
end
return model
end
function transforms.mapColor(model, col)
if not model or type(model) ~= "table" then
error("transforms.mapColor expected arg#1 to be a table (model)")
end
for i = 1, #model do
local triangle = model[i]
if type(col) == "table" then -- colormap
triangle.c = col[triangle.c] or triangle.c
else
triangle.c = col
end
end
return model
end
function transforms.center(model)
local minX, maxX = math.huge, -math.huge
local minY, maxY = math.huge, -math.huge
local minZ, maxZ = math.huge, -math.huge
for i = 1, #model do
local poly = model[i]
minX, maxX = min(minX, poly.x1), max(maxX, poly.x1)
minX, maxX = min(minX, poly.x2), max(maxX, poly.x2)
minX, maxX = min(minX, poly.x3), max(maxX, poly.x3)
minY, maxY = min(minY, poly.y1), max(maxY, poly.y1)
minY, maxY = min(minY, poly.y2), max(maxY, poly.y2)
minY, maxY = min(minY, poly.y3), max(maxY, poly.y3)
minZ, maxZ = min(minZ, poly.z1), max(maxZ, poly.z1)
minZ, maxZ = min(minZ, poly.z2), max(maxZ, poly.z2)
minZ, maxZ = min(minZ, poly.z3), max(maxZ, poly.z3)
end
local offsetX = -(maxX + minX) * 0.5
local offsetY = -(maxY + minY) * 0.5
local offsetZ = -(maxZ + minZ) * 0.5
for i = 1, #model do
local poly = model[i]
poly.x1 = poly.x1 + offsetX
poly.x2 = poly.x2 + offsetX
poly.x3 = poly.x3 + offsetX
poly.y1 = poly.y1 + offsetY
poly.y2 = poly.y2 + offsetY
poly.y3 = poly.y3 + offsetY
poly.z1 = poly.z1 + offsetZ
poly.z2 = poly.z2 + offsetZ
poly.z3 = poly.z3 + offsetZ
end
return model, offsetX, offsetY, offsetZ
end
function transforms.normalizeScale(model)
local maxVal = -math.huge
for i = 1, #model do
local poly = model[i]
maxVal = max(maxVal, poly.x1)
maxVal = max(maxVal, poly.x2)
maxVal = max(maxVal, poly.x3)
maxVal = max(maxVal, poly.y1)
maxVal = max(maxVal, poly.y2)
maxVal = max(maxVal, poly.y3)
maxVal = max(maxVal, poly.z1)
maxVal = max(maxVal, poly.z2)
maxVal = max(maxVal, poly.z3)
end
for i = 1, #model do
local poly = model[i]
poly.x1 = poly.x1 / maxVal
poly.x2 = poly.x2 / maxVal
poly.x3 = poly.x3 / maxVal
poly.y1 = poly.y1 / maxVal
poly.y2 = poly.y2 / maxVal
poly.y3 = poly.y3 / maxVal
poly.z1 = poly.z1 / maxVal
poly.z2 = poly.z2 / maxVal
poly.z3 = poly.z3 / maxVal
end
return model
end
function transforms.normalizeScaleY(model)
local maxVal = -math.huge
for i = 1, #model do
local poly = model[i]
maxVal = max(maxVal, poly.y1)
maxVal = max(maxVal, poly.y2)
maxVal = max(maxVal, poly.y3)
end
for i = 1, #model do
local poly = model[i]
poly.x1 = poly.x1 / maxVal
poly.x2 = poly.x2 / maxVal
poly.x3 = poly.x3 / maxVal
poly.y1 = poly.y1 / maxVal
poly.y2 = poly.y2 / maxVal
poly.y3 = poly.y3 / maxVal
poly.z1 = poly.z1 / maxVal
poly.z2 = poly.z2 / maxVal
poly.z3 = poly.z3 / maxVal
end
return model
end
function transforms.scale(model, scale)
for i = 1, #model do
local poly = model[i]
poly.x1 = poly.x1 * scale
poly.x2 = poly.x2 * scale
poly.x3 = poly.x3 * scale
poly.y1 = poly.y1 * scale
poly.y2 = poly.y2 * scale
poly.y3 = poly.y3 * scale
poly.z1 = poly.z1 * scale
poly.z2 = poly.z2 * scale
poly.z3 = poly.z3 * scale
end
return model
end
function transforms.translate(model, dx, dy, dz)
for i = 1, #model do
local poly = model[i]
poly.x1 = poly.x1 + (dx or 0)
poly.x2 = poly.x2 + (dx or 0)
poly.x3 = poly.x3 + (dx or 0)
poly.y1 = poly.y1 + (dy or 0)
poly.y2 = poly.y2 + (dy or 0)
poly.y3 = poly.y3 + (dy or 0)
poly.z1 = poly.z1 + (dz or 0)
poly.z2 = poly.z2 + (dz or 0)
poly.z3 = poly.z3 + (dz or 0)
end
return model
end
function transforms.rotate(model, rotX, rotY, rotZ)
local rotXS, rotXC = 0, 1
local rotYS, rotYC = 0, 1
local rotZS, rotZC = 0, 1
if rotX == 0 then rotX = nil end
if rotX then rotXS, rotXC = sin(rotX), cos(rotX) end
if rotY == 0 then rotY = nil end
if rotY then rotYS, rotYC = sin(rotY), cos(rotY) end
if rotZ == 0 then rotZ = nil end
if rotZ then rotZS, rotZC = sin(rotZ), cos(rotZ) end
for i = 1, #model do
local polygon = model[i]
local x1, y1, z1 = polygon.x1, polygon.y1, polygon.z1
local x2, y2, z2 = polygon.x2, polygon.y2, polygon.z2
local x3, y3, z3 = polygon.x3, polygon.y3, polygon.z3
if rotY then
x1, y1, z1 = rotatePolygonY(x1, y1, z1, rotYS, rotYC)
x2, y2, z2 = rotatePolygonY(x2, y2, z2, rotYS, rotYC)
x3, y3, z3 = rotatePolygonY(x3, y3, z3, rotYS, rotYC)
end
if rotZ then
x1, y1 = rotatePolygonZ(x1, y1, z1, rotZS, rotZC)
x2, y2 = rotatePolygonZ(x2, y2, z2, rotZS, rotZC)
x3, y3 = rotatePolygonZ(x3, y3, z3, rotZS, rotZC)
end
if rotX then
x1, y1, z1 = rotatePolygonX(x1, y1, z1, rotXS, rotXC)
x2, y2, z2 = rotatePolygonX(x2, y2, z2, rotXS, rotXC)
x3, y3, z3 = rotatePolygonX(x3, y3, z3, rotXS, rotXC)
end
polygon.x1, polygon.y1, polygon.z1 = x1, y1, z1
polygon.x2, polygon.y2, polygon.z2 = x2, y2, z2
polygon.x3, polygon.y3, polygon.z3 = x3, y3, z3
end
return model
end
function transforms.alignBottom(model)
local minY = math.huge
for i = 1, #model do
local poly = model[i]
minY = min(minY, poly.y1)
minY = min(minY, poly.y2)
minY = min(minY, poly.y3)
end
for i = 1, #model do
local poly = model[i]
poly.y1 = poly.y1 - minY
poly.y2 = poly.y2 - minY
poly.y3 = poly.y3 - minY
end
return model
end
function transforms.decimate(model, quality, mode)
local vertices = {}
local triangles = {}
local function findVertex(x, y, z)
for i = #vertices, 1, -1 do
local vertex = vertices[i]
if vertex[1] == x and vertex[2] == y and vertex[3] == z then
return i
end
end
end
for i = 1, #model do
local poly = model[i]
local i1 = findVertex(poly.x1, poly.y1, poly.z1)
if not i1 then
vertices[#vertices + 1] = {poly.x1, poly.y1, poly.z1}
i1 = #vertices
end
local i2 = findVertex(poly.x2, poly.y2, poly.z2)
if not i2 then
vertices[#vertices + 1] = {poly.x2, poly.y2, poly.z2}
i2 = #vertices
end
local i3 = findVertex(poly.x3, poly.y3, poly.z3)
if not i3 then
vertices[#vertices + 1] = {poly.x3, poly.y3, poly.z3}
i3 = #vertices
end
local triangle = {i1, i2, i3, poly.c, poly.forceRender}
triangles[#triangles + 1] = triangle
end
local function getDistance(v1, v2)
local dx = v1[1] - v2[1]
local dy = v1[2] - v2[2]
local dz = v1[3] - v2[3]
return (dx * dx + dy * dy + dz * dz) ^ 0.5
end
local candidateEdges = {}
for i = 1, #triangles do
local triangle = triangles[i]
local edge1Length = getDistance(
vertices[triangle[1]],
vertices[triangle[2]]
)
local edge2Length = getDistance(
vertices[triangle[2]],
vertices[triangle[3]]
)
local edge3Length = getDistance(
vertices[triangle[1]],
vertices[triangle[3]]
)
candidateEdges[#candidateEdges + 1] = {
length = edge1Length,
vA = triangle[1],
vB = triangle[2],
}
candidateEdges[#candidateEdges + 1] = {
length = edge2Length,
vA = triangle[2],
vB = triangle[3],
}
candidateEdges[#candidateEdges + 1] = {
length = edge3Length,
vA = triangle[1],
vB = triangle[3],
}
end
local function collapseEdge(vA, vB)
local vertex1 = vertices[vA]
local vertex2 = vertices[vB]
local vertexNew = { -- TODO: Maybe don't use average position, but offset in a smart way?
(vertex1[1] + vertex2[1]) * 0.5,
(vertex1[2] + vertex2[2]) * 0.5,
(vertex1[3] + vertex2[3]) * 0.5,
}
vertices[#vertices + 1] = vertexNew
local vNew = #vertices
for i = #triangles, 1, -1 do
local tri = triangles[i]
if tri[1] == vA or tri[1] == vB or tri[2] == vA or tri[2] == vB or tri[3] == vA or tri[3] == vB then
if tri[1] == vA or tri[1] == vB then
tri[1] = vNew
end
if tri[2] == vA or tri[2] == vB then
tri[2] = vNew
end
if tri[3] == vA or tri[3] == vB then
tri[3] = vNew
end
if tri[1] == tri[2] or tri[2] == tri[3] or tri[1] == tri[3] then
table.remove(triangles, i)
end
end
end
return vNew
end
local maxTriangles = quality
if mode ~= "polys" then
maxTriangles = (#model) * quality
end
while #triangles > maxTriangles do
local smallestLength = math.huge
local smallestIndex
for i = 1, #candidateEdges do
local candidate = candidateEdges[i]
if candidate.length < smallestLength then
smallestLength = candidate.length
smallestIndex = i
end
end
local smallestCandidate = candidateEdges[smallestIndex]
local vNew = collapseEdge(smallestCandidate.vA, smallestCandidate.vB)
for i = #candidateEdges, 1, -1 do
local candidate = candidateEdges[i]
local replaced1 = candidate.vA == smallestCandidate.vA or candidate.vA == smallestCandidate.vB
local replaced2 = candidate.vB == smallestCandidate.vA or candidate.vB == smallestCandidate.vB
if replaced1 and replaced2 then
table.remove(candidateEdges, i)
elseif replaced1 then
candidate.vA = vNew
elseif replaced2 then
candidate.vB = vNew
end
end
end
local newModel = {}
for i = 1, #triangles do
local triangle = triangles[i]
local v1 = vertices[triangle[1]]
local v2 = vertices[triangle[2]]
local v3 = vertices[triangle[3]]
newModel[#newModel + 1] = {
x1 = v1[1],
y1 = v1[2],
z1 = v1[3],
x2 = v2[1],
y2 = v2[2],
z2 = v2[3],
x3 = v3[1],
y3 = v3[2],
z3 = v3[3],
c = triangle[4],
forceRender = triangle[5],
}
end
for name, func in pairs(transforms) do
newModel[name] = func
end
return newModel
end
local loadModel, loadModelRaw
function transforms.toLoD(model, settings)
settings = settings or {}
local LoDModel = {
minQuality = settings.minQuality or 0.1,
variantCount = settings.variantCount or 4,
qualityHalvingDistance = settings.qualityHalvingDistance or 5,
quickInitWorseRuntime = settings.quickInitWorseRuntime or false,
}
local objModel, modelSize = loadModelRaw(model)
local modelVariants = {
{
quality = 1,
collapsedModel = objModel,
size = modelSize,
}
}
local prevQuality = model
local originalPolyCount = #prevQuality
for i = 1, LoDModel.variantCount do
local quality = (1 - LoDModel.minQuality) * (1 - i / LoDModel.variantCount) + LoDModel.minQuality
local polyCount = math.floor(originalPolyCount * quality + 0.5)
local decreasedQualityModel = prevQuality:decimate(polyCount, "polys")
local objModel, modelSize = loadModelRaw(decreasedQualityModel)
prevQuality = decreasedQualityModel
local var = {
quality = quality,
collapsedModel = objModel,
size = modelSize,
}
modelVariants[#modelVariants + 1] = var
end
local function copyVariants(vars)
local newVars = {}
for i = 1, #vars do
local var = vars[i]
local model = var.collapsedModel
local modelNew = {}
for j = 1, #model do
local poly = model[j]
local polyNew = {
poly[1],
poly[2],
poly[3],
poly[4],
poly[5],
poly[6],
poly[7],
poly[8],
poly[9],
poly[10],
poly[11],
poly[12],
}
modelNew[j] = polyNew
end
local varNew = {
quality = var.quality,
size = var.size,
collapsedModel = modelNew,
}
newVars[i] = varNew
end
return newVars
end
local objectVariants = {}
function LoDModel:initObject(object)
local variants
if LoDModel.quickInitWorseRuntime then
variants = modelVariants
else
variants = copyVariants(modelVariants)
end
objectVariants[object] = variants
object[7] = variants[1].collapsedModel
object[8] = variants[1].size
object[9] = LoDModel
end
function LoDModel:update(object, camera)
local variants = objectVariants[object]
if variants then
local dx = camera[1] - object[1]
local dy = camera[2] - object[2]
local dz = camera[3] - object[3]
local d = (dx * dx + dy * dy + dz * dz) ^ 0.5
local targetQuality = math.min(1, math.max(LoDModel.minQuality, 1 / (d / LoDModel.qualityHalvingDistance)))
local closestRaw = (LoDModel.variantCount + 1) -
LoDModel.variantCount * (targetQuality - LoDModel.minQuality) / (1 - LoDModel.minQuality)
local closest = math.floor(closestRaw + 0.5)
local var = variants[closest]
object[7] = var.collapsedModel
object[8] = var.size
end
end
return LoDModel
end
local sqrt = math.sqrt
function loadModelRaw(model)
local transformedModel = {}
local biggestDistance = 0
for i = 1, #model do
local polygon = model[i]
transformedModel[#transformedModel + 1] = {}
transformedModel[#transformedModel][1] = polygon.x1
transformedModel[#transformedModel][2] = polygon.y1
transformedModel[#transformedModel][3] = polygon.z1
transformedModel[#transformedModel][4] = polygon.x2
transformedModel[#transformedModel][5] = polygon.y2
transformedModel[#transformedModel][6] = polygon.z2
transformedModel[#transformedModel][7] = polygon.x3
transformedModel[#transformedModel][8] = polygon.y3
transformedModel[#transformedModel][9] = polygon.z3
transformedModel[#transformedModel][10] = polygon.forceRender
transformedModel[#transformedModel][11] = polygon.c
transformedModel[#transformedModel][12] = polygon.outlineColor
local d1 = sqrt(polygon.x1 * polygon.x1 + polygon.y1 * polygon.y1 + polygon.z1 * polygon.z1)
local d2 = sqrt(polygon.x2 * polygon.x2 + polygon.y2 * polygon.y2 + polygon.z2 * polygon.z2)
local d3 = sqrt(polygon.x3 * polygon.x3 + polygon.y3 * polygon.y3 + polygon.z3 * polygon.z3)
if d1 > biggestDistance then
biggestDistance = d1
end
if d2 > biggestDistance then
biggestDistance = d2
end
if d3 > biggestDistance then
biggestDistance = d3
end
end
return transformedModel, biggestDistance
end
function loadModel(path)
local modelFile = fs.open(path, "r")
if not modelFile then
error("Could not find model for an object at path: " .. path)
end
local content = modelFile.readAll()
modelFile.close()
if not content then
error("Failed to parse model for an object at path: " .. path)
end
local model = textutils.unserialise(content)
for name, func in pairs(transforms) do
model[name] = func
end
return model
end
local pi = math.pi
local sin = math.sin
local cos = math.cos
local tan = math.tan
local sqrt = math.sqrt
local function newFrame(x, y, w, h)
local term_width, term_height = term.getSize()
x = x or 1
y = y or 1
w = w or term_width
h = h or term_height
local frame = {
camera = {
0,
0,
0,
nil,
0,
0,
},
buffer = newBuffer(x, y, w, h),
width = w * 2,
height = h * 3,
}
frame.FoV = 90
frame.camera[7] = rad(frame.FoV)
frame.camera[8] = 2 * math.atan(math.tan(rad(frame.FoV) * 0.5) / (frame.width / frame.height / 1.5))
frame.t = tan(rad(frame.FoV / 2)) * 2 * 0.0001
local renderOffsetX, renderOffsetY, sXFactor, sYFactor
function frame:setBackgroundColor(c)
local buff = self.buffer
buff.backgroundColor = c
buff:fastClear()
end
local function updateMappingConstants()
renderOffsetX = floor(frame.width * 0.5) + 1
renderOffsetY = floor(frame.height * 0.5)
sXFactor = 0.0001 * frame.width / frame.t
sYFactor = -0.0001 * frame.width / (frame.t * frame.height) * frame.height
end
updateMappingConstants()
function frame:setSize(x, y, w, h)
self.width = w * 2
self.height = h * 3
self.buffer:setSize(x, y, w, h)
updateMappingConstants()
end
function frame:depthInterpolation(enabled)
self.interpolateDepth = enabled
self.buffer:depthInterpolation(enabled)
end
function frame:map3dTo2d(x, y, z)
local camera = self.camera
local cA1 = sin(camera[4] or 0)
local cA2 = cos(camera[4] or 0)
local cA3 = sin(-camera[5])
local cA4 = cos(-camera[5])
local cA5 = sin(camera[6])
local cA6 = cos(camera[6])
local dX = x - camera[1]
local dY = y - camera[2]
local dZ = z - camera[3]
local dX2 = cA4 * dX - cA3 * dZ
dZ = cA3 * dX + cA4 * dZ
dX = dX2
local dY2 = cA6 * dY - cA5 * dX
dX = cA5 * dY + cA6 * dX
dY = dY2
if cA1 ~= 0 then
local dZ2 = cA1 * dZ - cA2 * dY
dY = cA2 * dZ + cA1 * dY
dZ = dZ2
end
local sX = (dZ / dX) * sXFactor + renderOffsetX
local sY = (dY / dX) * sYFactor + renderOffsetY
return sX, sY, dX >= 0.0001
end
function frame:drawObject(object, camera, cameraAngles)
local oX = object[1]
local oY = object[2]
local oZ = object[3]
local cA1 = cameraAngles[1]
local cA2 = cameraAngles[2]
local cA3 = cameraAngles[3]
local cA4 = cameraAngles[4]
local cA5 = cameraAngles[5]
local cA6 = cameraAngles[6]
local xCameraOffset = oX and (oX - camera[1]) or 0
local yCameraOffset = oY and (oY - camera[2]) or 0
local zCameraOffset = oZ and (oZ - camera[3]) or 0
local LoDModel = object[9]
if LoDModel then
LoDModel:update(object, camera)
end
local model = object[7]
if #model <= 0 then
return
end
local modelSize = object[8]
local dX = xCameraOffset
local dY = yCameraOffset
local dZ = zCameraOffset
local dX2 = cA4 * dX - cA3 * dZ
local dZ = cA3 * dX + cA4 * dZ
local dX = dX2
local dY2 = cA6 * dY - cA5 * dX
local dX = cA5 * dY + cA6 * dX
dY = dY2
if dX < -modelSize then
return true
end
local FoV = 0.5 * camera[7]
local dotX = sin(FoV)
local dotZ = cos(FoV)
if (dX + modelSize) * dotX + (dZ + modelSize) * dotZ < 0 then
return true
end
if (dX + modelSize) * dotX - (dZ - modelSize) * dotZ < 0 then
return true
end
local verticalFOV = 0.5 * camera[8]
local dotX = sin(verticalFOV)
local dotY = cos(verticalFOV)
if (dX + modelSize) * dotX + (dY + modelSize) * dotY < 0 then
return true
end
if (dX + modelSize) * dotX - (dY - modelSize) * dotY < 0 then
return true
end
local rotX = object[4]
local rotY = object[5]
local rotZ = object[6]
if (rotX and rotX ~= 0) or (rotY and rotY ~= 0) or (rotZ and rotZ ~= 0) then
model = rotateCollapsedModel(model, rotX, rotY, rotZ)
end
computePolyCamDistance(model, oX, oY, oZ, camera)
local clippingEnabled = xCameraOffset * xCameraOffset + yCameraOffset * yCameraOffset + zCameraOffset * zCameraOffset <
modelSize * modelSize * 4
local renderOffsetX = renderOffsetX
local renderOffsetY = renderOffsetY
local sXFactor = sXFactor
local sYFactor = sYFactor
local cA1 = cA1
local cA2 = cA2
local cA3 = cA3
local cA4 = cA4
local cA5 = cA5
local cA6 = cA6
local xCameraOffset = xCameraOffset
local yCameraOffset = yCameraOffset
local zCameraOffset = zCameraOffset
local function map3dTo2d(dX, dY, dZ)
local dX2 = cA4 * dX - cA3 * dZ
dZ = cA3 * dX + cA4 * dZ
dX = dX2
local dY2 = cA6 * dY - cA5 * dX
dX = cA5 * dY + cA6 * dX
dY = dY2
local sX = (dZ / dX) * sXFactor + renderOffsetX
local sY = (dY / dX) * sYFactor + renderOffsetY
return sX, sY, dX
end
if cA1 ~= 0 then
function map3dTo2d(dX, dY, dZ)
local dX2 = cA4 * dX - cA3 * dZ
dZ = cA3 * dX + cA4 * dZ
dX = dX2
local dY2 = cA6 * dY - cA5 * dX
dX = cA5 * dY + cA6 * dX
dY = dY2
local dZ2 = cA1 * dZ - cA2 * dY
dY = cA2 * dZ + cA1 * dY
dZ = dZ2
local sX = (dZ / dX) * sXFactor + renderOffsetX
local sY = (dY / dX) * sYFactor + renderOffsetY
return sX, sY, dX
end
end
local depthPolygons = model
local buff = self.buffer
for i = 1, #depthPolygons do
local polygon = depthPolygons[i]
local depth = polygon[16]
local x1, y1, dX1 = map3dTo2d(polygon[1] + xCameraOffset, polygon[2] + yCameraOffset, polygon[3] + zCameraOffset)
if dX1 > 0.00010000001 then
local x2, y2, dX2 = map3dTo2d(polygon[4] + xCameraOffset, polygon[5] + yCameraOffset, polygon[6] + zCameraOffset)
if dX2 > 0.00010000001 then
local x3, y3, dX3 = map3dTo2d(polygon[7] + xCameraOffset, polygon[8] + yCameraOffset, polygon[9] + zCameraOffset)
if dX3 > 0.00010000001 then
if polygon[10] or (x2 - x1) * (y3 - y2) - (y2 - y1) * (x3 - x2) < 0 then
buff:drawTriangle(x1, y1, x2, y2, x3, y3, polygon[11], polygon[12], depth, dX1, dX2, dX3)
end
elseif clippingEnabled then
local function map3dTo2dFull(x, y, z)
local dX = x + xCameraOffset
local dY = y + yCameraOffset
local dZ = z + zCameraOffset
local dX2 = cA4 * dX - cA3 * dZ
dZ = cA3 * dX + cA4 * dZ
dX = dX2
local dY2 = cA6 * dY - cA5 * dX
dX = cA5 * dY + cA6 * dX
dY = dY2
if cA1 ~= 0 then
local dZ2 = cA1 * dZ - cA2 * dY
dY = cA2 * dZ + cA1 * dY
dZ = dZ2
end
local sX = (dZ / dX) * sXFactor + renderOffsetX
local sY = (dY / dX) * sYFactor + renderOffsetY
return sX, sY, dX, dY, dZ
end
local x1, y1, dX1, dY1, dZ1 = map3dTo2dFull(polygon[1], polygon[2], polygon[3])
local x2, y2, dX2, dY2, dZ2 = map3dTo2dFull(polygon[4], polygon[5], polygon[6])
local x3, y3, dX3, dY3, dZ3 = map3dTo2dFull(polygon[7], polygon[8], polygon[9])
local abs = math.abs
local w3 = abs(dX3 - 0.0001)
local w1 = abs(dX1 - 0.0001)
local wT = w1 + w3
local newPosAZ = (dZ3 * w1 + dZ1 * w3) / wT
local newPosAY = (dY3 * w1 + dY1 * w3) / wT
local renderOffsetX, sXFactor, renderOffsetY, sYFactor = renderOffsetX, sXFactor, renderOffsetY, sYFactor
local AX = (newPosAZ * 10000) * sXFactor + renderOffsetX
local AY = (newPosAY * 10000) * sYFactor + renderOffsetY
if polygon[10] or (x2 - x1) * (AY - y2) - (y2 - y1) * (AX - x2) < 0 then
buff:drawTriangle(x1, y1, x2, y2, AX, AY, polygon[11], polygon[12], depth, dX1, dX2, 0.0001)
local w2 = abs(dX2 - 0.0001)
local wT = w2 + w3
local newPosAZ = (dZ2 * w3 + dZ3 * w2) / wT
local newPosAY = (dY2 * w3 + dY3 * w2) / wT
local BX = (newPosAZ * 10000) * sXFactor + renderOffsetX
local BY = (newPosAY * 10000) * sYFactor + renderOffsetY
buff:drawTriangle(BX, BY, x2, y2, AX, AY, polygon[11], polygon[12], depth, 0.0001, dX2, 0.0001)
end
end
elseif clippingEnabled then
local function map3dTo2dFull(x, y, z)
local dX = x + xCameraOffset
local dY = y + yCameraOffset
local dZ = z + zCameraOffset
local dX2 = cA4 * dX - cA3 * dZ
dZ = cA3 * dX + cA4 * dZ
dX = dX2
local dY2 = cA6 * dY - cA5 * dX
dX = cA5 * dY + cA6 * dX
dY = dY2
if cA1 ~= 0 then
local dZ2 = cA1 * dZ - cA2 * dY
dY = cA2 * dZ + cA1 * dY
dZ = dZ2
end
local sX = (dZ / dX) * sXFactor + renderOffsetX
local sY = (dY / dX) * sYFactor + renderOffsetY
return sX, sY, dX, dY, dZ
end
local x1, y1, dX1, dY1, dZ1 = map3dTo2dFull(polygon[1], polygon[2], polygon[3])
local x2, y2, dX2, dY2, dZ2 = map3dTo2dFull(polygon[4], polygon[5], polygon[6])
local x3, y3, dX3, dY3, dZ3 = map3dTo2dFull(polygon[7], polygon[8], polygon[9])
local abs = math.abs
if dX3 > 0.00010000001 then
local w2 = abs(dX2 - 0.0001)
local w1 = abs(dX1 - 0.0001)
local wT = w1 + w2
local newPosAZ = (dZ2 * w1 + dZ1 * w2) / wT
local newPosAY = (dY2 * w1 + dY1 * w2) / wT
local renderOffsetX, sXFactor, renderOffsetY, sYFactor = renderOffsetX, sXFactor, renderOffsetY, sYFactor
local AX = (newPosAZ * 10000) * sXFactor + renderOffsetX
local AY = (newPosAY * 10000) * sYFactor + renderOffsetY
if polygon[10] or (AX - x1) * (y3 - AY) - (AY - y1) * (x3 - AX) < 0 then
buff:drawTriangle(x1, y1, AX, AY, x3, y3, polygon[11], polygon[12], depth, dX1, 0.0001, dX3)
local w3 = abs(dX3 - 0.0001)
local wT = w2 + w3
local newPosAZ = (dZ2 * w3 + dZ3 * w2) / wT
local newPosAY = (dY2 * w3 + dY3 * w2) / wT
local BX = (newPosAZ * 10000) * sXFactor + renderOffsetX
local BY = (newPosAY * 10000) * sYFactor + renderOffsetY
buff:drawTriangle(BX, BY, AX, AY, x3, y3, polygon[11], polygon[12], depth, 0.0001, 0.0001, dX3)
end
else
local w1 = abs(dX1 - 0.0001)
local w2 = abs(dX2 - 0.0001)
local w3 = abs(dX3 - 0.0001)
local wTA = w1 + w2
local wTB = w1 + w3
local newPosAZ = (dZ1 * w2 + dZ2 * w1) / wTA
local newPosAY = (dY1 * w2 + dY2 * w1) / wTA
local renderOffsetX, sXFactor, renderOffsetY, sYFactor = renderOffsetX, sXFactor, renderOffsetY, sYFactor
local AX = (newPosAZ * 10000) * sXFactor + renderOffsetX
local AY = (newPosAY * 10000) * sYFactor + renderOffsetY
local newPosBZ = (dZ1 * w3 + dZ3 * w1) / wTB
local newPosBY = (dY1 * w3 + dY3 * w1) / wTB
local BX = (newPosBZ * 10000) * sXFactor + renderOffsetX
local BY = (newPosBY * 10000) * sYFactor + renderOffsetY
if polygon[10] or (AX - x1) * (BY - AY) - (AY - y1) * (BX - AX) < 0 then
buff:drawTriangle(x1, y1, AX, AY, BX, BY, polygon[11], polygon[12], depth, dX1, 0.0001, 0.0001)
end
end
end
elseif clippingEnabled then
local function map3dTo2dFull(x, y, z)
local dX = x + xCameraOffset
local dY = y + yCameraOffset
local dZ = z + zCameraOffset
local dX2 = cA4 * dX - cA3 * dZ
dZ = cA3 * dX + cA4 * dZ
dX = dX2
local dY2 = cA6 * dY - cA5 * dX
dX = cA5 * dY + cA6 * dX
dY = dY2
if cA1 ~= 0 then
local dZ2 = cA1 * dZ - cA2 * dY
dY = cA2 * dZ + cA1 * dY
dZ = dZ2
end
local sX = (dZ / dX) * sXFactor + renderOffsetX
local sY = (dY / dX) * sYFactor + renderOffsetY
return sX, sY, dX, dY, dZ
end
local x1, y1, dX1, dY1, dZ1 = map3dTo2dFull(polygon[1], polygon[2], polygon[3])
local x2, y2, dX2, dY2, dZ2 = map3dTo2dFull(polygon[4], polygon[5], polygon[6])
local x3, y3, dX3, dY3, dZ3 = map3dTo2dFull(polygon[7], polygon[8], polygon[9])
local abs = math.abs
if dX2 > 0.00010000001 then
if dX3 > 0.00010000001 then
local w1 = abs(dX1 - 0.0001)
local w2 = abs(dX2 - 0.0001)
local wT = w1 + w2
local newPosAZ = (dZ1 * w2 + dZ2 * w1) / wT
local newPosAY = (dY1 * w2 + dY2 * w1) / wT
local renderOffsetX, sXFactor, renderOffsetY, sYFactor = renderOffsetX, sXFactor, renderOffsetY, sYFactor
local AX = (newPosAZ * 10000) * sXFactor + renderOffsetX
local AY = (newPosAY * 10000) * sYFactor + renderOffsetY
if polygon[10] or (x2 - AX) * (y3 - y2) - (y2 - AY) * (x3 - x2) < 0 then
buff:drawTriangle(AX, AY, x2, y2, x3, y3, polygon[11], polygon[12], depth, 0.0001, dX2, dX3)
local w3 = abs(dX3 - 0.0001)
local wT = w1 + w3
local newPosAZ = (dZ1 * w3 + dZ3 * w1) / wT
local newPosAY = (dY1 * w3 + dY3 * w1) / wT
local BX = (newPosAZ * 10000) * sXFactor + renderOffsetX
local BY = (newPosAY * 10000) * sYFactor + renderOffsetY
buff:drawTriangle(AX, AY, BX, BY, x3, y3, polygon[11], polygon[12], depth, 0.0001, 0.0001, dX3)
end
else
local w1 = abs(dX1 - 0.0001)
local w2 = abs(dX2 - 0.0001)
local w3 = abs(dX3 - 0.0001)
local wTA = w2 + w1
local wTB = w2 + w3
local newPosAZ = (dZ1 * w2 + dZ2 * w1) / wTA
local newPosAY = (dY1 * w2 + dY2 * w1) / wTA
local renderOffsetX, sXFactor, renderOffsetY, sYFactor = renderOffsetX, sXFactor, renderOffsetY, sYFactor
local AX = (newPosAZ * 10000) * sXFactor + renderOffsetX
local AY = (newPosAY * 10000) * sYFactor + renderOffsetY
local newPosBZ = (dZ2 * w3 + dZ3 * w2) / wTB
local newPosBY = (dY2 * w3 + dY3 * w2) / wTB
local BX = (newPosBZ * 10000) * sXFactor + renderOffsetX
local BY = (newPosBY * 10000) * sYFactor + renderOffsetY
if polygon[10] or (x2 - AX) * (BY - y2) - (y2 - AY) * (BX - x2) < 0 then
buff:drawTriangle(AX, AY, x2, y2, BX, BY, polygon[11], polygon[12], depth, 0.0001, dX2, 0.0001)
end
end
else
if dX3 > 0.00010000001 then
local w1 = abs(dX1 - 0.0001)
local w2 = abs(dX2 - 0.0001)
local w3 = abs(dX3 - 0.0001)
local wTA = w3 + w1
local wTB = w3 + w2
local newPosAZ = (dZ1 * w3 + dZ3 * w1) / wTA
local newPosAY = (dY1 * w3 + dY3 * w1) / wTA
local renderOffsetX, sXFactor, renderOffsetY, sYFactor = renderOffsetX, sXFactor, renderOffsetY, sYFactor
local AX = (newPosAZ * 10000) * sXFactor + renderOffsetX
local AY = (newPosAY * 10000) * sYFactor + renderOffsetY
local newPosBZ = (dZ2 * w3 + dZ3 * w2) / wTB
local newPosBY = (dY2 * w3 + dY3 * w2) / wTB
local BX = (newPosBZ * 10000) * sXFactor + renderOffsetX
local BY = (newPosBY * 10000) * sYFactor + renderOffsetY
if polygon[10] or (BX - AX) * (y3 - BY) - (BY - AY) * (x3 - BX) < 0 then
buff:drawTriangle(AX, AY, BX, BY, x3, y3, polygon[11], polygon[12], depth, 0.0001, 0.0001, dX3)
end
end
end
end
end
end
function frame:drawObjects(objects)
self.buffer:clearDepth()
local camera = self.camera
local cameraAngles = {
sin(camera[4] or 0), cos(camera[4] or 0),
sin(-camera[5]), cos(-camera[5]),
sin(camera[6]), cos(camera[6]),
}
local objects = objects
for i = 1, #objects do
self:drawObject(objects[i], camera, cameraAngles)
end
end
function frame:drawBuffer()
local buff = self.buffer
buff:drawBuffer()
buff:fastClear()
end
function frame:setCamera(cameraX, cameraY, cameraZ, rotX, rotY, rotZ)
local rad = math.rad
if type(cameraX) == "table" then
local camera = cameraX --[[@as PineCamera]]
self.camera = {
camera.x or self.camera[1] or 0,
camera.y or self.camera[2] or 0,
camera.z or self.camera[3] or 0,
camera.rotX and rad(camera.rotX + 90) or self.camera[4] or 0,
camera.rotY and rad(camera.rotY) or self.camera[5] or 0,
camera.rotZ and rad(camera.rotZ) or self.camera[6] or 0,
self.camera[7],
self.camera[8],
}
else
self.camera = {
cameraX or self.camera[1] or 0,
cameraY or self.camera[2] or 0,
cameraZ or self.camera[3] or 0,
rotX and rad(rotX + 90) or self.camera[4] or 0,
rotY and rad(rotY) or self.camera[5] or 0,
rotZ and rad(rotZ) or self.camera[6] or 0,
self.camera[7],
self.camera[8],
}
end
if self.camera[4] == math.pi * 0.5 then
self.camera[4] = nil
end
end
function frame:setFoV(FoV)
self.FoV = FoV or 90
self.t = tan(rad(self.FoV / 2)) * 2 * 0.0001
updateMappingConstants()
self.camera[7] = rad(self.FoV)
self.camera[8] = 2 * math.atan(math.tan(rad(self.FoV) * 0.5) / (self.width / self.height / 1.5))
end
function frame:setWireFrame(enabled)
self.buffer:useTriangleEdges(enabled)
end
function frame:getObjectIndexTrace(objects, x, y)
local function sign(x1, y1, x2, y2, x3, y3)
return (x1 - x3) * (y2 - y3) - (x2 - x3) * (y1 - y3)
end
local function isInTriangle(checkX, checkY, x1, y1, x2, y2, x3, y3, framex1, framey1, framex2, framey2)
local b1 = sign(checkX, checkY, x1, y1, x2, y2) < 0
local b2 = sign(checkX, checkY, x2, y2, x3, y3) < 0
local b3 = sign(checkX, checkY, x3, y3, x1, y1) < 0
return b1 == b2 and b2 == b3
end
local y = y - 1
local selfX1 = self.x1
local selfY1 = self.y1
local selfX2 = self.x2
local selfY2 = self.y2
x = x * 2
y = y * 3 + 1
local camera = self.camera
local cameraAngles = {
sin(camera[4] or 0), cos(camera[4] or 0),
sin(-camera[5]), cos(-camera[5]),
sin(camera[6]), cos(camera[6]),
}
local cA1 = cameraAngles[1]
local cA2 = cameraAngles[2]
local cA3 = cameraAngles[3]
local cA4 = cameraAngles[4]
local cA5 = cameraAngles[5]
local cA6 = cameraAngles[6]
local solutions = {}
for i = 1, #objects do
local object = objects[i]
local model = object[7]
local rotX = object[4]
local rotY = object[5]
local rotZ = object[6]
if (rotX and rotX ~= 0) or (rotY and rotY ~= 0) or (rotZ and rotZ ~= 0) then
model = rotateCollapsedModel(model, rotX, rotY, rotZ)
end
local oX = object[1]
local oY = object[2]
local oZ = object[3]
computePolyCamDistance(model, oX, oY, oZ, camera)
local renderOffsetX = renderOffsetX
local renderOffsetY = renderOffsetY
local sXFactor = sXFactor
local sYFactor = sYFactor
local cA1 = cA1
local cA2 = cA2
local cA3 = cA3
local cA4 = cA4
local cA5 = cA5
local cA6 = cA6
local xCameraOffset = oX - camera[1]
local yCameraOffset = oY - camera[2]
local zCameraOffset = oZ - camera[3]
local function map3dTo2d(x, y, z)
local dX = x + xCameraOffset
local dY = y + yCameraOffset
local dZ = z + zCameraOffset
local dX2 = cA4 * dX - cA3 * dZ
dZ = cA3 * dX + cA4 * dZ
dX = dX2
local dY2 = cA6 * dY - cA5 * dX
dX = cA5 * dY + cA6 * dX
dY = dY2
if cA1 ~= 0 then
local dZ2 = cA1 * dZ - cA2 * dY
dY = cA2 * dZ + cA1 * dY
dZ = dZ2
end
local sX = (dZ / dX) * sXFactor + renderOffsetX
local sY = (dY / dX) * sYFactor + renderOffsetY
return sX, sY, dX > 0
end
for j = 1, #model do
local polygon = model[j]
local x1, y1, onScreen1 = map3dTo2d(polygon[1], polygon[2], polygon[3])
if onScreen1 then
local x2, y2, onScreen2 = map3dTo2d(polygon[4], polygon[5], polygon[6])
if onScreen2 then
local x3, y3, onScreen3 = map3dTo2d(polygon[7], polygon[8], polygon[9])
if onScreen3 then
if polygon[10] or (x2 - x1) * (y3 - y2) - (y2 - y1) * (x3 - x2) < 0 then
local avgX = xCameraOffset + (polygon[1] + polygon[4] + polygon[7]) / 3
local avgY = yCameraOffset + (polygon[2] + polygon[5] + polygon[8]) / 3
local avgZ = zCameraOffset + (polygon[3] + polygon[6] + polygon[9]) / 3
local depth = avgX * avgX + avgY * avgY + avgZ * avgZ -- relative distance
if isInTriangle(x, y, x1, y1, x2, y2, x3, y3, (selfX2 - 1) * 2 + 1, (selfY1 - 1) * 3 + 1, (selfX2) * 2, (selfY2 + 1) * 3) then
solutions[#solutions + 1] = {objectIndex = i, polygonIndex = j, depth = depth}
end
end
end
end
end
end
end
if #solutions <= 0 then
return
elseif #solutions == 1 then
return solutions[1].objectIndex, solutions[1].polygonIndex, solutions[1].depth
end
local closestSolution = -1
local closestSolutionDepth = math.huge
for i = 1, #solutions do
local solution = solutions[i]
if solution.depth < closestSolutionDepth then
closestSolutionDepth = solution.depth
closestSolution = i
end
end
local solution = solutions[closestSolution]
return solution.objectIndex, solution.polygonIndex, solution.depth
end
function frame:newObject(model, x, y, z, rotX, rotY, rotZ)
local objModel = nil
local modelSize = nil
if type(model) == "table" then
if model.initObject then
else
objModel, modelSize = loadModelRaw(model)
end
else
local modelRaw = loadModel(model)
objModel, modelSize = loadModelRaw(modelRaw)
end
local object = {
x, y, z,
rotX, rotY, rotZ,
objModel, modelSize,
}
object.frame = self
function object:setPos(newX, newY, newZ)
self[1] = newX or self[1]
self[2] = newY or self[2]
self[3] = newZ or self[3]
end
function object:setRot(newRotX, newRotY, newRotZ)
self[4] = newRotX or self[4]
self[5] = newRotY or self[5]
self[6] = newRotZ or self[6]
end
function object:setModel(ref)
if type(ref) == "table" then
objModel, modelSize = loadModelRaw(ref)
self[7] = objModel
self[8] = modelSize
else
local modelRaw = loadModel(ref)
objModel, modelSize = loadModelRaw(modelRaw)
self[7] = objModel
self[8] = modelSize
end
end
if type(model) == "table" then
if model.initObject then
model:initObject(object)
end
end
return object
end
frame:depthInterpolation(true)
return frame
end
local models = {}
local function newPoly(x1, y1, z1, x2, y2, z2, x3, y3, z3, c)
local poly = {
x1 = x1,
y1 = y1,
z1 = z1,
x2 = x2,
y2 = y2,
z2 = z2,
x3 = x3,
y3 = y3,
z3 = z3,
c = c,
}
return poly
end
function models:cube(options)
options.color = options.color or colors.red
local cube = {
newPoly(-.5, -.5, -.5, .5, -.5, .5, -.5, -.5, .5, options.bottom or options.color),
newPoly(-.5, -.5, -.5, .5, -.5, -.5, .5, -.5, .5, options.bottom2 or options.bottom or options.color),
newPoly(-.5, .5, -.5, -.5, .5, .5, .5, .5, .5, options.top or options.color),
newPoly(-.5, .5, -.5, .5, .5, .5, .5, .5, -.5, options.top or options.color),
newPoly(-.5, -.5, -.5, -.5, -.5, .5, -.5, .5, -.5, options.side or options.color),
newPoly(-.5, -.5, .5, -.5, .5, .5, -.5, .5, -.5, options.side2 or options.side or options.color),
newPoly(.5, -.5, -.5, .5, .5, .5, .5, -.5, .5, options.side or options.color),
newPoly(.5, -.5, -.5, .5, .5, -.5, .5, .5, .5, options.side2 or options.side or options.color),
newPoly(-.5, -.5, -.5, .5, .5, -.5, .5, -.5, -.5, options.side or options.color),
newPoly(-.5, -.5, -.5, -.5, .5, -.5, .5, .5, -.5, options.side2 or options.side or options.color),
newPoly(-.5, -.5, .5, .5, -.5, .5, -.5, .5, .5, options.side or options.color),
newPoly(.5, -.5, .5, .5, .5, .5, -.5, .5, .5, options.side2 or options.side or options.color),
}
for name, func in pairs(transforms) do
cube[name] = func
end
return cube
end
function models:sphere(options)
options.res = options.res or 32
options.color = options.color or colors.red
local model = {}
local prevPoints = {}
for i = 0, options.res do
local y = 0.5 * cos(i / options.res * pi)
local newPrevPoints = {}
for j = 0, options.res do
local radius = 0.5 * sqrt(1 - (y * 2) * (y * 2))
local x = cos(j / options.res * pi * 2) * radius
local z = sin(j / options.res * pi * 2) * radius
local x2 = cos((j + 1) / options.res * pi * 2) * radius
local z2 = sin((j + 1) / options.res * pi * 2) * radius
if (prevPoints[j]) then
model[#model + 1] = {
x1 = prevPoints[(j + 1) % options.res].x,
y1 = prevPoints[(j + 1) % options.res].y,
z1 = prevPoints[(j + 1) % options.res].z,
x2 = x,
y2 = y,
z2 = z,
x3 = prevPoints[j].x,
y3 = prevPoints[j].y,
z3 = prevPoints[j].z,
c = options.color,
}
model[#model + 1] = {
x1 = x2,
y1 = y,
z1 = z2,
x2 = x,
y2 = y,
z2 = z,
x3 = prevPoints[(j + 1) % options.res].x,
y3 = prevPoints[(j + 1) % options.res].y,
z3 = prevPoints[(j + 1) % options.res].z,
c = options.color2 or options.color,
}
end
newPrevPoints[j] = {x = x, y = y, z = z}
end
prevPoints = newPrevPoints
end
if options.colors or options.top or options.bottom then
for i = 1, #model do
local poly = model[i]
local avgY = (poly.y1 + poly.y2 + poly.y3) / 3
if options.colors then
local index = floor((-avgY + 0.5) * (#options.colors) + 1)
poly.c = options.colors[index] or poly.c
else
if avgY >= 0 then
poly.c = options.top or poly.c
else
poly.c = options.bottom or poly.c
end
end
end
end
for name, func in pairs(transforms) do
model[name] = func
end
return model
end
function models:icosphere(options)
options.res = options.res or 1
local phi = (1 + sqrt(5)) / 2
local v = {
{phi,  1,    0},
{phi,  -1,   0},
{-phi, -1,   0},
{-phi, 1,    0},
{1,    0,    phi},
{-1,   0,    phi},
{-1,   0,    -phi},
{1,    0,    -phi},
{0,    phi,  1},
{0,    phi,  -1},
{0,    -phi, -1},
{0,    -phi, 1},
}
local function buildPoly(i1, i2, i3)
return newPoly(v[i1][1], v[i1][2], v[i1][3], v[i2][1], v[i2][2], v[i2][3], v[i3][1], v[i3][2], v[i3][3],
options.colors and 1 or options.color)
end
local model = {
buildPoly(11, 2, 12),
buildPoly(11, 8, 2),
buildPoly(11, 7, 8),
buildPoly(11, 3, 7),
buildPoly(11, 12, 3),
buildPoly(4, 7, 3),
buildPoly(4, 10, 7),
buildPoly(4, 9, 10),
buildPoly(4, 6, 9),
buildPoly(4, 3, 6),
buildPoly(5, 6, 12),
buildPoly(5, 9, 6),
buildPoly(5, 1, 9),
buildPoly(5, 2, 1),
buildPoly(5, 12, 2),
buildPoly(3, 12, 6),
buildPoly(1, 8, 10),
buildPoly(1, 10, 9),
buildPoly(1, 2, 8),
buildPoly(10, 8, 7),
}
local function subdivide()
local newModel = {}
for i = 1, #model do
local poly = model[i]
local AB = {
x = (poly.x1 + poly.x2) / 2,
y = (poly.y1 + poly.y2) / 2,
z = (poly.z1 + poly.z2) / 2,
}
local AC = {
x = (poly.x1 + poly.x3) / 2,
y = (poly.y1 + poly.y3) / 2,
z = (poly.z1 + poly.z3) / 2,
}
local BC = {
x = (poly.x2 + poly.x3) / 2,
y = (poly.y2 + poly.y3) / 2,
z = (poly.z2 + poly.z3) / 2,
}
local nextColor = poly.c
if options.colorsFractal then
nextColor = (nextColor % #options.colors) + 1
end
newModel[#newModel + 1] = newPoly(AB.x, AB.y, AB.z, BC.x, BC.y, BC.z, AC.x, AC.y, AC.z, poly.c)
newModel[#newModel + 1] = newPoly(poly.x1, poly.y1, poly.z1, AB.x, AB.y, AB.z, AC.x, AC.y, AC.z, nextColor)
newModel[#newModel + 1] = newPoly(AB.x, AB.y, AB.z, poly.x2, poly.y2, poly.z2, BC.x, BC.y, BC.z, nextColor)
newModel[#newModel + 1] = newPoly(AC.x, AC.y, AC.z, BC.x, BC.y, BC.z, poly.x3, poly.y3, poly.z3, nextColor)
end
model = newModel
end
for i = 1, options.res - 1 do
subdivide()
end
local function forceLength(x, y, z)
local length = math.sqrt(x * x + y * y + z * z)
local ratio = 0.5 / length
return x * ratio, y * ratio, z * ratio
end
for i = 1, #model do
local poly = model[i]
poly.x1, poly.y1, poly.z1 = forceLength(poly.x1, poly.y1, poly.z1)
poly.x2, poly.y2, poly.z2 = forceLength(poly.x2, poly.y2, poly.z2)
poly.x3, poly.y3, poly.z3 = forceLength(poly.x3, poly.y3, poly.z3)
if not options.colorsFractal then
local avgY = (poly.y1 + poly.y2 + poly.y3) / 3
if (options.colors) then
local index = math.floor((-avgY + 0.5) * (#options.colors) + 1)
poly.c = options.colors[index] or poly.c
else
if (avgY >= 0) then
poly.c = options.top or poly.c
else
poly.c = options.bottom or poly.c
end
end
else
poly.c = options.colors[poly.c]
end
end
for name, func in pairs(transforms) do
model[name] = func
end
return model
end
function models:plane(options)
options.color = options.color or colors.lime
options.size = options.size or 1
options.y = options.y or 0
local plane = {
newPoly(-1 * options.size, options.y, 1 * options.size, 1 * options.size, options.y, -1 * options.size, -1 * options.size, options.y,
-1 * options.size, options.color),
newPoly(-1 * options.size, options.y, 1 * options.size, 1 * options.size, options.y, 1 * options.size, 1 * options.size, options.y,
-1 * options.size, options.color),
}
for name, func in pairs(transforms) do
plane[name] = func
end
return plane
end
function models:mountains(options)
options.res = options.res or 20
options.randomOffset = options.randomOffset or 0
options.height = options.height or 1
options.randomHeight = options.randomHeight or 0
options.y = options.y or 0
options.scale = options.scale or 100
options.color = options.color or colors.green
options.snowColor = options.snowColor or colors.white
local minHeight = 3 / options.res * options.height / (options.randomHeight + 1)
local maxHeight = 3 / options.res * options.height * (options.randomHeight + 1)
local model = {}
for i = 0, options.res do
local offset = math.random(-options.randomOffset * 100, options.randomOffset * 100) / 100
local pos = i + offset
local x1 = cos((pos - 1) / options.res * pi * 2) * options.scale
local z1 = sin((pos - 1) / options.res * pi * 2) * options.scale
local x2 = cos((pos - 0.5) / options.res * pi * 2) * options.scale
local z2 = sin((pos - 0.5) / options.res * pi * 2) * options.scale
local x3 = cos(pos / options.res * pi * 2) * options.scale
local z3 = sin(pos / options.res * pi * 2) * options.scale
local mountainHeight = math.random(minHeight * 100, maxHeight * 100) / 100 * options.scale
local polygon = {
x1 = x1,
y1 = options.y,
z1 = z1,
x2 = x3,
y2 = options.y,
z2 = z3,
x3 = x2,
y3 = options.y + mountainHeight,
z3 = z2,
c = options.color,
forceRender = true,
}
model[#model + 1] = polygon
if options.snow then
local snowDistance = 0.93
local realSnowRatio = options.snowHeight or 0.5
local snowRatio = 1 - (realSnowRatio * maxHeight) / (mountainHeight / options.scale)
snowRatio = max(0, min(1, snowRatio))
if snowRatio > 0.2 then
local snowPolygon = {
x1 = (x1 * snowRatio + x2 * (1 - snowRatio)) * snowDistance,
y1 = options.y + mountainHeight * (1 - snowRatio),
z1 = (z1 * snowRatio + z2 * (1 - snowRatio)) * snowDistance,
x2 = (x3 * snowRatio + x2 * (1 - snowRatio)) * snowDistance,
y2 = options.y + mountainHeight * (1 - snowRatio),
z2 = (z3 * snowRatio + z2 * (1 - snowRatio)) * snowDistance,
x3 = x2 * snowDistance,
y3 = options.y + mountainHeight,
z3 = z2 * snowDistance,
c = options.snowColor,
forceRender = true,
}
model[#model + 1] = snowPolygon
end
end
end
for name, func in pairs(transforms) do
model[name] = func
end
return model
end
return {
newFrame = newFrame,
loadModel = loadModel,
newBuffer = newBuffer,
models = models,
transforms = transforms,
}
end)("Pine3D")
end

local wm, screen, G = ...
local function lib(name)
  local ok, m = pcall(function() return require(name) end)
  return ok and m or nil
end
local completion, strings, dfpwm, nft = lib("cc.completion"), lib("cc.strings"), lib("cc.audio.dfpwm"), lib("cc.image.nft")
local SEARCH, STORE, HOME = "http://retroweb.bjrno.com/", ".surf.tbl", "surf:home"
local FAVS = {}
local url, title, lines, links = HOME, "Surf", {}, {}
local back, fwd, typed, marks = {}, {}, {}, {}
local scroll, sel, CW, VIEW = 0, 0, 40, 10
local page, pending, edit, note, audio  -- page source, request, address field, status message, sound
local state = {}  -- SlimeOS passes sound events only to windows that are "playing"
if fs.exists(STORE) then
  local f = fs.open(STORE, "r")
  marks = textutils.unserialize(f.readAll()) or {}
  f.close()
end

-- the CC font has no Cyrillic, so it is transliterated
local RU = {}
local i = 0
for s in ("A,B,V,G,D,E,Zh,Z,I,Y,K,L,M,N,O,P,R,S,T,U,F,Kh,Ts,Ch,Sh,Shch,',Y,',E,Yu,Ya,"):gmatch("([^,]*),") do
  RU[0x410 + i], RU[0x430 + i] = s, s:lower()
  i = i + 1
end
for k, v in pairs({ [0x401] = "Yo", [0x451] = "yo", [0x404] = "Ye", [0x454] = "ye", [0x406] = "I", [0x456] = "i",
  [0x407] = "Yi", [0x457] = "yi", [0x490] = "G", [0x491] = "g", [0x2013] = "-", [0x2014] = "-", [0x2018] = "'",
  [0x2019] = "'", [0x201C] = '"', [0x201D] = '"', [0x2022] = "*", [0x2026] = "...", [0x2116] = "No", [160] = " " }) do
  RU[k] = v
end

-- Cyrillic: the CC font has none, so it is drawn with a 5-pixel-high font made of teletext blocks.
-- In this mode bytes 128..159 stand for the 32 letters A..YA (YO is shown as E).
local russian = true
local NAMES = {}
for s in ("A,B,V,G,D,E,Zh,Z,I,Y,K,L,M,N,O,P,R,S,T,U,F,Kh,Ts,Ch,Sh,Shch,',Y,',E,Yu,Ya,"):gmatch("([^,]*),") do
  NAMES[#NAMES + 1] = s
end

local FONT = {}  -- each glyph: width, then five rows as bit masks
local function def(ch, w, a, b, c, d, e) FONT[ch] = { w, a, b, c, d, e } end
do
  local cyr = "3 2 5 7 5 5;3 7 4 6 5 6;3 6 5 6 5 6;3 7 4 4 4 4;5 14 10 10 31 17;3 7 4 6 4 7;5 21 21 14 21 21;3 6 1 2 1 6;"
    .. "4 9 9 11 13 9;4 6 0 9 11 13;3 5 5 6 5 5;3 3 5 5 5 5;5 17 27 21 17 17;3 5 5 7 5 5;3 2 5 5 5 2;3 7 5 5 5 5;"
    .. "3 6 5 6 4 4;3 3 4 4 4 3;3 7 2 2 2 2;3 5 5 3 1 6;5 14 21 21 14 4;3 5 5 2 5 5;4 10 10 10 15 1;3 5 5 3 1 1;"
    .. "5 21 21 21 21 31;5 21 21 21 31 1;4 12 4 6 5 6;5 17 17 25 21 25;3 4 4 6 5 6;3 6 1 3 1 6;5 18 21 29 21 18;3 3 5 3 5 5;"
  local n = 128
  for one in cyr:gmatch("[^;]+") do
    local v = {}
    for d in one:gmatch("%d+") do v[#v + 1] = tonumber(d) end
    FONT[string.char(n)] = v
    n = n + 1
  end
  local function set(chars, list)
    local i = 1
    for one in list:gmatch("[^;]+") do
      local v = {}
      for d in one:gmatch("%d+") do v[#v + 1] = tonumber(d) end
      FONT[chars:sub(i, i)] = v
      i = i + 1
    end
  end
  set("ABCDEFGHIJKLMNOPQRSTUVWXYZ", "3 2 5 7 5 5;3 6 5 6 5 6;3 3 4 4 4 3;3 6 5 5 5 6;3 7 4 6 4 7;3 7 4 6 4 4;3 3 4 5 5 3;"
    .. "3 5 5 7 5 5;3 7 2 2 2 7;3 1 1 1 5 2;3 5 5 6 5 5;3 4 4 4 4 7;5 17 27 21 17 17;4 9 13 11 9 9;3 2 5 5 5 2;3 6 5 6 4 4;"
    .. "3 2 5 5 6 3;3 6 5 6 5 5;3 3 4 2 1 6;3 7 2 2 2 2;3 5 5 5 5 7;3 5 5 5 5 2;5 17 17 21 27 17;3 5 5 2 5 5;3 5 5 2 2 2;3 7 1 2 4 7")
  set("0123456789", "3 7 5 5 5 7;3 2 6 2 2 7;3 6 1 2 4 7;3 6 1 2 1 6;3 5 5 7 1 1;3 7 4 6 1 6;3 3 4 6 5 2;3 7 1 2 2 2;3 2 5 2 5 2;3 2 5 3 1 6")
  set(".,!:'?-()\"/*+=%_<>[]", "1 0 0 0 0 1;2 0 0 0 1 2;1 1 1 1 0 1;1 0 1 0 1 0;1 1 1 0 0 0;3 6 1 2 0 2;3 0 0 7 0 0;2 1 2 2 2 1;"
    .. "2 2 1 1 1 2;3 5 5 0 0 0;3 1 1 2 4 4;3 0 5 2 5 0;3 0 2 7 2 0;3 0 7 0 7 0;3 5 1 2 4 5;3 0 0 0 0 7;3 1 2 4 2 1;3 4 2 1 2 4;2 3 2 2 2 3;2 3 1 1 1 3")
  def(";", 2, 0, 1, 0, 1, 2)
  def(" ", 2, 0, 0, 0, 0, 0)
end

local function font(ch) return FONT[ch] or FONT[ch:upper()] or FONT["?"] end

-- width in pixels, including the gap after every letter
local function width(s)
  local n = 0
  for ch in s:gmatch(".") do n = n + font(ch)[1] + 1 end
  return n
end

local function latin(s)
  return (s:gsub("[\128-\159]", function(c) return NAMES[c:byte() - 127]:lower() end))
end

-- one line of text segments becomes two rows of teletext characters
local function bigRows(line, cols, colour, back)
  back = back or colors.white
  local pix, linkAt, plain, x = { {}, {}, {}, {}, {} }, {}, "", 0
  for _, seg in ipairs(line) do
    plain = plain .. latin(seg[1])
    for ch in seg[1]:gmatch(".") do
      local g = font(ch)
      for dx = 0, g[1] do
        linkAt[x + dx] = seg[2]
        if dx < g[1] then
          for y = 1, 5 do
            if math.floor(g[y + 1] / 2 ^ (g[1] - 1 - dx)) % 2 == 1 then pix[y][x + dx] = true end
          end
        end
      end
      x = x + g[1] + 1
    end
  end
  local rows = { {}, {} }
  for cy = 0, 1 do
    for cx = 0, math.min(cols, math.ceil(x / 2)) - 1 do
      local link = linkAt[cx * 2] or linkAt[cx * 2 + 1]
      local ink = link and (back == colors.blue and colors.lightBlue or colors.blue) or colour or colors.black
      if ink == back then ink = back == colors.black and colors.white or colors.black end
      local function lit(n)
        local row = pix[cy * 3 + math.floor(n / 2) + 1]
        return row ~= nil and row[cx * 2 + n % 2] == true
      end
      local last, bits = lit(5), 0
      for n = 0, 4 do
        if lit(n) ~= last then bits = bits + 2 ^ n end
      end
      rows[cy + 1][cx + 1] = { string.char(128 + bits), link, last and back or ink,
        last and ink or back, img = true, font = true }
    end
  end
  if rows[1][1] then rows[1][1].plain = plain end
  return rows
end

local function native() return settings and settings.get("slimeos.language") == "ru" end
local function glyph(n)
  if native() then  -- the font pack keeps Cyrillic at the Windows-1251 codes
    if n >= 0x410 and n <= 0x44F then return string.char(192 + n - 0x410) end
    if n == 0x401 then return "\168" elseif n == 0x451 then return "\184" end
  end
  if russian then
    if n >= 0x410 and n <= 0x44F then return string.char(128 + (n - 0x410) % 32) end
    if n == 0x401 or n == 0x451 then return string.char(133) end
  end
  if RU[n] then return RU[n] end
  if n == 9 or n == 10 or n == 13 then return " " end
  if (n >= 32 and n < 127) or (n > 160 and n < 256) then return string.char(n) end
  return "?"
end

local function decode(s, cp1251)
  if cp1251 then
    return (s:gsub("[\128-\255]", function(c)
      local b = c:byte()
      if b >= 192 then return glyph(b - 192 + 0x410) end
      if b == 168 then return glyph(0x401) elseif b == 184 then return glyph(0x451) end
      return "?"
    end))
  end
  return (s:gsub("[\194-\244][\128-\191]+", function(c)
    local a = c:byte()
    local n = a % (a < 224 and 32 or a < 240 and 16 or 8)
    for j = 2, #c do n = n * 64 + c:byte(j) % 64 end
    return glyph(n)
  end))
end

local ENT = { amp = "&", lt = "<", gt = ">", quot = '"', apos = "'", nbsp = " ", mdash = "-", ndash = "-",
  laquo = '"', raquo = '"', hellip = "...", copy = "(c)", reg = "(r)", trade = "(tm)",
  lsquo = "'", rsquo = "'", sbquo = ",", ldquo = '"', rdquo = '"', bdquo = '"', bull = "*", middot = "\183",
  times = "\215", divide = "\247", deg = "\176", plusmn = "\177", sect = "\167", para = "\182",
  pound = "\163", yen = "\165", cent = "\162", euro = "EUR", frac12 = "\189", frac14 = "\188",
  larr = "<-", rarr = "->", lsaquo = "<", rsaquo = ">", minus = "-", ensp = " ", emsp = " ",
  thinsp = " ", shy = "", zwnj = "", zwj = "", iexcl = "\161", iquest = "\191" }
local function entities(s)
  return (s:gsub("&(#?[xX]?)(%w+);", function(p, v)
    if p == "" then return ENT[v] end
    local n = tonumber(v, p:lower() == "#x" and 16 or 10)
    return n and glyph(n)
  end))
end

local function resolve(base, href)
  href = href:gsub("#.*$", ""):gsub(" ", "%%20")
  if href == "" then return base end
  if href:match("^https?://") then return href end
  if href:match("^%a[%w+.-]*:") then return nil end
  local scheme, host, path = base:match("^(https?:)//([^/?#]+)([^?#]*)")
  if not scheme then return nil end
  if href:sub(1, 2) == "//" then return scheme .. href end
  if href:sub(1, 1) == "?" then return scheme .. "//" .. host .. path .. href end
  local p, q = href:match("^([^?]*)(.*)$")
  if p:sub(1, 1) ~= "/" then p = (path:match("^(.*/)") or "/") .. p end
  local out = {}
  for part in p:gmatch("[^/]+") do
    if part == ".." then out[#out] = nil elseif part ~= "." then out[#out + 1] = part end
  end
  local tail = (p:sub(-1) == "/" and #out > 0) and "/" or ""
  return scheme .. "//" .. host .. "/" .. table.concat(out, "/") .. tail .. q
end

-- yield without losing the system's events
local function pause()
  local held = {}
  os.queueEvent("surf_yield")
  while true do
    local ev = table.pack(os.pullEventRaw())
    if ev[1] == "surf_yield" then break end
    held[#held + 1] = ev
  end
  for _, ev in ipairs(held) do
    local handle = ev[1] == "http_success" and ev[3] or ev[1] == "http_failure" and ev[4]
    if type(handle) == "table" and handle.readAll then
      _G.SURF_HELD = _G.SURF_HELD or {}
      _G.SURF_HELD[ev[2]] = handle
    end
    os.queueEvent(table.unpack(ev, 1, ev.n))
  end
end

-- pictures: PNG, NFP and NFT, drawn with 2x3 teletext pixels
local inflate
do
local a,b,c=string.byte,string.char,math.floor
local d=table.concat
local q={}for g=0,32 do q[g]=2^g end;local r={3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}local s={0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0}local t={1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577}local u={0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13}local v={16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15}local w={}for g=0,255 do w[g]=b(g)end;local function x(y,l,z)z=z or 0;local A,B,C={},{},{}for D=0,15 do A[D]=0 end;for E=0,l-1 do local F=y[z+E]A[F]=A[F]+1 end;C[1]=0;for D=1,14 do C[D+1]=C[D]+A[D]end;for E=0,l-1 do local F=y[z+E]if F~=0 then B[C[F]]=E;C[F]=C[F]+1 end end;return{count=A,symbol=B}end;local G,H;local function I()if not G then local F={}for g=0,143 do F[g]=8 end;for g=144,255 do F[g]=9 end;for g=256,279 do F[g]=7 end;for g=280,287 do F[g]=8 end;G=x(F,288)local o={}for g=0,29 do o[g]=5 end;H=x(o,30)end;return G,H end;local function J(K)local L,M,N=1,0,0;local k,l={},0;local j,O,P={},"",0;local Q=8192;local function R()local S=d(k,"",1,l)j[#j+1]=S;O=O..S;P=P+l;l=0 end;local function T(U)local V=M;while N<U do local m=a(K,L)if not m then error("unexpected end of compressed data",0)end;L=L+1;V=V+m*q[N]N=N+8 end;M=c(V/q[U])N=N-U;return V%q[U]end;local function W(X)local A,B=X.count,X.symbol;local Y,Z,_=0,0,0;for D=1,15 do Y=Y+T(1)local n=A[D]if Y-n<Z then return B[_+Y-Z]end;_=_+n;Z=(Z+n)*2;Y=Y*2 end;error("invalid Huffman code",0)end;local function a0(a1,a2)while true do local E=W(a1)if E<256 then l=l+1;k[l]=w[E]if l==Q then R()end elseif E==256 then return else E=E-256;if not r[E]then error("invalid length symbol",0)end;local D=r[E]+T(s[E])local a3=W(a2)+1;if not t[a3]then error("invalid distance symbol",0)end;local a4=t[a3]+T(u[a3])if a4>P+l then error("distance too far back",0)end;for a5=1,D do l=l+1;local a6=l-a4;if a6>0 then k[l]=k[a6]else k[l]=w[a(O,P+a6)]end;if l==Q then R()end end end end end;local function a7()local a8,a9,aa=T(5)+257,T(5)+1,T(4)+4;local y={}for g=0,18 do y[g]=0 end;for g=1,aa do y[v[g]]=T(3)end;local ab=x(y,19)local ac=0;while ac<a8+a9 do local E=W(ab)if E<16 then y[ac]=E;ac=ac+1 else local ad,ae=0,0;if E==16 then ad=y[ac-1]ae=3+T(2)elseif E==17 then ae=3+T(3)else ae=11+T(7)end;for a5=1,ae do y[ac]=ad;ac=ac+1 end end end;return x(y,a8,0),x(y,a9,a8)end;local af;repeat af=T(1)local ag=T(2)if ag==0 then M,N=0,0;local D=a(K,L)+a(K,L+1)*256;L=L+4;for g=0,D-1 do l=l+1;k[l]=w[a(K,L+g)]if l==Q then R()end end;L=L+D elseif ag==1 then a0(I())elseif ag==2 then a0(a7())else error("invalid block type",0)end until af==1;if l>0 then j[#j+1]=d(k,"",1,l)end;return d(j)end;
inflate=J
end

local images, wanted = {}, {}  -- cache by address, queue

local function u32(s, i)
  local a, b, c, d = s:byte(i, i + 3)
  return a * 16777216 + b * 65536 + c * 256 + d
end

local PAL
local theme, themed = nil, false  -- the site's own colours, kept in the magenta and pink slots
local saved, applied, surfWin = {}, nil, nil
local function applyTheme(on)
  local want = on and theme or nil
  if want == applied or not term.setPaletteColor then return end
  for slot, part in pairs({ [colors.magenta] = "brand", [colors.pink] = "link" }) do
    saved[slot] = saved[slot] or { term.getPaletteColor(slot) }
    local c = want and want[part]
    if c then term.setPaletteColor(slot, c[1] / 255, c[2] / 255, c[3] / 255)
    else term.setPaletteColor(slot, saved[slot][1], saved[slot][2], saved[slot][3]) end
  end
  applied = want
end
local function nearest(r, g, b)
  if not PAL then
    PAL = {}
    for n = 0, 15 do
      if not (themed and (2 ^ n == colors.magenta or 2 ^ n == colors.pink)) then
        local pr, pg, pb = term.nativePaletteColor(2 ^ n)
        PAL[#PAL + 1] = { 2 ^ n, pr * 255, pg * 255, pb * 255 }
      end
    end
  end
  local best = math.huge
  local col = 1
  for _, p in ipairs(PAL) do
    local d = 3 * (r - p[2]) ^ 2 + 6 * (g - p[3]) ^ 2 + (b - p[4]) ^ 2
    if d < best then best, col = d, p[1] end
  end
  return col
end

-- returns { w, h, pixels = {colour, ...} } or nil and a reason
local function png(data)
  if data:sub(1, 8) ~= "\137PNG\r\n\26\n" then return nil, "not a PNG" end
  local pos, idat, plte, trns, w, h, depth, kind, lace = 9, {}, nil, nil
  while pos + 7 <= #data do
    local len, tag = u32(data, pos), data:sub(pos + 4, pos + 7)
    local body = data:sub(pos + 8, pos + 7 + len)
    if tag == "IHDR" then
      w, h = u32(body, 1), u32(body, 5)
      depth, kind, lace = body:byte(9), body:byte(10), body:byte(13)
    elseif tag == "PLTE" then plte = body
    elseif tag == "tRNS" then trns = body
    elseif tag == "IDAT" then idat[#idat + 1] = body
    elseif tag == "IEND" then break end
    pos = pos + 12 + len
  end
  if not w or lace ~= 0 or (depth > 8 and (depth ~= 16 or kind == 3)) then return nil, "unsupported PNG" end
  if w < 1 or h < 1 or w * h > 250000 then return nil, "picture is too big" end
  local channels = ({ [0] = 1, [2] = 3, [3] = 1, [4] = 2, [6] = 4 })[kind]
  if not channels then return nil, "unsupported PNG" end
  local raw = inflate(table.concat(idat):sub(3))
  pause()
  local stride = math.ceil(w * channels * depth / 8)
  local bpp = math.max(1, math.floor(channels * depth / 8))
  local prev, out, at = {}, {}, 1
  local floor, abs = math.floor, math.abs
  for y = 1, h do
    local filter, row = raw:byte(at), { raw:byte(at + 1, at + stride) }
    at = at + stride + 1
    if filter == 1 then  -- left
      for i = bpp + 1, stride do row[i] = (row[i] + row[i - bpp]) % 256 end
    elseif filter == 2 then  -- up
      for i = 1, stride do row[i] = (row[i] + (prev[i] or 0)) % 256 end
    elseif filter == 3 then  -- average
      for i = 1, stride do
        local left = i > bpp and row[i - bpp] or 0
        row[i] = (row[i] + floor((left + (prev[i] or 0)) / 2)) % 256
      end
    elseif filter == 4 then  -- Paeth
      for i = 1, bpp do row[i] = (row[i] + (prev[i] or 0)) % 256 end
      for i = bpp + 1, stride do
        local left, up, corner = row[i - bpp], prev[i] or 0, prev[i - bpp] or 0
        local pa, pb, pc = abs(up - corner), abs(left - corner), abs(left + up - corner - corner)
        row[i] = (row[i] + ((pa <= pb and pa <= pc) and left or pb <= pc and up or corner)) % 256
      end
    end
    prev = row
    local line = row
    if depth == 16 then
      line = {}
      for i = 1, stride, 2 do line[#line + 1] = row[i] end
    end
    for x = 0, w - 1 do
      local r, g, b, alpha = 0, 0, 0, 255
      if depth < 8 then
        local bit = x * depth
        local v = math.floor(row[math.floor(bit / 8) + 1] / 2 ^ (8 - depth - bit % 8)) % 2 ^ depth
        if kind == 3 then r, g, b = plte:byte(v * 3 + 1, v * 3 + 3) alpha = trns and trns:byte(v + 1) or 255
        else r = v * 255 / (2 ^ depth - 1) g, b = r, r end
      else
        local row = line
        local i = x * channels + 1
        if kind == 2 then r, g, b = row[i], row[i + 1], row[i + 2]
        elseif kind == 6 then r, g, b, alpha = row[i], row[i + 1], row[i + 2], row[i + 3]
        elseif kind == 3 then
          local v = row[i]
          r, g, b = plte:byte(v * 3 + 1, v * 3 + 3)
          alpha = trns and trns:byte(v + 1) or 255
        else
          r = row[i] g, b = r, r
          if kind == 4 then alpha = row[i + 1] end
        end
      end
      local col = 16777215
      if alpha >= 128 then col = math.floor(r) * 65536 + math.floor(g) * 256 + math.floor(b) end
      out[#out + 1] = col
    end
    if y % 32 == 0 then pause() end
  end
  return { w = w, h = h, pixels = out, rgb = true }
end

-- shrink a true-colour picture by averaging, then dither it to the 16 screen colours
local function dithered(img, pw, ph)
  nearest(0, 0, 0)
  local own = PAL.own and PAL or false
  if img.grid and img.gridW == pw and img.gridT == themed and img.gridP == own then return img.grid end
  -- drawings, logos and screenshots are mostly a few exact colours: dithering only adds noise there
  if img.flat == nil then
    local seen, list, total, top = {}, {}, 0, 0
    for i = 1, img.w * img.h, math.max(1, math.floor(img.w * img.h / 20000)) do
      local v = img.pixels[i] or 16777215
      seen[v] = (seen[v] or 0) + 1
      total = total + 1
    end
    for _, n in pairs(seen) do list[#list + 1] = n end
    table.sort(list, function(a, b) return a > b end)
    for i = 1, math.min(16, #list) do top = top + list[i] end
    img.flat = top >= total * 0.75
  end
  local strength = img.flat and 0 or 0.75
  local rgbOf = {}
  for _, p in ipairs(PAL) do rgbOf[p[1]] = p end
  local grid = {}
  local er, eg, eb, nr, ng, nb = {}, {}, {}, {}, {}, {}
  for x = 0, pw - 1 do er[x], eg[x], eb[x], nr[x], ng[x], nb[x] = 0, 0, 0, 0, 0, 0 end
  local function clamp(v) return v < 0 and 0 or v > 255 and 255 or v end
  for y = 0, ph - 1 do
    local y0 = math.floor(y * img.h / ph)
    local y1 = math.max(y0, math.floor((y + 1) * img.h / ph) - 1)
    for x = 0, pw - 1 do
      local x0 = math.floor(x * img.w / pw)
      local x1 = math.max(x0, math.floor((x + 1) * img.w / pw) - 1)
      local r, g, b, n = 0, 0, 0, 0
      for sy = y0, y1, math.max(1, math.floor((y1 - y0 + 1) / 3)) do
        for sx = x0, x1, math.max(1, math.floor((x1 - x0 + 1) / 3)) do
          local v = img.pixels[sy * img.w + sx + 1] or 16777215
          r, g, b, n = r + math.floor(v / 65536), g + math.floor(v / 256) % 256, b + v % 256, n + 1
        end
      end
      r, g, b = clamp(r / n + er[x]), clamp(g / n + eg[x]), clamp(b / n + eb[x])
      local col = nearest(r, g, b)
      grid[y * pw + x] = col
      local p = rgbOf[col]
      local dr, dg, db = (r - p[2]) * strength, (g - p[3]) * strength, (b - p[4]) * strength
      if x + 1 < pw then
        er[x + 1], eg[x + 1], eb[x + 1] = er[x + 1] + dr * (7 / 16), eg[x + 1] + dg * (7 / 16), eb[x + 1] + db * (7 / 16)
        nr[x + 1], ng[x + 1], nb[x + 1] = nr[x + 1] + dr * (1 / 16), ng[x + 1] + dg * (1 / 16), nb[x + 1] + db * (1 / 16)
      end
      if x > 0 then
        nr[x - 1], ng[x - 1], nb[x - 1] = nr[x - 1] + dr * (3 / 16), ng[x - 1] + dg * (3 / 16), nb[x - 1] + db * (3 / 16)
      end
      nr[x], ng[x], nb[x] = nr[x] + dr * (5 / 16), ng[x] + dg * (5 / 16), nb[x] + db * (5 / 16)
    end
    er, eg, eb, nr, ng, nb = nr, ng, nb, er, eg, eb
    for x = 0, pw - 1 do nr[x], ng[x], nb[x] = 0, 0, 0 end
    if y % 16 == 15 then pause() end
  end
  img.grid, img.gridW, img.gridT, img.gridP = grid, pw, themed, own
  return grid
end

-- turn a picture into page lines no wider than cols characters
local function cells(img, cols, link)
  local rows = {}
  if img.rows then  -- NFT is already made of characters
    for y, r in ipairs(img.rows) do
      local row = {}
      for x = 1, math.min(#r, cols) do row[x] = { r[x][1], link, r[x][3], r[x][4], img = true } end
      rows[y] = row
    end
    return rows
  end
  local pw = math.min(img.w, cols * 2)
  local ph = math.max(1, math.floor(img.h * pw / img.w + 0.5))
  local grid = img.rgb and dithered(img, pw, ph)
  local rgbOf = {}
  for _, e in ipairs(PAL or {}) do rgbOf[e[1]] = e end
  local function apart(a, b)
    local p, q = rgbOf[a], rgbOf[b]
    if not (p and q) then return a == b and 0 or 1 end
    return (p[2] - q[2]) ^ 2 + (p[3] - q[3]) ^ 2 + (p[4] - q[4]) ^ 2
  end
  local function pixel(x, y)
    if x >= pw or y >= ph then return colors.white end
    if grid then return grid[y * pw + x] end
    local sx = math.floor((x + 0.5) * img.w / pw)
    local sy = math.floor((y + 0.5) * img.h / ph)
    return img.pixels[sy * img.w + sx + 1] or colors.white
  end
  for cy = 0, math.ceil(ph / 3) - 1 do
    local row = {}
    for cx = 0, math.ceil(pw / 2) - 1 do
      local px, count = {}, {}
      for n = 0, 5 do
        local col = pixel(cx * 2 + n % 2, cy * 3 + math.floor(n / 2))
        px[n + 1] = col
        count[col] = (count[col] or 0) + 1
      end
      local one, two
      for col, n in pairs(count) do
        if not one or n > count[one] then one, two = col, one
        elseif not two or n > count[two] then two = col end
      end
      two = two or one
      local last = px[6] == two and two or one
      local other = last == one and two or one
      local bits = 0
      for n = 1, 5 do
        if other ~= last and (px[n] == other or (px[n] ~= last and apart(px[n], other) < apart(px[n], last))) then bits = bits + 2 ^ (n - 1) end
      end
      row[cx + 1] = { string.char(128 + bits), link, other, last, img = true }
    end
    rows[#rows + 1] = row
    if cy % 16 == 15 then pause() end
  end
  return rows
end

local function picture(data, ext)
  if ext == "png" then return png(data) end
  if ext == "nft" then
    if not nft then return nil, "no NFT support" end
    local rows = {}
    for y, l in ipairs(nft.parse(data)) do
      local row = {}
      for i = 1, #l.text do
        row[i] = { l.text:sub(i, i), nil, colors.fromBlit(l.foreground:sub(i, i)) or colors.black,
          colors.fromBlit(l.background:sub(i, i)) or colors.white }
      end
      rows[y] = row
    end
    return { rows = rows }
  end
  local parsed = paintutils.parseImage(data)
  local w = 0
  for _, l in ipairs(parsed) do w = math.max(w, #l) end
  if w == 0 then return nil, "empty picture" end
  local out = {}
  for y, l in ipairs(parsed) do
    for x = 1, w do out[(y - 1) * w + x] = (l[x] and l[x] ~= 0) and l[x] or colors.white end
  end
  return { w = w, h = #parsed, pixels = out }
end

local KIND = { png = true, nfp = true, nft = true }
-- formats Surf cannot decode are converted to a small PNG by the free wsrv.nl service
local CONVERT = { png = true, jpg = true, jpeg = true, webp = true, gif = true, svg = true, avif = true,
  tif = true, tiff = true, ico = true }
local PROXY = "https://wsrv.nl/?url="
local function converted(address)
  local encoded = address:gsub("[^%w%-_%.~]", function(ch) return string.format("%%%02X", ch:byte()) end)
  local wide = math.max(100, math.min(200, (term.getSize()) * 2))
  return PROXY .. encoded .. "&w=" .. wide .. "&h=150&fit=inside&we&output=png"
end
local function extension(address)
  local e = address:match("^[^?]*%.(%a+)")
  return e and e:lower()
end

local paper  -- page background taken from the styles
local sheets = {}  -- addresses that are style sheets, not pictures

local CSS = {}
CSS.names = { black = {0,0,0}, white = {255,255,255}, red = {220,40,40}, green = {0,128,0}, blue = {0,0,255},
  yellow = {255,230,0}, orange = {255,165,0}, gray = {128,128,128}, grey = {128,128,128}, silver = {192,192,192},
  purple = {128,0,128}, navy = {0,0,128}, maroon = {128,0,0}, teal = {0,128,128}, aqua = {0,255,255},
  lime = {0,255,0}, pink = {255,192,203}, brown = {139,69,19} }
function CSS.rgb(v)
  if not v then return nil end
  v = v:lower()
  local r, g, b
  local hex = v:match("#(%x+)")
  if hex and (#hex == 6 or #hex == 8) then
    r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
  elseif hex and (#hex == 3 or #hex == 4) then
    r, g, b = tonumber(hex:sub(1, 1), 16) * 17, tonumber(hex:sub(2, 2), 16) * 17, tonumber(hex:sub(3, 3), 16) * 17
  else
    r, g, b = v:match("rgba?%(%s*(%d+)[%s,]+(%d+)[%s,]+(%d+)")
    if not r then
      local n = CSS.names[v:match("^%s*(%a+)") or ""]
      if not n then return nil end
      r, g, b = n[1], n[2], n[3]
    end
  end
  return { tonumber(r), tonumber(g), tonumber(b) }
end
function CSS.color(v)
  local c = CSS.rgb(v)
  if c then return nearest(c[1], c[2], c[3]) end
end
function CSS.declarations(body, into)
  for key, value in body:gmatch("([%a%-]+)%s*:%s*([^;]+)") do
    key, value = key:lower(), value:lower()
    if key == "color" then into.fg = CSS.color(value) or into.fg into.rawfg = CSS.rgb(value) or into.rawfg
    elseif key == "background-color" or key == "background" then into.bg = CSS.color(value) or into.bg into.rawbg = CSS.rgb(value) or into.rawbg
    elseif key == "text-align" then into.center = value:find("center") ~= nil
    elseif key == "display" then into.hidden = value:find("none") ~= nil
    elseif key == "visibility" then into.hidden = value:find("hidden") ~= nil end
    -- layout properties
    if key == "display" then into.display = value:match("[%a%-]+")
    elseif key == "flex-direction" then into.column = value:find("column") ~= nil
    elseif key == "width" then into.pct = tonumber(value:match("^%s*(%d+)%%")) or into.pct
    elseif key == "border" or key == "border-style" or key == "border-width" then
      into.border = not (value:find("none") or value:match("^%s*0"))
    elseif key == "grid-template-columns" then
      local n = tonumber(value:match("repeat%(%s*(%d+)"))
      if value:find("auto%-f") then n = 12
      elseif not n then n = select(2, value:gsub("%b()", ""):gsub("%S+", "")) end
      into.tracks = n
    end
  end
end
-- only plain selectors (tag, .class, #id, tag.class) are used, so nothing is hidden by mistake
function CSS.sheet(text, rules)
  text = text:sub(1, 60000):gsub("/%*.-%*/", "")
  text = text:gsub("@[%a%-]+[^{};]*%b{}", ""):gsub("@[%a%-]+[^{};]*;", "")
  for selectors, body in text:gmatch("([^{}]+){([^{}]*)}") do
    local style = {}
    CSS.declarations(body, style)
    if next(style) then
      for selector in selectors:gmatch("[^,]+") do
        selector = selector:match("^%s*(.-)%s*$"):lower()
        if selector:match("^[%w]*[%.#]?[%w_%-]+$") and rules.count < 800 then
          rules[selector] = rules[selector] or {}
          for k, v in pairs(style) do rules[selector][k] = v end
          rules.count = rules.count + 1
        end
      end
    end
  end
end
function CSS.attr(attr, name)
  local s = " " .. attr
  return s:match("%s" .. name .. "%s*=%s*\"([^\"]*)\"") or s:match("%s" .. name .. "%s*=%s*'([^']*)'")
    or s:match("%s" .. name .. "%s*=%s*([^%s>\"']+)")
end
function CSS.style(rules, tag, attr, parent)
  local low = attr:lower()
  local own = {}
  local function use(key)
    for k, v in pairs(rules[key] or {}) do own[k] = v end
  end
  use(tag)
  for class in (CSS.attr(low, "class") or ""):gmatch("%S+") do use("." .. class) use(tag .. "." .. class) end
  local id = CSS.attr(low, "id")
  if id then use("#" .. id) use(tag .. "#" .. id) end
  CSS.declarations(CSS.attr(low, "style") or "", own)
  if tag == "center" or CSS.attr(low, "align") == "center" then own.center = true end
  own.bg = own.bg or CSS.color(CSS.attr(low, "bgcolor"))
  if tag == "body" then own.fg = own.fg or CSS.color(CSS.attr(low, "text")) end
  if (" " .. low .. " "):find("%shidden[%s=/]") then own.hidden = true end
  if themed then
    local swap = { [colors.magenta] = colors.purple, [colors.pink] = colors.red }
    own.fg, own.bg = swap[own.fg] or own.fg, swap[own.bg] or own.bg
  end
  local center = own.center
  if center == nil then center = parent.center end
  return { tag = tag, fg = own.fg or parent.fg, bg = own.bg or parent.bg, own = own.bg,
    center = center, heading = parent.heading, hidden = parent.hidden or own.hidden,
    display = own.display, column = own.column, tracks = own.tracks, border = own.border, pct = own.pct }
end

local BLOCK = { p = true, div = true, br = true, li = true, tr = true, ul = true, ol = true, table = true,
  h1 = true, h2 = true, h3 = true, h4 = true, h5 = true, h6 = true, hr = true, pre = true,
  article = true, section = true, header = true, footer = true, nav = true, blockquote = true, form = true,
  center = true, main = true, aside = true, caption = true }
local VOID = { br = true, img = true, hr = true, input = true, meta = true, link = true, area = true,
  base = true, col = true, embed = true, source = true, track = true, wbr = true }

-- reading mode: only the article, without menus, adverts and footers
local reading = false
local JUNK = {}
for word in ("ad ads advert advertisement banner menu navbar navigation sidebar footer cookie cookies promo " ..
  "share sharing social comment comments related popup subscribe newsletter breadcrumb breadcrumbs widget"):gmatch("%a+") do
  JUNK[word] = true
end
local function anyCase(tag) return (tag:gsub("%a", function(c) return "[" .. c .. c:upper() .. "]" end)) end
local function article(html)
  local heading = html:match("<" .. anyCase("h1") .. "[%s>].-</" .. anyCase("h1") .. "%s*>")
  for _, t in ipairs({ "nav", "footer", "aside", "form", "button", "iframe", "noscript", "select" }) do
    local any = anyCase(t)
    html = html:gsub("<" .. any .. "[%s>].-</" .. any .. "%s*>", " ")
    pause()
  end
  local header = anyCase("header")
  html = html:gsub("<" .. header .. "[%s>].-</" .. header .. "%s*>", function(part)
    if not part:find("<[Hh]1") then return " " end
  end)
  local best = html:match("<" .. anyCase("main") .. "[%s>].*</" .. anyCase("main") .. "%s*>")
  if not best then
    for part in html:gmatch("<" .. anyCase("article") .. "[%s>].-</" .. anyCase("article") .. "%s*>") do
      if not best or #part > #best then best = part end
    end
  end
  if best and #best:gsub("<[^>]*>", "") > 300 then
    if heading and not best:find("<[Hh]1") then best = heading .. best end
    return best
  end
  return html
end

-- forms of the current page: one table, the main chunk is short of locals
local F = { controls = {}, values = {} }

function F.box(value, room)
  local width = math.max(3, math.min(20, room or CW - 4))
  value = value:gsub("%s", " "):sub(1, width)
  return value .. string.rep(" ", width - #value)
end

-- the address of a picture; lazy pages keep the real one outside src
function F.picSource(attr)
  for _, name in ipairs({ "data%-src", "data%-original", "data%-lazy%-src", "src" }) do
    local v = CSS.attr(attr, name)
    if v and v ~= "" and not v:match("^data:") then return v end
  end
  local set = CSS.attr(attr, "srcset") or CSS.attr(attr, "data%-srcset")
  return set and set:match("^%s*([^%s,]+)")
end

-- the picture behind a converter address
function F.original(address)
  if address:sub(1, #PROXY) ~= PROXY then return address end
  local inner = address:sub(#PROXY + 1):match("^[^&]*")
  return (inner:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

-- JPEG and GIF are read by Surf itself, so a picture opens even when the converter fails
do
  local floor = math.floor
  local function be(s, i) local a, b = s:byte(i, i + 1) return a * 256 + b end
  local function clamp(v) return v < 0 and 0 or v > 255 and 255 or floor(v + 0.5) end

  local ZIG = { 0, 1, 8, 16, 9, 2, 3, 10, 17, 24, 32, 25, 18, 11, 4, 5, 12, 19, 26, 33, 40, 48, 41, 34, 27, 20, 13, 6,
    7, 14, 21, 28, 35, 42, 49, 56, 57, 50, 43, 36, 29, 22, 15, 23, 30, 37, 44, 51, 58, 59, 52, 45, 38, 31, 39, 46,
    53, 60, 61, 54, 47, 55, 62, 63 }
  local COS = {}
  for x = 0, 7 do
    for u = 0, 7 do COS[x * 8 + u] = (u == 0 and math.sqrt(0.5) or 1) * math.cos((2 * x + 1) * u * math.pi / 16) / 2 end
  end

  local function idct(block, out, stride, at)
    local mid = {}
    for v = 0, 7 do
      for x = 0, 7 do
        local s = 0
        for u = 0, 7 do
          local c = block[v * 8 + u]
          if c then s = s + c * COS[x * 8 + u] end
        end
        mid[v * 8 + x] = s
      end
    end
    for y = 0, 7 do
      for x = 0, 7 do
        local s = 128
        for v = 0, 7 do s = s + mid[v * 8 + x] * COS[y * 8 + v] end
        out[at + y * stride + x] = clamp(s)
      end
    end
  end

  -- Small baseline pictures are decoded fully. Large and progressive ones are decoded
  -- from the average of every 8x8 block: an eighth of the size, plenty for this screen.
  function F.jpeg(data)
    local pos, size = 3, #data
    local quant, dcT, acT, frame, progressive, restart, full, n = {}, {}, {}, nil, false, 0, false, 1
    local scans = 0

    local function scan(comps, ss, ah, al)
      local bits, have = 0, 0
      local function bit()
        if have == 0 then
          local b = data:byte(pos) or 0
          if b == 255 then
            local after = data:byte(pos + 1)
            if after == 0 then pos = pos + 2 else b = 0 end  -- a marker: feed zeroes
          else pos = pos + 1 end
          bits, have = b, 8
        end
        have = have - 1
        return floor(bits / 2 ^ have) % 2
      end
      local function receive(len)
        local v = 0
        for _ = 1, len do v = v * 2 + bit() end
        return v
      end
      local function extend(v, len)
        if len > 0 and v < 2 ^ (len - 1) then return v - 2 ^ len + 1 end
        return v
      end
      local function decode(t)
        local code, first, index = 0, 0, 0
        for len = 1, 16 do
          code = code + bit()
          local count = t.count[len]
          if code - first < count then return t.values[index + code - first + 1] end
          index, first, code = index + count, (first + count) * 2, code * 2
        end
        error("broken JPEG", 0)
      end

      local function block(c, bx, by)
        local t = decode(dcT[c.dc])
        c.pred = c.pred + extend(receive(t), t)
        local q = quant[c.q]
        local dc = c.pred * 2 ^ al * q[1]
        local coef = full and { [0] = dc } or nil
        if not progressive then
          local k = 1
          while k < 64 do
            local rs = decode(acT[c.ac])
            local run, len = floor(rs / 16), rs % 16
            if len == 0 then
              if run ~= 15 then break end
              k = k + 16
            else
              k = k + run
              local v = extend(receive(len), len)
              if coef and k < 64 then coef[ZIG[k + 1]] = v * q[k + 1] end
              k = k + 1
            end
          end
        end
        if bx < c.bw and by < c.bh then
          local stride = c.bw * n
          if full then idct(coef, c.plane, stride, by * 8 * stride + bx * 8)
          else c.plane[by * stride + bx] = clamp(128 + dc / 8) end
        end
      end

      local done = 0
      local function step()
        done = done + 1
        if restart > 0 and done > 1 and (done - 1) % restart == 0 then
          -- skip to just after the restart marker
          local a = data:find("\255[\208-\215]", pos)
          if a then pos = a + 2 end
          have = 0
          for _, c in ipairs(comps) do c.pred = 0 end
        end
        if done % 200 == 0 then pause() end
      end
      for _, c in ipairs(comps) do c.pred = 0 end
      if #comps == 1 then
        local c = comps[1]
        for by = 0, c.sh - 1 do
          for bx = 0, c.sw - 1 do step() block(c, bx, by) end
        end
      else
        for my = 0, frame.my - 1 do
          for mx = 0, frame.mx - 1 do
            step()
            for _, c in ipairs(comps) do
              for v = 0, c.v - 1 do
                for h = 0, c.h - 1 do block(c, mx * c.h + h, my * c.v + v) end
              end
            end
          end
        end
      end
    end

    while pos < size do
      if data:byte(pos) ~= 255 then
        pos = pos + 1
      else
        local m = data:byte(pos + 1)
        if not m or m == 217 then break end
        if m == 255 then pos = pos + 1
        elseif m == 0 or m == 1 or (m >= 208 and m <= 216) then pos = pos + 2
        else
          local len = be(data, pos + 2)
          local at, stop = pos + 4, pos + 2 + len
          if m == 219 then  -- quantization tables
            while at < stop do
              local info = data:byte(at)
              local wide = info >= 16
              at = at + 1
              local q = {}
              for i = 1, 64 do
                if wide then q[i] = be(data, at) at = at + 2 else q[i] = data:byte(at) at = at + 1 end
              end
              quant[info % 16] = q
            end
          elseif m == 196 then  -- Huffman tables
            while at < stop do
              local info = data:byte(at)
              at = at + 1
              local t, total = { count = {}, values = {} }, 0
              for i = 1, 16 do t.count[i] = data:byte(at + i - 1) total = total + t.count[i] end
              at = at + 16
              for i = 1, total do t.values[i] = data:byte(at + i - 1) end
              at = at + total
              if info >= 16 then acT[info % 16] = t else dcT[info % 16] = t end
            end
          elseif m == 221 then restart = be(data, at)
          elseif m >= 192 and m <= 194 then  -- the picture itself
            progressive = m == 194
            local h, w = be(data, at + 1), be(data, at + 3)
            if w < 1 or h < 1 or w * h > 4000000 then return nil, "picture is too big" end
            frame = { w = w, h = h, comps = {}, hmax = 1, vmax = 1 }
            for i = 1, data:byte(at + 5) do
              local p = at + 6 + (i - 1) * 3
              local s = data:byte(p + 1)
              local c = { id = data:byte(p), h = floor(s / 16), v = s % 16, q = data:byte(p + 2) }
              frame.comps[i] = c
              frame.hmax, frame.vmax = math.max(frame.hmax, c.h), math.max(frame.vmax, c.v)
            end
            full = not progressive and w * h <= 90000
            n = full and 8 or 1
            frame.mx, frame.my = math.ceil(w / (8 * frame.hmax)), math.ceil(h / (8 * frame.vmax))
            for _, c in ipairs(frame.comps) do
              c.bw, c.bh, c.plane = frame.mx * c.h, frame.my * c.v, {}
              c.sw = math.ceil(math.ceil(w * c.h / frame.hmax) / 8)
              c.sh = math.ceil(math.ceil(h * c.v / frame.vmax) / 8)
            end
          elseif m >= 195 and m <= 207 and m ~= 196 and m ~= 200 and m ~= 204 then
            return nil, "unsupported JPEG"
          elseif m == 218 then  -- a scan: entropy coded data follows the header
            if not frame then return nil, "broken JPEG" end
            local comps = {}
            for i = 1, data:byte(at) do
              local id, tables = data:byte(at + i * 2 - 1), data:byte(at + i * 2)
              for _, c in ipairs(frame.comps) do
                if c.id == id then c.dc, c.ac = floor(tables / 16), tables % 16 comps[#comps + 1] = c end
              end
            end
            local p = at + 1 + #comps * 2
            local ss, a = data:byte(p), data:byte(p + 2)
            pos = stop
            -- of a progressive picture only the first DC scans are needed
            if not progressive or (ss == 0 and a < 16) then
              scan(comps, ss, floor(a / 16), a % 16)
              scans = scans + 1
            end
            local b = data:find("\255[^%z\208-\215\255]", pos)
            stop = b or size + 1
          end
          pos = stop
        end
      end
    end
    if not frame or scans == 0 then return nil, "broken JPEG" end

    local w = full and frame.w or math.ceil(frame.w / 8)
    local h = full and frame.h or math.ceil(frame.h / 8)
    local out, c1, c2, c3 = {}, frame.comps[1], frame.comps[2], frame.comps[3]
    local function sample(c, x, y)
      return c.plane[floor(y * c.v / frame.vmax) * c.bw * n + floor(x * c.h / frame.hmax)] or 128
    end
    for y = 0, h - 1 do
      for x = 0, w - 1 do
        local l = sample(c1, x, y)
        local r, g, b = l, l, l
        if c2 and c3 then
          local cb, cr = sample(c2, x, y) - 128, sample(c3, x, y) - 128
          r, g, b = clamp(l + 1.402 * cr), clamp(l - 0.344136 * cb - 0.714136 * cr), clamp(l + 1.772 * cb)
        end
        out[#out + 1] = r * 65536 + g * 256 + b
      end
      if y % 32 == 31 then pause() end
    end
    return { w = w, h = h, pixels = out, rgb = true }
  end

  -- calls each(picture) for every frame; the picture is scaled to fit maxW x maxH
  function F.gif(data, maxW, maxH, each, maxFrames)
    local function le(i) local a, b = data:byte(i, i + 1) return a + b * 256 end
    local w, h = le(7), le(9)
    if w < 1 or h < 1 or w * h > 500000 then return nil, "picture is too big" end
    local scale = math.max(1, w / maxW, h / maxH)
    local ow, oh = math.max(1, floor(w / scale)), math.max(1, floor(h / scale))
    local function palette(at, count)
      local t = {}
      for i = 0, count - 1 do
        local r, g, b = data:byte(at + i * 3, at + i * 3 + 2)
        t[i] = (r or 0) * 65536 + (g or 0) * 256 + (b or 0)
      end
      return t, at + count * 3
    end
    local pos, flags, global = 14, data:byte(11), nil
    if flags >= 128 then global, pos = palette(pos, 2 ^ (flags % 8 + 1)) end
    local function blocks()
      local parts = {}
      while true do
        local len = data:byte(pos) or 0
        pos = pos + 1
        if len == 0 then return table.concat(parts) end
        parts[#parts + 1] = data:sub(pos, pos + len - 1)
        pos = pos + len
      end
    end
    local canvas, frames, clear, dispose = {}, 0, nil, 0
    while pos <= #data and frames < maxFrames do
      local kind = data:byte(pos)
      pos = pos + 1
      if kind == 33 then  -- extension
        local label = data:byte(pos)
        pos = pos + 1
        local body = blocks()
        if label == 249 and #body >= 4 then
          local f = body:byte(1)
          dispose = floor(f / 4) % 8
          clear = f % 2 == 1 and body:byte(4) or nil
        end
      elseif kind == 44 then  -- image
        local left, top, fw, fh, f = le(pos), le(pos + 2), le(pos + 4), le(pos + 6), data:byte(pos + 8)
        pos = pos + 9
        local colours = global
        if f >= 128 then colours, pos = palette(pos, 2 ^ (f % 8 + 1)) end
        if not colours or fw * fh > 500000 then break end
        local rows = {}
        if f % 128 >= 64 then  -- interlaced
          for _, pass in ipairs({ { 0, 8 }, { 4, 8 }, { 2, 4 }, { 1, 2 } }) do
            for y = pass[1], fh - 1, pass[2] do rows[#rows + 1] = y end
          end
        end
        local minimum = data:byte(pos)
        pos = pos + 1
        local stream = blocks()
        local reset = 2 ^ minimum
        local finish, width, limit, free = reset + 1, minimum + 1, reset * 2, reset + 2
        local prefix, suffix, head = {}, {}, {}
        for i = 0, reset - 1 do suffix[i], head[i] = i, i end
        local acc, have, at, count, prev, total = 0, 0, 1, 0, nil, fw * fh
        local stack = {}
        local saved = dispose == 3 and {} or nil
        while count < total do
          while have < width do
            local byte = stream:byte(at)
            if not byte then break end
            acc, have, at = acc + byte * 2 ^ have, have + 8, at + 1
          end
          if have < width then break end
          local code = acc % limit
          acc, have = floor(acc / limit), have - width
          if code == reset then
            width, limit, free, prev = minimum + 1, reset * 2, reset + 2, nil
          elseif code == finish then break
          else
            local cur, depth = code, 0
            if prev and code >= free then  -- the code being defined right now
              stack[1], depth, cur = head[prev], 1, prev
            end
            while cur >= reset do
              depth = depth + 1
              stack[depth] = suffix[cur] or 0
              cur = prefix[cur] or 0
            end
            depth = depth + 1
            stack[depth] = cur
            if prev and free < 4096 then
              prefix[free], suffix[free], head[free] = prev, cur, head[prev]
              free = free + 1
              if free == limit and width < 12 then width, limit = width + 1, limit * 2 end
            end
            prev = code
            for i = depth, 1, -1 do
              if count >= total then break end
              local x, y = left + count % fw, floor(count / fw)
              y = top + (rows[y + 1] or y)
              if stack[i] ~= clear and x < w and y < h then
                local p = y * w + x
                if saved then saved[p] = canvas[p] or false end
                canvas[p] = colours[stack[i]]
              end
              count = count + 1
              if count % 20000 == 0 then pause() end
            end
          end
        end
        local out = {}
        for y = 0, oh - 1 do
          local line = floor((y + 0.5) * h / oh) * w
          for x = 0, ow - 1 do out[y * ow + x + 1] = canvas[line + floor((x + 0.5) * w / ow)] or 16777215 end
        end
        frames = frames + 1
        each({ w = ow, h = oh, pixels = out, rgb = true })
        if dispose == 2 then
          for y = top, math.min(h, top + fh) - 1 do
            for x = left, math.min(w, left + fw) - 1 do canvas[y * w + x] = nil end
          end
        elseif saved then
          for p, v in pairs(saved) do canvas[p] = v or nil end
        end
        clear, dispose = nil, 0
        pause()
      else break end
    end
    if frames == 0 then return nil, "broken GIF" end
    return frames
  end

  -- the format is told by the first bytes, whatever the address says
  local plain = picture
  picture = function(data, ext)
    if ext ~= "nft" and ext ~= "nfp" then
      if data:sub(1, 8) == "\137PNG\r\n\26\n" then return plain(data, "png") end
      if data:sub(1, 2) == "\255\216" then return F.jpeg(data) end
      if data:sub(1, 4) == "GIF8" then
        local first
        local ok, why = F.gif(data, 200, 150, function(img) first = img end, 1)
        if ok then return first end
        return nil, why
      end
      if data:sub(1, 4) == "RIFF" then return nil, "WebP is not supported" end
      if data:sub(1, 200):find("^%s*<") then return nil, "the site sent a web page, not a picture" end
    end
    return plain(data, ext)
  end
end

-- "wget run ..." and similar commands in the page text become links
function F.command(words, i)
  local function clean(k)
    local w = words[i + k]
    if not w or (k > 0 and w.br) then return "" end
    return (w.text:gsub("^[`\"'%(%[%$>]+", ""):gsub("[`\"'%)%]%.,;:!]+$", ""))
  end
  local tool, a, b, c = clean(0), clean(1), clean(2), clean(3)
  if tool == "wget" then
    if a == "run" and b:match("^https?://[^/]") then return { "wget", "run", b }, 3 end
    if a:match("^https?://[^/]") then
      if b:match("^[%w_%-%./]+%.%a%w*$") then return { "wget", a, b }, 3 end
      return { "wget", a }, 2
    end
  elseif tool == "pastebin" and b:match("^%w+$") and #b >= 6 then
    if a == "run" then return { "pastebin", "run", b }, 3 end
    if a == "get" and c:match("^[%w_%-%./]+$") then return { "pastebin", "get", b, c }, 4 end
  end
end

function F.findCommands(rows, paper)
  local words = {}
  for _, row in ipairs(rows) do
    for _, seg in ipairs(row) do
      if not seg.img and seg[1]:find("%S") then
        local last = words[#words]
        if seg.glue and last then
          last.text = last.text .. seg[1]
          last.segs[#last.segs + 1] = seg
        else
          words[#words + 1] = { text = seg[1], segs = { seg }, br = seg.br }
        end
      end
    end
  end
  for i = 1, #words do
    local args, n = F.command(words, i)
    if args then
      links[#links + 1] = table.concat(args, " ")
      F.cmds[#links] = args
      for k = i, i + n - 1 do
        for _, seg in ipairs(words[k].segs) do
          local back = seg[4] or paper
          seg[2] = #links
          seg[3] = (back == colors.black or back == colors.blue or back == colors.gray) and colors.lightBlue or colors.blue
        end
      end
    end
  end
end

-- runs the command full screen, the same way SlimeOS runs a program
function F.run(args)
  if not (G and G.runProgram) then note = "Update SlimeOS to run commands" return end
  local ru = native()
  local code = "local args = " .. textutils.serialize(args) .. "\n"
    .. "local ask = " .. string.format("%q", ru and "Выполнить эту команду?" or "Run this command?") .. "\n"
    .. "local done = " .. string.format("%q", ru and "Нажмите любую клавишу..." or "Press any key to return...") .. "\n"
    .. [==[
print(table.concat(args, " "))
print()
print(ask)
print()
local _, row = term.getCursorPos()
term.write("[ Y / Enter ]   [ N ]")
print()
-- a key, either keyboard layout, or a click on a button
while true do
  local ev, a, x, y = os.pullEvent()
  if ev == "char" then
    a = a:lower()
    if a == "n" or a == "\242" or a == "\210" then return end
    if a == "y" or a == "\237" or a == "\205" then break end
  elseif ev == "key" and (a == keys.enter or a == keys.numPadEnter) then
    break
  elseif ev == "mouse_click" and y == row then
    if x <= 13 then break end
    if x >= 17 and x <= 21 then return end
  end
end
print("y")
shell.run(table.unpack(args))
print()
print(done)
os.pullEvent("key")
]==]
  local path = ".surf.run.lua"
  local f = fs.open(path, "w")
  if not f then note = "Cannot write " .. path return end
  f.write(code)
  f.close()
  G.runProgram(path)
  fs.delete(path)
end

-- HTML layout engine: parse() builds a tree of elements, render() turns it into
-- boxes. A box has its own width and rows, so blocks can be nested, framed and
-- put side by side. The result has the same format as before: rows of segments.
-- (kept inside F: the main chunk is short of locals)
F.L = {}
F.L.container = { div = true, section = true, article = true, aside = true, header = true, footer = true,
  nav = true, main = true, blockquote = true, pre = true, form = true, fieldset = true, center = true }
F.L.block = { dl = true, dt = true, dd = true, figure = true, figcaption = true, fieldset = true,
  thead = true, tbody = true, tfoot = true, details = true, summary = true, address = true }
for tag in pairs(BLOCK) do F.L.block[tag] = true end

-- HTML parser. It reads the page tag by tag, so ">" inside a quoted value, comments,
-- scripts and a lone "<" in the text do not break it.

-- elements whose content is not HTML
F.L.rawtext = { script = true, style = true, textarea = true, select = true, title = true,
  svg = true, template = true, iframe = true, xmp = true }

-- reads the attributes starting at pos; returns them as ' name="value"' pairs,
-- the position after ">" and whether the tag closed itself
function F.L.attributes(html, pos)
  local out, seen, size = {}, {}, #html
  while pos <= size do
    pos = html:match("^[%s]*()", pos)
    local c = html:sub(pos, pos)
    if c == ">" then return table.concat(out), pos + 1, false end
    if c == "<" then return table.concat(out), pos, false end  -- ">" is missing
    if c == "/" then
      if html:sub(pos + 1, pos + 1) == ">" then return table.concat(out), pos + 2, true end
      pos = pos + 1
    elseif c ~= "" then
      -- the first character may be anything, so the loop always moves on
      local name, after = html:match("^(.[^%s/>=<]*)()", pos)
      pos = html:match("^%s*()", after)
      local value
      if html:sub(pos, pos) == "=" then
        pos = html:match("^%s*()", pos + 1)
        local q = html:sub(pos, pos)
        local stop = (q == '"' or q == "'") and html:find(q, pos + 1, true)
        if stop then
          value, pos = html:sub(pos + 1, stop - 1), stop + 1
        else
          value, pos = html:match("^[\"']?([^%s>]*)()", pos)
        end
      end
      name = name:lower()
      if not seen[name] and name:match("^[%a_:][%w_%-:%.]*$") then
        seen[name] = true
        out[#out + 1] = value and (" " .. name .. '="' .. value:gsub('"', "&quot;") .. '"') or (" " .. name)
      end
    end
  end
  return table.concat(out), size + 1, false
end

-- calls emit("text", s), emit("open", tag, attr, selfClosed, inner) and emit("close", tag)
function F.L.tokenize(html, emit)
  local pos, from, size, count = 1, 1, #html, 0
  local function flush(to)
    if to >= from then emit("text", html:sub(from, to)) end
  end
  while true do
    local a = html:find("<", pos, true)
    if not a then break end
    local c = html:sub(a + 1, a + 1)
    if html:sub(a, a + 3) == "<!--" then
      flush(a - 1)
      local _, b = html:find("-->", a + 2, true)
      pos = (b or size) + 1
      from = pos
    elseif c == "!" or c == "?" then  -- doctype, CDATA, <?xml ...?>
      flush(a - 1)
      local b = html:find(">", a + 2, true)
      pos = (b or size) + 1
      from = pos
    elseif c == "/" and html:find("^%a", a + 2) then
      flush(a - 1)
      local tag = html:match("^[^%s/>]+", a + 2)
      local b = html:find(">", a + 2, true)
      pos = (b or size) + 1
      from = pos
      emit("close", tag:lower())
    elseif c:find("^%a") then
      flush(a - 1)
      local tag, after = html:match("^([^%s/><]+)()", a + 1)
      tag = tag:lower()
      local attr, next_, selfClosed = F.L.attributes(html, after)
      pos = next_
      local inner
      if F.L.rawtext[tag] and not selfClosed then
        local stop, e = html:find("</" .. anyCase(tag:gsub("%W", "%%%0")) .. "[%s/>]", pos)
        inner = html:sub(pos, (stop or size + 1) - 1)
        local b = stop and html:find(">", e, true)
        pos = (b or size) + 1
      end
      from = pos
      emit("open", tag, attr, selfClosed, inner)
    else
      pos = a + 1  -- just a "<" in the text
    end
    count = count + 1
    if count % 500 == 0 then pause() end
    if count > 40000 then from = size + 1 break end
  end
  flush(size)
end

-- builds the tree; also collects what the head says about styles
function F.L.parse(html, base)
  local root = { tag = "#root", attr = "", kids = {} }
  local doc = { sheets = {}, styles = {}, metas = {}, forms = {}, body = "" }
  local open, title, form, skipped = { root }, nil, nil, {}
  local function close(i) for j = #open, i, -1 do open[j] = nil end end
  -- close the nearest open element from `names`, but not past one from `stop`
  local function closeOpen(names, stop)
    for i = #open, 2, -1 do
      local t = open[i].tag
      if names[t] then close(i) return true end
      if stop[t] then return false end
    end
    return false
  end
  local cellStop = { table = true, td = true, th = true }
  local headings = { h1 = true, h2 = true, h3 = true, h4 = true, h5 = true, h6 = true }
  -- a start tag that ends an unclosed element before it
  local implied = {
    li = { { li = true }, { ul = true, ol = true, table = true, td = true } },
    tr = { { tr = true }, { table = true } },
    td = { { td = true, th = true }, { table = true, tr = true } },
    dt = { { dt = true, dd = true }, { dl = true, table = true } },
    a = { { a = true }, cellStop },
  }
  implied.th, implied.dd = implied.td, implied.dt
  local function append(node)
    local kids = open[#open].kids
    kids[#kids + 1] = node
  end

  F.L.tokenize(html, function(kind, tag, attr, selfClosed, inner)
    if kind == "text" then
      append({ text = tag })  -- the second argument is the text itself
    elseif kind == "open" then
      if tag == "title" then
        title = title or latin(entities(inner or "")):gsub("%s+", " "):match("^%s*(.-)%s*$")
        return
      elseif tag == "style" then doc.styles[#doc.styles + 1] = inner return
      elseif tag == "script" or tag == "svg" or tag == "template" then return
      elseif tag == "link" then doc.sheets[#doc.sheets + 1] = attr return
      elseif tag == "meta" then doc.metas[#doc.metas + 1] = attr return
      elseif tag == "html" or tag == "head" then return
      elseif tag == "body" then doc.body = attr return
      end
      if tag == "form" then
        local action = entities(CSS.attr(attr, "action") or "")
        form = { fields = {}, post = (CSS.attr(attr, "method") or ""):lower() == "post",
          action = action == "" and base or resolve(base, action) }
        doc.forms[#doc.forms + 1] = form
      end
      if implied[tag] then closeOpen(implied[tag][1], implied[tag][2]) end
      if F.L.block[tag] and tag ~= "br" then closeOpen({ p = true }, cellStop) end
      if headings[tag] and headings[open[#open].tag] then close(#open) end
      local node = { tag = tag, attr = attr, kids = {}, form = form, inner = inner }
      append(node)
      if inner or selfClosed or VOID[tag] then return end
      if #open < 60 then open[#open + 1] = node
      else skipped[tag] = (skipped[tag] or 0) + 1 end
    else
      if tag == "br" then append({ tag = "br", attr = "", kids = {} }) return end
      if tag == "form" then form = nil end
      if (skipped[tag] or 0) > 0 then skipped[tag] = skipped[tag] - 1 return end
      local stop = (tag == "table" or tag == "tr") and {} or (tag == "td" or tag == "th") and { table = true } or cellStop
      if headings[tag] then closeOpen(headings, stop)
      else closeOpen({ [tag] = true }, stop) end
    end
  end)
  return root, title, doc
end

-- a page is parsed once and the tree is used again for every new layout. Drawing
-- only reads it, except that it lists the fields of each form, so those start over
function F.L.cached(memo, key, source, base)
  local got = memo[key]
  if not got then
    got = { F.L.parse(source(), base) }
    memo[key] = got
  end
  for _, form in ipairs(got[3].forms) do form.fields = {} end
  return got[1], got[2], got[3]
end

-- the characters of a picture on the page are worked out once per width (and again
-- when the site colours take two slots away). Each layout gets its own copy to edit
function F.cells(img, cols, link)
  local made = img.made
  if not made or made.cols ~= cols or made.themed ~= themed then
    made = { cols = cols, themed = themed, rows = cells(img, cols) }
    img.made = made
  end
  local rows = {}
  for y, source in ipairs(made.rows) do
    local row = {}
    for x, seg in ipairs(source) do row[x] = { seg[1], link, seg[3], seg[4], img = true } end
    rows[y] = row
  end
  return rows
end

-- the rules are read again only when a style sheet is added or changes, or when the
-- screen colours to match against are different (the site took two slots)
function F.css(memo, texts)
  local got = memo.css
  local same = got and got.themed == themed and #got.texts == #texts
  for i = 1, same and #texts or 0 do
    if got.texts[i] ~= texts[i] then same = false break end
  end
  if not same then
    got = { themed = themed, texts = texts, rules = { count = 0 } }
    for _, text in ipairs(texts) do CSS.sheet(text, got.rules) end
    memo.css = got
  end
  return got.rules
end

-- how wide the content would like to be, in characters
function F.L.natural(node, sum)
  sum = sum or 0
  if sum > 200 then return sum end
  if node.text then
    local s = node.text:gsub("%s+", " ")
    if s ~= " " then sum = sum + #s end
  elseif node.tag == "input" then
    if (CSS.attr(node.attr, "type") or ""):lower() ~= "hidden" then sum = sum + 12 end
  elseif node.tag == "img" then
    sum = sum + math.max(12, #(CSS.attr(node.attr, "alt") or ""))
  else
    for _, kid in ipairs(node.kids) do sum = F.L.natural(kid, sum) end
  end
  return sum
end

-- make the widest columns narrower until all of them fit
function F.L.shrink(widths, room, least)
  local total = #widths - 1
  for _, w in ipairs(widths) do total = total + w end
  while total > room do
    local worst = 1
    for i = 2, #widths do if widths[i] > widths[worst] then worst = i end end
    if widths[worst] <= least then break end
    widths[worst], total = widths[worst] - 1, total - 1
  end
  return total
end

local function render(html, base)
  lines, links, title, wanted = {}, {}, nil, {}
  F.controls, F.cmds, F.pics = {}, {}, {}
  local count_ = 0
  -- every field of a form; the ones on screen also become clickable
  local function field(kind, attr, default, form)
    count_ = count_ + 1
    local c = { kind = kind, n = count_, form = form, default = default,
      name = CSS.attr(attr, "name"), value = default }
    if F.values[c.n] ~= nil then c.value = F.values[c.n] end
    if form then form.fields[#form.fields + 1] = c end
    return c
  end
  local function clickable(c, label)
    links[#links + 1] = label
    F.controls[#links] = c
    return #links
  end
  local link = nil
  local big = russian and not native() and (html:find("[\128-\159]") or html:find("&#1[01]%d%d;")) ~= nil

  local tree, doc
  local memo = page and page.html == html and page.base == base and page or {}
  tree, title, doc = F.L.cached(memo, "full", function() return html end, base)
  pause()
  -- style sheets: inline ones now, linked ones once they are downloaded
  local texts, linked = {}, 0
  for _, tag in ipairs(doc.sheets) do
    local rel, href = CSS.attr(tag, "rel"), CSS.attr(tag, "href")
    local target = rel and rel:lower() == "stylesheet" and href and resolve(base, entities(href))
    if target and linked < 3 then
      linked = linked + 1
      sheets[target] = true
      F.touch(target)
      local got = images[target]
      if got then texts[#texts + 1] = got.css
      elseif got == nil then wanted[#wanted + 1] = target end
    end
  end
  for _, body in ipairs(doc.styles) do texts[#texts + 1] = body end
  local rules = F.css(memo, texts)
  pause()

  -- the site's header and link colours
  local function vivid(c) return c and c[1] + c[2] + c[3] < 660 and c or nil end
  local brand, linkColour
  for _, meta in ipairs(doc.metas) do
    if (CSS.attr(meta, "name") or ""):lower() == "theme-color" then brand = vivid(CSS.rgb(CSS.attr(meta, "content"))) end
  end
  for _, key in ipairs({ "header", "nav", "#header", ".header", ".navbar", "#masthead" }) do
    brand = brand or vivid(rules[key] and rules[key].rawbg)
  end
  linkColour = vivid(rules.a and rules.a.rawfg)
  theme = (brand or linkColour) and { brand = brand, link = linkColour } or nil
  themed, PAL = theme ~= nil, nil
  local brandInk = brand and (brand[1] * 3 + brand[2] * 6 + brand[3] > 1400 and colors.black or colors.white)
  if reading then
    -- the article is cut out of the text without comments and scripts, then parsed again
    tree = F.L.cached(memo, "article", function()
      local plain = html:gsub("<!%-%-.-%-%->", "")
      for _, t in ipairs({ "script", "style", "svg", "template" }) do
        plain = plain:gsub("<" .. anyCase(t) .. "[%s>].-</" .. anyCase(t) .. "%s*>", " ")
        pause()
      end
      return article(plain)
    end, base)
    theme, themed, brand, linkColour = nil, false, nil, nil
  end
  local root = CSS.style(rules, "html", "", {})
  local top = CSS.style(rules, "body", doc.body, root)
  paper = not big and not reading and top.bg or nil
  local dark = paper == colors.black or paper == colors.gray or paper == colors.blue
    or paper == colors.brown or paper == colors.purple or paper == colors.green
  root.bg, root.fg = paper, dark and colors.white or nil

  -- ink that stays readable on its background
  local function ink(fg, bg, isLink)
    local back = bg or colors.white
    if not fg and isLink and (back == colors.blue or back == colors.black or back == colors.gray) then fg = colors.lightBlue end
    if not fg and (back == colors.black or back == colors.blue or back == colors.gray) then fg = colors.white end
    if not fg and isLink and linkColour and back == colors.white then fg = colors.pink end
    if fg == back then fg = back == colors.black and colors.white or colors.black end
    return fg
  end

  local function newBox(w, st, nav)
    return { w = w, st = st, nav = nav, rows = {}, line = {}, x = 0, space = false, hard = true,
      lineStyle = st, scanned = 0 }
  end
  local made = 0  -- rows produced, to stop on endless pages
  local function push(box, row)
    box.rows[#box.rows + 1] = row
    made = made + 1
  end
  local function spaces(n, bg) return { string.rep(" ", n), nil, nil, bg } end

  local function put(box, segments, style)
    local w = box.w
    if big or segments.wide then
      local rows = bigRows(segments, w, segments[1] and segments[1][3], style.bg)
      for _, row in ipairs(rows) do
        local used = #row
        local left = style.center and math.max(0, math.floor((w - used) / 2)) or 0
        if left > 0 then table.insert(row, 1, spaces(left, style.bg)) end
        if style.bg and style.bg ~= paper and w > used + left then row[#row + 1] = spaces(w - used - left, style.bg) end
        push(box, row)
      end
      return
    end
    local used = 0
    for _, s in ipairs(segments) do used = used + #s[1] end
    local left = style.center and math.max(0, math.floor((w - used) / 2)) or 0
    if left > 0 then table.insert(segments, 1, spaces(left, style.bg)) end
    if style.bg and style.bg ~= paper and w > used + left then segments[#segments + 1] = spaces(w - used - left, style.bg) end
    push(box, segments)
  end

  local function newline(box, blank)
    box.hard = true
    if box.x > 0 then put(box, box.line, box.lineStyle) end
    if blank and box.rows[#box.rows] and #box.rows[#box.rows] > 0 then push(box, {}) end
    box.line, box.x, box.space = {}, 0, false
  end
  -- end of a block: "wget run ..." may wrap inside it, but never crosses into another
  local function finish(box, blank)
    newline(box)
    local own = {}
    for i = box.scanned + 1, #box.rows do own[#own + 1] = box.rows[i] end
    F.findCommands(own, paper)
    if blank then newline(box, true) end
    box.scanned = #box.rows
  end

  local function add(box, word, st)
    local seg = { word, link, ink(st.fg, st.bg, link), st.bg }
    if st.button then seg[3], seg[4] = colors.black, colors.lightGray end
    -- glue: no space before this word; br: it starts a new block
    local br, glue = box.hard, not box.space and not box.hard
    -- Windows-1251 Cyrillic has no pixel glyphs, so such headings stay small
    local wide = st.heading and not big and not word:find("[\160-\255]")
    if box.x > 0 and (box.line.wide or false) ~= (wide or false) then newline(box) end
    local limit, gapWidth = box.w, 1
    local function size(s) return (big or wide) and width(s) or #s end
    if big or wide then limit, gapWidth = box.w * 2, 3 end
    local gap = (box.space and box.x > 0) and gapWidth or 0
    if box.x + gap + size(word) > limit then newline(box) gap = 0 end
    if box.x == 0 then box.lineStyle = st end
    if gap > 0 then
      local prev = box.line[#box.line]
      box.line[#box.line + 1] = { " ", prev and prev[2] == link and link or nil, seg[3],
        prev and prev[4] == seg[4] and seg[4] or st.bg }
      box.x = box.x + gap
    end
    while size(word) > limit and #word > 1 do
      local n = #word - 1
      while n > 1 and size(word:sub(1, n)) > limit do n = n - 1 end
      put(box, { { word:sub(1, n), link, seg[3], seg[4], glue = glue, br = br }, wide = wide }, st)
      glue, br = true, false
      word = word:sub(n + 1)
    end
    seg[1], seg.glue, seg.br = word, glue, br
    box.hard = false
    box.line.wide = wide or nil
    box.line[#box.line + 1] = seg
    box.x = box.x + size(word)
    box.space = false
  end
  local function edge(box, st, left)
    if big or st.hidden then return end
    local seg = { "\149", link, left and colors.gray or colors.lightGray, left and colors.lightGray or colors.gray, img = true }
    if box.x + 2 > box.w then newline(box) end
    if left and box.space and box.x > 0 then box.line[#box.line + 1] = { " ", nil, nil, st.bg } box.x = box.x + 1 end
    if box.x == 0 then box.lineStyle = st end
    box.line[#box.line + 1] = seg
    box.x = box.x + 1
    box.space = not left
  end
  local function text(box, s, st)
    if st.hidden then return end
    s = entities(s)
    if s:match("^%s") then box.space = true end
    for word, ws in s:gmatch("(%S+)(%s*)") do
      add(box, word, st)
      box.space = ws ~= ""
    end
  end

  local function trim(rows)
    while rows[1] and #rows[1] == 0 do table.remove(rows, 1) end
    while rows[#rows] and #rows[#rows] == 0 do rows[#rows] = nil end
    return rows
  end
  -- append a row of a child box to `row`, filled up to exactly w cells
  local function fill(row, source, w, bg)
    local used = 0
    for _, s in ipairs(source or {}) do
      if used + #s[1] > w then break end
      s[4] = s[4] or bg
      row[#row + 1] = s
      used = used + #s[1]
    end
    if used < w then row[#row + 1] = spaces(w - used, bg) end
  end

  local function computed(node, parent, nav)
    local tag, attr = node.tag, node.attr
    local st = CSS.style(rules, tag, attr, parent)
    if tag == "button" then st.button = true end
    st.button = st.button or parent.button
    if tag == "h1" and not st.own then st.bg, st.fg = colors.blue, colors.white end
    if tag == "h1" or tag == "h2" then st.heading = true end
    if not st.own and not paper and (tag == "nav" or tag == "header" or tag == "pre" or tag == "blockquote") then
      st.bg, st.own = colors.lightGray, colors.lightGray
    end
    if (tag == "h2" or tag == "h3") and st.fg == parent.fg then st.fg = colors.purple end
    if brand and (tag == "header" or tag == "nav" or tag == "h1") then
      st.bg, st.fg, st.own = colors.magenta, brandInk, colors.magenta
    end
    st.classes = {}
    for class in (CSS.attr(attr:lower(), "class") or ""):gmatch("%S+") do
      st.classes[class] = true
      local part = class:match("^col%-%a%a%-(%d+)$") or class:match("^col%-(%d+)$")
      if part then st.pct = st.pct or math.floor(tonumber(part) * 100 / 12) end
    end
    if reading then
      -- the site's colours are dropped; blocks that look like clutter are hidden
      if tag ~= "h1" then st.fg, st.bg, st.own = parent.fg, parent.bg, nil end
      st.center, st.border, st.classes, st.display = false, nil, {}, nil
      if tag ~= "body" and tag ~= "article" and tag ~= "main" then
        local names = (CSS.attr(attr, "class") or "") .. " " .. (CSS.attr(attr, "id") or "")
        for word in names:lower():gmatch("%a+") do
          if JUNK[word] then st.hidden = true break end
        end
      end
    end
    return st
  end

  local walk, element

  function walk(box, node, st)
    for _, kid in ipairs(node.kids) do
      if made > 3000 then return end
      if kid.text then text(box, kid.text, st) else element(box, kid, st) end
    end
  end

  local columns

  local function flexed(st)
    if st.column then return false end
    if st.display == "flex" or st.display == "inline-flex" then return true end
    if st.display == "grid" then return (st.tracks or 2) > 1 end
    return not st.display and st.classes ~= nil and (st.classes.row or st.classes.columns) == true
  end

  -- a child box as a list of rows of its own
  local function inner(node, st, w, nav, flex, list)
    local box = newBox(w, st, nav)
    box.list = list
    if not (flex and columns(box, node, st)) then walk(box, node, st) end
    finish(box)
    return trim(box.rows)
  end

  -- put finished columns side by side into the box
  local function beside(box, cols, widths, bg)
    local height = 0
    for _, rows in ipairs(cols) do height = math.max(height, #rows) end
    for h = 1, height do
      local row = {}
      for i, rows in ipairs(cols) do
        fill(row, rows[h], widths[i], bg)
        if i < #cols then row[#row + 1] = spaces(1, bg) end
      end
      push(box, row)
    end
  end

  -- framed card, or a panel filled with its background colour
  local function card(box, node, st, framed)
    finish(box, true)
    local w = box.w
    local bg = st.bg or paper or colors.white
    local pad = framed and 2 or 1
    local rows = inner(node, st, w - pad * 2, box.nav, flexed(st) and not box.nav)
    if #rows == 0 then return end
    local outer = box.st.bg or paper or colors.white
    local rim = (bg == colors.gray) and colors.lightGray or colors.gray
    local function ch(c, fg, back) return { c, nil, fg, back, img = true } end
    if framed then
      push(box, { ch("\151", rim, bg), ch(string.rep("\131", w - 2), rim, bg), ch("\148", outer, rim) })
    end
    for _, source in ipairs(rows) do
      local row = framed and { ch("\149", rim, bg), spaces(1, bg) } or { spaces(1, bg) }
      fill(row, source, w - pad * 2, bg)
      row[#row + 1] = spaces(1, bg)
      if framed then row[#row + 1] = ch("\149", bg, rim) end
      push(box, row)
    end
    if framed then
      push(box, { ch("\138", bg, rim), ch(string.rep("\143", w - 2), bg, rim), ch("\133", bg, rim) })
    end
    box.scanned = #box.rows
    newline(box, true)
  end

  -- flex and grid containers; returns false when they are better shown one under another
  function columns(box, node, st)
    local items = {}
    for _, kid in ipairs(node.kids) do
      if kid.tag and not VOID[kid.tag] then items[#items + 1] = kid
      elseif kid.tag or kid.text:find("%S") then return false end
    end
    local w, scale = box.w, big and 2 or 1
    local least = 12 * scale
    local fit = math.floor((w + 1) / (least + 1))
    if #items < 2 then return false end
    local styles, hidden, all = {}, {}, items
    items = {}
    for _, item in ipairs(all) do
      local own = computed(item, st)
      if own.hidden then hidden[#hidden + 1] = item
      else
        items[#items + 1] = item
        styles[#items] = own
      end
    end
    if #items < 2 then return false end
    local groups = {}
    local grid = st.display == "grid" or st.display == "inline-grid"
    local flexible = {}
    if not grid then
      local want, total = {}, #items - 1
      for i, item in ipairs(items) do
        local n = styles[i].pct and math.floor(w * styles[i].pct / 100) or F.L.natural(item) * scale + 2
        want[i] = math.max(6, math.min(w, n))
        total = total + want[i]
      end
      if total <= w then
        local spare = math.floor((w - total) / #items)
        for i = 1, #items do want[i] = want[i] + spare end
        groups[1], flexible[1] = items, want
      elseif #items <= fit then
        F.L.shrink(want, w, least)
        local sum = #items - 1
        for i = 1, #items do sum = sum + want[i] end
        if sum <= w then groups[1], flexible[1] = items, want end
      end
    end
    if not groups[1] then
      local per = math.min(fit, #items, grid and (st.tracks or #items) or fit)
      per = math.max(1, per)  -- a narrow window: one under another
      local each = math.floor((w - per + 1) / per)
      for i, item in ipairs(items) do
        local g = math.floor((i - 1) / per) + 1
        groups[g] = groups[g] or {}
        flexible[g] = flexible[g] or {}
        groups[g][#groups[g] + 1] = item
        flexible[g][#flexible[g] + 1] = each
      end
    end
    finish(box, true)
    for _, item in ipairs(hidden) do element(box, item, st) end
    local i = 0
    for g, group in ipairs(groups) do
      local cols = {}
      for c, item in ipairs(group) do
        i = i + 1
        -- the column holds the element itself, so its frame and colours are kept
        cols[c] = inner({ kids = { item } }, st, flexible[g][c], box.nav)
      end
      beside(box, cols, flexible[g], st.bg)
      if g < #groups then push(box, {}) end
      if made > 3000 then break end
    end
    box.scanned = #box.rows
    newline(box, true)
    return true
  end

  local function tableBox(box, node, st)
    local grid, caption = {}, {}
    local function collect(parent, style)
      local loose
      for _, kid in ipairs(parent.kids) do
        if kid.tag == "tr" then
          loose = nil
          local row = { st = computed(kid, style) }
          for _, c in ipairs(kid.kids) do
            if c.tag then row[#row + 1] = c end
          end
          if #row > 0 and not row.st.hidden then grid[#grid + 1] = row end
        elseif kid.tag == "td" or kid.tag == "th" then
          if not loose then loose = { st = style } grid[#grid + 1] = loose end
          loose[#loose + 1] = kid
        elseif kid.tag == "thead" or kid.tag == "tbody" or kid.tag == "tfoot" then collect(kid, computed(kid, style))
        elseif kid.tag or kid.text:find("%S") then caption[#caption + 1] = kid
        end
      end
    end
    collect(node, st)
    finish(box, true)
    if #caption > 0 then walk(box, { kids = caption }, st) finish(box) end
    local w, scale = box.w, big and 2 or 1
    local count, widths = 0, {}
    local function span(c) return math.max(1, math.min(12, tonumber(CSS.attr(c.attr, "colspan")) or 1)) end
    for _, row in ipairs(grid) do
      local i = 0
      for _, c in ipairs(row) do
        local s = span(c)
        if s == 1 then widths[i + 1] = math.max(widths[i + 1] or 1, math.min(w, F.L.natural(c) * scale)) end
        i = i + s
      end
      count = math.max(count, i)
    end
    for i = 1, count do widths[i] = widths[i] or 1 end
    local least = 5 * scale
    local fits = count > 1 and count * (least + 1) - 1 <= w and F.L.shrink(widths, w, least) <= w
    for r, row in ipairs(grid) do
      local cols, used, i = {}, {}, 0
      for _, c in ipairs(row) do
        local s = span(c)
        local room = w
        if fits then
          room = s - 1
          for k = i + 1, i + s do room = room + (widths[k] or 0) end
        end
        i = i + s
        local cst = computed(c, row.st)
        local rows = inner(c, cst, room, box.nav)
        if fits then cols[#cols + 1], used[#used + 1] = rows, room
        else for _, part in ipairs(rows) do push(box, part) end end
      end
      if fits then beside(box, cols, used, row.st.bg) end
      if r % 30 == 0 then pause() end
      if made > 3000 then break end
    end
    box.scanned = #box.rows
    newline(box, true)
  end

  -- list item: the marker hangs left of the text, nested lists move further right
  local function item(box, node, st, mark)
    finish(box)
    local indent = #mark + 1
    local rows = inner(node, st, box.w - indent, box.nav, false, box.list)
    for i, source in ipairs(rows) do
      local row = { { i == 1 and mark .. " " or string.rep(" ", indent), nil, ink(st.fg, st.bg), st.bg } }
      for _, s in ipairs(source) do row[#row + 1] = s end
      push(box, row)
    end
    box.scanned = #box.rows
  end

  local function input(box, node, st)
    local attr, form = node.attr, node.form
    local kind = (CSS.attr(attr, "type") or "text"):lower()
    local value = entities(CSS.attr(attr, "value") or "")
    local c
    if kind == "checkbox" or kind == "radio" then
      c = field(kind, attr, attr:lower():find("%schecked") ~= nil, form)
      c.on = value ~= "" and value or "on"
    else
      c = field(kind, attr, value, form)
    end
    -- a hidden field is sent with the form but never drawn
    if kind == "hidden" or st.hidden then return end
    st.button = true
    local outer = link
    link = clickable(c, c.name or kind)
    box.space = true
    edge(box, st, true)
    box.space = false
    if kind == "submit" or kind == "button" or kind == "reset" or kind == "image" then
      text(box, value ~= "" and value or "OK", st)
    elseif kind == "checkbox" or kind == "radio" then add(box, c.value and "[x]" or "[ ]", st)
    else
      local shown = c.value
      if kind == "password" then shown = string.rep("*", #shown) end
      if shown == "" then shown = latin(CSS.attr(attr, "placeholder") or "")
      elseif F.values[c.n] == nil then shown = latin(shown) end
      add(box, F.box(shown, box.w - 4), st)
    end
    edge(box, st, false)
    link = outer
    box.space = true
  end

  local function choice(box, node, st)
    local attr = node.attr
    local c
    if node.tag == "textarea" then
      c = field("textarea", attr, entities(node.inner), node.form)
    else
      local options, chosen = {}, 1
      for oattr, label in node.inner:gmatch("<[Oo][Pp][Tt][Ii][Oo][Nn]([^>]*)>([^<]*)") do
        label = entities(label):gsub("%s+", " "):match("^%s*(.-)%s*$")
        local v = CSS.attr(oattr, "value")
        options[#options + 1] = { label = latin(label), value = v and entities(v) or label }
        if oattr:lower():find("selected") then chosen = #options end
      end
      c = field("select", attr, chosen, node.form)
      c.options = options
    end
    if st.hidden then return end
    local outer = link
    link = clickable(c, c.name or "Field")
    box.space = true
    if c.kind == "select" then
      local shown = "[" .. (c.options[c.value] and c.options[c.value].label or ""):sub(1, math.max(3, math.min(16, box.w - 4))) .. " v]"
      for word in shown:gmatch("%S+") do add(box, word, st) box.space = true end
    else
      add(box, F.box(c.value, box.w - 4), st)
      box.space = true
    end
    link = outer
  end

  -- a piece of text that opens the picture full screen
  local function opener(box, st, view, label)
    local outer = link
    links[#links + 1] = view.src
    link = #links
    F.pics[link] = view
    box.space = true
    for word in label:gmatch("%S+") do
      add(box, word, st)
      box.space = true
    end
    link = outer
  end

  local function image(box, node, st)
    if st.hidden then return end
    local attr = node.attr
    local alt = entities(CSS.attr(attr, "alt") or "")
    -- one-pixel counters are not pictures
    if (tonumber(CSS.attr(attr, "width")) or 9) < 3 or (tonumber(CSS.attr(attr, "height")) or 9) < 3 then return end
    local src = F.picSource(attr)
    local target = src and resolve(base, entities(src))
    if not target then
      if alt ~= "" then text(box, " [" .. alt .. "] ", st) end
      return
    end
    local ext = extension(target)
    local load = (ext == "nfp" or ext == "nft") and target or converted(target)
    F.touch(load)
    local img = images[load]
    local view = { src = target, img = img or nil }
    -- a picture inside a link still leads to the link, so it gets its own "open" mark
    local linked = link and links[link] ~= target
    if img and (img.pixels or img.rows) then
      newline(box)
      for _, row in ipairs(F.cells(img, box.w, link)) do
        for _, seg in ipairs(row) do seg.pic = view end
        if st.center and #row < box.w then
          table.insert(row, 1, spaces(math.floor((box.w - #row) / 2), st.bg))
        end
        push(box, row)
      end
      if linked and (img.w or 99) >= 32 then
        opener(box, st, view, ext == "gif" and "[+GIF]" or "[+]")
        newline(box)
      end
    else
      if img == nil and #wanted < 24 then wanted[#wanted + 1] = load end
      local label = "[" .. (ext == "gif" and "GIF" or "Picture")
      if alt ~= "" then label = label .. ": " .. latin(alt):sub(1, 30) end
      if linked then
        if alt ~= "" then text(box, " " .. (CSS.attr(attr, "alt") or ""), st) end
        opener(box, st, view, ext == "gif" and "[+GIF]" or "[+]")
      else
        opener(box, st, view, label .. "]")
      end
    end
  end

  local visited = 0
  function element(box, node, parent)
    visited = visited + 1
    if visited % 300 == 0 then pause() end
    local tag = node.tag
    local st = computed(node, parent, box.nav)
    if tag == "input" then return input(box, node, st) end
    if tag == "textarea" or tag == "select" then return choice(box, node, st) end
    if tag == "img" then return image(box, node, st) end
    if tag == "br" then if not st.hidden then newline(box) end return end
    if tag == "hr" then
      if not st.hidden then
        finish(box)
        push(box, { { string.rep("\140", box.w), nil, colors.lightGray, st.bg or paper or colors.white, img = true } })
        box.scanned = #box.rows
      end
      return
    end

    if tag == "a" then
      local outer = link
      local href = CSS.attr(node.attr, "href")
      local target = href and resolve(base, entities(href))
      link = nil
      if target then
        links[#links + 1] = target
        link = #links
      end
      if st.display == "block" and not st.hidden then
        finish(box)
        walk(box, node, st)
        finish(box)
      else
        walk(box, node, st)
      end
      link = outer
      return
    end
    if tag == "button" then
      if st.hidden then return end
      local kind = (CSS.attr(node.attr, "type") or "submit"):lower()
      local c = { kind = kind, form = node.form, name = CSS.attr(node.attr, "name"),
        value = entities(CSS.attr(node.attr, "value") or "") }
      if node.form and kind == "submit" then node.form.fields[#node.form.fields + 1] = c end
      local outer = link
      if not link then link = clickable(c, "Button") end
      edge(box, st, true)
      box.space = false
      walk(box, node, st)
      edge(box, st, false)
      link = outer
      return
    end

    -- hidden parts are still walked: their form fields are sent too
    if st.hidden then return walk(box, node, st) end

    -- a menu in <nav> stays on one line: Home | News | About
    local inNav = box.nav or tag == "nav"
    if inNav and (tag == "ul" or tag == "ol" or tag == "li") then
      if tag == "li" and box.x > 0 then box.space = true add(box, "|", st) box.space = true end
      return walk(box, node, st)
    end
    local outerNav = box.nav
    box.nav = inNav

    local isBlock = F.L.block[tag] or st.display == "block" or st.display == "flex" or st.display == "grid"
    if st.display == "inline" or st.display == "inline-block" or st.display == "inline-flex" then isBlock = false end
    local blank = tag == "p" or tag:match("^h%d$") ~= nil or (tag == "ul" or tag == "ol") and not box.list

    local framed = not reading and (F.L.container[tag] or tag == "div") and box.w >= 14
      and (st.border or st.classes.card or st.classes.panel or tag == "fieldset")
    local panel = not framed and F.L.container[tag] and st.own and st.own ~= paper and box.w >= 14

    if tag == "table" then tableBox(box, node, st)
    elseif tag == "li" and box.w >= 12 then
      local mark = "*"
      if box.list and box.list.ordered then
        box.list.n = box.list.n + 1
        mark = box.list.n .. "."
      end
      item(box, node, st, mark)
    elseif framed or panel then card(box, node, st, framed)
    elseif flexed(st) and not inNav and columns(box, node, st) then
    elseif tag == "ul" or tag == "ol" then
      finish(box, blank)
      local outer = box.list
      box.list = { ordered = tag == "ol", n = 0 }
      walk(box, node, st)
      box.list = outer
      finish(box, blank)
    elseif isBlock then
      finish(box, blank)
      walk(box, node, st)
      finish(box, blank)
    else
      if tag == "td" or tag == "th" then box.space = true end
      walk(box, node, st)
    end
    box.nav = outerNav
  end

  local page_ = newBox(CW, root)
  walk(page_, tree, root)
  finish(page_)
  lines = page_.rows
end

local RECENT, recent = ".surf.recent", {}
if fs.exists(RECENT) then
  local f = fs.open(RECENT, "r")
  recent = textutils.unserialize(f.readAll()) or {}
  f.close()
end
-- history and bookmarks are kept in a secret GitHub Gist
F.sync = (function()
  local CONF, LOG, FILE, API = ".surf.cloud", ".surf.history", "surf-sync.txt", "https://api.github.com/gists"
  local S, ready, dirty, job = {}, false, false, nil
  local failed, last = nil, nil  -- shown on the sync screen
  local function load_(path)
    if not fs.exists(path) then return nil end
    local f = fs.open(path, "r")
    local t = f and textutils.unserialize(f.readAll() or "")
    if f then f.close() end
    return type(t) == "table" and t or nil
  end
  local function save(path, t)
    local f = fs.open(path, "w")
    if not f then note = "Disk is full" return end
    f.write(textutils.serialize(t))
    f.close()
  end
  local conf, log = load_(CONF), load_(LOG) or {}

  local function call(method, address, body, done)
    address = address .. (address:find("?", 1, true) and "&" or "?") .. "t=" .. os.epoch("utc")
    job = { url = address, done = done, at = os.clock() }
    http.request({ url = address, method = method, binary = true, timeout = 20,
      body = body and textutils.serializeJSON(body), headers = {
        ["Authorization"] = "Bearer " .. conf.token, ["User-Agent"] = "Surf",
        ["Accept"] = "application/vnd.github+json", ["Content-Type"] = "application/json" } })
  end
  -- only plain ASCII goes up, Russian letters are written as Lua escapes
  local function files()
    local text = textutils.serialize({ marks = marks, history = log })
    text = text:gsub("[\128-\255]", function(c) return "\\" .. c:byte() end)
    return { [FILE] = { content = text } }
  end
  local function push()
    if not (conf and ready and http) then return end
    if job and os.clock() - job.at < 30 then return end
    dirty = false
    call("PATCH", API .. "/" .. conf.gist, { files = files() }, function()
      failed, last = nil, os.clock()
      if dirty then push() end
    end)
  end
  -- what is in the cloud joins what is on this computer
  local function merge(data)
    local file = data.files and data.files[FILE]
    local cloud = file and textutils.unserialize(file.content or "")
    if type(cloud) ~= "table" then failed = "data" note = "Cloud: bad data, nothing changed" return end
    local seen = {}
    for _, m in ipairs(marks) do seen[m.url] = true end
    for _, m in ipairs(cloud.marks or {}) do
      if not seen[m.url] then marks[#marks + 1] = m seen[m.url] = true end
    end
    local have = {}
    for _, h in ipairs(log) do have[h.url] = h end
    for _, h in ipairs(cloud.history or {}) do
      if not have[h.url] then log[#log + 1] = h have[h.url] = h
      elseif (h.t or 0) > (have[h.url].t or 0) then have[h.url].t, have[h.url].title = h.t, h.title end
    end
    table.sort(log, function(a, b) return (a.t or 0) > (b.t or 0) end)
    while #log > 200 do log[#log] = nil end
    for i = 1, 6 do recent[i] = log[i] and { url = log[i].url, title = log[i].title } end
    save(STORE, marks) save(LOG, log) save(RECENT, recent)
    ready, failed, last = true, nil, os.clock()
    note = "Cloud: synced"
    push()
  end
  local function pull()
    call("GET", API .. "/" .. conf.gist, nil, merge)
  end
  -- first run with a token: use the Surf gist of this account or make one
  local function find()
    call("GET", API .. "?per_page=100", nil, function(list)
      for _, g in ipairs(list) do
        if g.files and g.files[FILE] then
          conf.gist = g.id save(CONF, conf) pull()
          return
        end
      end
      call("POST", API, { description = "Surf sync", public = false, files = files() }, function(g)
        if not g.id then failed = "data" note = "Cloud: could not create a gist" return end
        conf.gist, ready = g.id, true
        failed, last = nil, os.clock()
        save(CONF, conf)
        note = "Cloud: connected"
        if dirty then push() end
      end)
    end)
  end
  local function start()
    if not (conf and http) then return end
    if conf.gist then pull() else find() end
  end

  function S.changed()
    dirty = true
    if ready then push()
    elseif not job or os.clock() - job.at >= 30 then start() end
  end
  function S.visit(address, name)
    if not address:match("^https?://") then return end
    for i = #log, 1, -1 do if log[i].url == address then table.remove(log, i) end end
    table.insert(log, 1, { url = address, title = name or address, t = os.epoch("utc") })
    log[201] = nil
    save(LOG, log)
    S.changed()
  end
  function S.page()
    local out = { "<title>History</title><h1>History</h1>" }
    for _, h in ipairs(log) do
      out[#out + 1] = '<p><a href="' .. h.url:gsub('"', "%%22") .. '">'
        .. h.title:gsub("&", "&amp;"):gsub("<", "&lt;") .. "</a></p>"
    end
    return table.concat(out)
  end
  -- "cloud <token>" or "cloud off" typed into the address bar
  function S.command(text)
    local value = text:match("^cloud%s+(%S+)$")
    if not value then return false end
    if typed[#typed] and typed[#typed]:match("^%s*cloud") then typed[#typed] = nil end
    job, ready, failed, last = nil, false, nil, nil
    if value == "off" then
      conf = nil
      if fs.exists(CONF) then fs.delete(CONF) end
      note = "Cloud: off"
    elseif not http then note = "HTTP is disabled on this computer"
    else
      conf = { token = value }
      save(CONF, conf)
      note = "Cloud: connecting..."
      start()
    end
    return true
  end
  function S.http(event, address, first, second)
    if not job or address ~= job.url then return false end
    local done = job.done
    job = nil
    local res = type(first) == "table" and first.readAll and first
      or type(second) == "table" and second.readAll and second or nil
    local code = res and res.getResponseCode and res.getResponseCode() or 0
    local body = res and res.readAll() or ""
    if res then res.close() end
    if event ~= "http_success" then
      failed = code == 401 and "token" or code > 0 and code or "net"
      note = code == 401 and "Cloud: wrong token" or "Cloud: error " .. (code > 0 and code or "no answer")
      return true
    end
    local data = textutils.unserializeJSON(body)
    if type(data) == "table" then done(data) else failed = "data" note = "Cloud: bad answer" end
    return true
  end
  -- "off", "busy", "ok" or "error", then the reason, counts and seconds since the last sync
  function S.info()
    local busy = job and os.clock() - job.at < 30
    local what = not conf and "off" or busy and "busy" or failed and "error" or ready and "ok" or "error"
    return what, failed or "net", #marks, #log, last and math.floor(os.clock() - last)
  end
  function S.now()
    if not conf then return end
    job, ready, failed = nil, false, nil
    start()
  end
  start()
  return S
end)()

local function remember(address, name)
  if address == HOME or address:match("^surf:") then return end
  F.sync.visit(address, name)
  for i = #recent, 1, -1 do if recent[i].url == address then table.remove(recent, i) end end
  table.insert(recent, 1, { url = address, title = name or address })
  recent[7] = nil
  local f = fs.open(RECENT, "w")
  if f then f.write(textutils.serialize(recent)) f.close() end
end

local function homePage()
  local saved = ""
  for _, m in ipairs(marks) do
    saved = saved .. '<p><a href="' .. m.url .. '">' .. m.title:gsub("&", "&amp;"):gsub("<", "&lt;") .. "</a></p>"
  end
  if saved ~= "" then saved = "<h2>Bookmarks</h2>" .. saved end
  return [[<title>Welcome</title><h1>Welcome to Surf</h1><p>Click Address to type, or open the Surf menu at the top of the screen.</p>
    <p>G address, S search, H home, R reload, F forward, Backspace back, B bookmark, P print, T translit, V picture, M reading mode.</p>]] .. saved
end

-- rebuild the page, also after the window is resized
local function layout()
  state.msel = nil
  F.dirty, F.used = false, {}
  if page.image then
    theme, themed, PAL = nil, false, nil
    lines, links, title, wanted = F.cells(page.image, CW), {}, "Picture", {}
    local view = { src = page.base, img = page.image }
    F.pics = {}
    for _, row in ipairs(lines) do for _, seg in ipairs(row) do seg.pic = view end end
  else
    render(page.html, page.base)
    if reading and url ~= HOME then
      local shown = 0
      for _, row in ipairs(lines) do
        for _, seg in ipairs(row) do shown = shown + #(seg[1]:gsub("%s", "")) end
      end
      if shown < 200 then  -- nothing like an article here, so show the whole page
        reading = false
        render(page.html, page.base)
        reading = true
        note = "No article found"
      end
    end
  end
  F.trim()
end

local function show(html, base, image)
  F.values = {}
  page = { html = html, base = base, image = image }
  layout()
end

local function stopSound()
  if audio then audio.speaker.stop() audio = nil end
  state.status = nil
end

local function feed()
  if not audio then return end
  if not audio.buffer then
    if audio.pos > #audio.data then audio, note, state.status = nil, nil, nil return end
    audio.buffer = audio.decode(audio.data:sub(audio.pos, audio.pos + 16383))
    audio.pos = audio.pos + 16384
  end
  if audio.speaker.playAudio(audio.buffer) then audio.buffer = nil end
end

-- up to four downloads at once; F.flying: requested address -> job
F.flying, F.used, F.stamp, F.tick = {}, {}, {}, 0

-- a picture the open page needs is never dropped; of the others the newest 30 are kept
function F.trim()
  local old = {}
  for address in pairs(images) do
    if not F.used[address] then old[#old + 1] = address end
  end
  table.sort(old, function(a, b) return (F.stamp[a] or 0) > (F.stamp[b] or 0) end)
  for i = 31, #old do images[old[i]], F.stamp[old[i]] = nil, nil end
end

function F.touch(address)
  F.tick = F.tick + 1
  F.used[address], F.stamp[address] = true, F.tick
end

local function fetch()
  local busy, asked = 0, {}
  for url, job in pairs(F.flying) do
    -- an answer that never came (the window was closed) must not hold a place for ever
    if os.clock() - job.at > 60 then F.flying[url] = nil
    else busy, asked[job.key] = busy + 1, true end
  end
  if page and page.stopped then return end
  for _, address in ipairs(wanted) do
    if busy >= 4 then return end
    if images[address] == nil and not asked[address] and not F.flying[address] then
      busy, asked[address] = busy + 1, true
      F.flying[address] = { key = address, at = os.clock() }
      http.request({ url = address, binary = true,
        headers = { ["User-Agent"] = "Surf/1.0", ["Accept"] = "image/png,*/*" } })
    end
  end
end

-- is anything still on its way for the page that is open?
function F.loading()
  if not page or page.stopped then return false end
  for _, job in pairs(F.flying) do
    if F.used[job.key] then return true end
  end
  return false
end

-- the page is rebuilt at most twice a second while pictures keep coming
function F.flush()
  if not F.dirty then return false end
  F.dirty = false
  if page and not page.image then layout() end
  fetch()
  return true
end

-- a failed picture is remembered as false, so it is not asked for again
local function pictureArrived(url, ok, res)
  local job = F.flying[url]
  F.flying[url] = nil
  local address, direct = job.key, job.direct
  -- left the page or pressed Stop: drop the answer without spending time on it
  if not F.used[address] or page and page.stopped then
    if res then res.close() end
    fetch()
    if not next(F.flying) then F.flush() end
    return
  end
  local img = false
  if res then
    local body = ok and res.readAll()
    res.close()
    if sheets[address] then
      img = body and { css = body:sub(1, 60000) } or false
    elseif body and #body <= (direct and 600000 or 400000) then
      local kind = address:sub(1, #PROXY) == PROXY and "png" or extension(address)
      if direct then kind = extension(F.original(address)) end
      local good, decoded = pcall(picture, body, kind)
      img = good and decoded or false
    end
  end
  if not img and not direct and address:sub(1, #PROXY) == PROXY then
    local original = F.original(address)
    if not F.flying[original] then
      F.flying[original] = { key = address, direct = true, at = os.clock() }
      http.request({ url = original, binary = true, headers = { ["User-Agent"] = "Mozilla/5.0 (compatible; Surf/1.0)" } })
      return
    end
  end
  images[address] = img
  F.tick = F.tick + 1
  F.stamp[address] = F.tick
  if img and page and not page.image then F.dirty = true end
  fetch()
  if not next(F.flying) then
    F.flush()  -- that was the last one: show it at once
  elseif F.dirty and (not state.timer or os.clock() - (state.armed or 0) > 1) then
    state.timer, state.armed = os.startTimer(0.5), os.clock()
  end
end

local function request(target, action, hops)
  pending = { url = target, action = action, hops = hops or 0 }
  note = "Opening " .. target
  local body = F.body
  F.body = nil
  http.request({ url = target, binary = true, redirect = false, body = body, timeout = 20,
    headers = { ["User-Agent"] = "Surf/1.0 (text browser)", ["Accept"] = "text/html,text/plain",
      ["Content-Type"] = body and "application/x-www-form-urlencoded" or nil } })
end

-- action: nil for a new page, "back", "fwd" or "reload"
-- <meta http-equiv="refresh">: the address a page sends the visitor on to
function F.refresh(html, base)
  for tag in html:gsub("<!%-%-.-%-%->", ""):gmatch("<[Mm][Ee][Tt][Aa]%s[^>]*>") do
    if tag:lower():find("http%-equiv%s*=%s*[\"']?%s*refresh") then
      local value = tag:match('[Cc][Oo][Nn][Tt][Ee][Nn][Tt]%s*=%s*"(.-)"') or tag:match("[Cc][Oo][Nn][Tt][Ee][Nn][Tt]%s*=%s*'(.-)'")
      local delay, address = (value or ""):match("^%s*(%d+)[%d%.]*%s*[;,]%s*[Uu][Rr][Ll]%s*=%s*(.-)%s*$")
      -- long delays are slideshows and auto-reloads, those stay on the page
      if delay and tonumber(delay) <= 10 then
        address = address:gsub("^[\"']", ""):gsub("[\"']$", "")
        local target = address ~= "" and resolve(base, entities(address))
        if target and target ~= base then return target end
      end
    end
  end
end

local function navigate(target, action)
  -- RetroWEB result links are /?url=<site>: open the site itself. Its own search
  -- pages (DuckDuckGo inside, or with &snapshot/&part) stay on RetroWEB
  local params = target:match("^https?://retroweb%.bjrno%.com/%?(.+)$")
  local wrapped = params and not params:find("snapshot=") and not params:find("part=")
    and ("&" .. params):match("&url=([^&]+)")
  if wrapped then
    wrapped = wrapped:gsub("+", " "):gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)
    if wrapped:match("^https?://") and not wrapped:match("^https?://[%w.]*duckduckgo%.com") then target = wrapped end
  end
  -- DuckDuckGo links go through a redirect page: open the site itself
  local out = target:match("^https?://[%w.]*duckduckgo%.com/l/%?uddg=([^&]+)")
  if out then
    out = out:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)
    if out:match("^https?://") then target = out end
  end
  -- FrogFind opens results through its reader (read.php), which cuts out forms
  -- and input fields, so go to the original address instead
  local direct = target:match("^https?://[%w.]*frogfind%.com/+read%.php%?a=(.+)$")
  if direct then
    -- an encoded address ends at the first "&": search results add a tracking tail
    if not direct:match("^https?://") then
      direct = direct:match("^[^&]*"):gsub("+", " "):gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)
      if not direct:match("^https?://") then direct = "https://" .. direct end
    end
    target = direct
  end
  stopSound()
  edit, pending, note = nil, nil, nil
  F.panel = nil
  local here = { url, scroll }
  local hops = 0
  local function commit(final, html, image)
    local onward = html and not image and final ~= HOME and hops < 5 and F.refresh(html, final)
    -- still on a FrogFind reader page: its "Browsing URL" field holds the real address
    if html and not image and hops < 5 and final:match("^https?://[%w.]*frogfind%.com/+read%.php") then
      local site = html:match('name="a"%s+value="([^"]+)"')
      if site and site ~= "" then
        site = site:gsub("&amp;", "&")
        if not site:match("^https?://") then site = "https://" .. site end
        onward = site
      end
    end
    if onward then
      hops = hops + 1
      request(onward, commit)
      return
    end
    if action == "back" then fwd[#fwd + 1] = here
    elseif action == "fwd" then back[#back + 1] = here
    elseif action ~= "reload" then back[#back + 1] = here fwd = {} end
    local at = 0
    if action == "back" then at = table.remove(back)[2]
    elseif action == "fwd" then at = table.remove(fwd)[2]
    elseif action == "reload" then at = scroll end
    if action == "reload" then images = {} end
    show(html, final, image)
    fetch()
    url, sel = final, 0
    if not action then remember(final, title) end
    scroll = math.max(0, math.min(at, #lines - VIEW))
  end
  if target == HOME then commit(HOME, homePage())
  elseif target == "surf:history" then commit(target, F.sync.page())
  elseif not http then note = "HTTP is disabled on this computer"
  else request(target, commit) end
end

local function travel(list, action)
  local item = list[#list]
  if item then navigate(item[1], action) end
end

local function receive(body, kind, final, commit)
  local ext = final:match("^[^?]*%.(%a+)")
  ext = ext and ext:lower()
  if final:sub(1, #PROXY) == PROXY then
    ext = "png"
  elseif CONVERT[ext] then  -- a link straight to a photo
    request(converted(final), function(_, html, image) commit(final, html, image) end)
    return
  end
  if ext == "dfpwm" then
    local speaker = peripheral.find("speaker")
    if not (speaker and dfpwm) then note = "No speaker attached" return end
    audio = { speaker = speaker, data = body, pos = 1, decode = dfpwm.make_decoder() }
    note, state.status = "Playing... Stop to end", "playing"
    feed()
  elseif KIND[ext] then
    local good, img, why = pcall(picture, body, ext)
    if good and img then commit(final, nil, img)
    else note = "Cannot show picture: " .. tostring(good and why or img) end
  elseif kind == "" or kind:find("text") or kind:find("html") or kind:find("xml") or kind:find("json") then
    local cp1251 = (kind .. body:sub(1, 2000):lower()):find("windows%-1251") ~= nil
    -- addresses keep their own bytes: the text decoding would spoil Russian file names
    body = body:sub(1, 300000):gsub("([SsHh][RrEe][CcFf][%a%-]*%s*=%s*)([\"'])(.-)%2", function(name, q, v)
      if not v:find("[\128-\255]") then return nil end
      return name .. q .. v:gsub("[\128-\255]", function(c) return string.format("%%%02X", c:byte()) end) .. q
    end)
    body = decode(body, cp1251)
    if kind:find("text/plain") or kind:find("json") then
      body = "<p>" .. body:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub("\n", "<br>")
    end
    commit(final, body)
  else
    note = "Cannot show " .. kind
  end
end

local function onHttp(_, event, address, res, errRes)
  local held = _G.SURF_HELD and _G.SURF_HELD[address]
  if held then
    _G.SURF_HELD[address] = nil
    if event == "http_success" then res = held else errRes = held end
  end
  if F.flying[address] and not (pending and address == pending.url) then
    if event == "http_success" then pictureArrived(address, true, res)
    else pictureArrived(address, false, errRes) end
    return true
  end
  if F.sync.http(event, address, res, errRes) then return true end
  if not pending or address ~= pending.url then return false end
  local job = pending
  pending, note = nil, nil
  -- take the response handle wherever it arrived; the other value is the message
  local first, second = res, errRes
  res = type(first) == "table" and first.readAll and first
    or type(second) == "table" and second.readAll and second or nil
  if not res then
    note = "Error: " .. tostring(type(first) == "string" and first or second or "no response")
    return true
  end
  local head = {}
  for k, v in pairs(res.getResponseHeaders and res.getResponseHeaders() or {}) do head[k:lower()] = v end
  local code = res.getResponseCode and res.getResponseCode() or 200
  if code >= 300 and code < 400 and head.location then
    res.close()
    local target = resolve(address, head.location)
    if target and job.hops < 5 then request(target, job.action, job.hops + 1)
    else note = "Bad redirect" end
    return true
  end
  local body = res.readAll() or ""
  res.close()
  receive(body, (head["content-type"] or ""):lower(), address, job.action)
  return true
end

-- an error must not reach the system: it would unhook the window from the network
local function safeHttp(...)
  local ok, used = pcall(onHttp, ...)
  if ok then return used end
  pending = nil
  note = "Page error: " .. tostring(used)
  return true
end

local function query(s)
  return (s:gsub("[^A-Za-z0-9]", function(c)
    local b = c:byte()
    local n = b >= 192 and b + 848 or b == 168 and 0x401 or b == 184 and 0x451 or b
    if n < 128 then return string.format("%%%02X", n) end
    return string.format("%%%02X%%%02X", 192 + math.floor(n / 64), 128 + n % 64)
  end))
end

local function go(s)
  s = s:match("^%s*(.-)%s*$")
  if s == "" then return end
  if F.sync.command(s) then return end
  if s == "history" then navigate("surf:history") return end
  if not s:match("^https?://") then
    if s:match("^[%w.-]+%.%a%a+$") or s:match("^[%w.-]+%.%a%a+/%S*$") then
      s = "https://" .. s
    else
      s = SEARCH
    end
  end
  navigate(s)
end

local function bookmark()
  if url == HOME then return end
  -- pressing the button again removes the bookmark
  local removed = false
  for i = #marks, 1, -1 do
    if marks[i].url == url then table.remove(marks, i) removed = true end
  end
  if not removed then marks[#marks + 1] = { url = url, title = title or url } end
  local f = fs.open(STORE, "w")
  if not f then note = "Disk is full" return end
  f.write(textutils.serialize(marks))
  f.close()
  F.sync.changed()
  note = removed and "Bookmark removed" or "Bookmark added"
end

local function printPage()
  local printer = peripheral.find("printer")
  if not (printer and strings) then note = "No printer attached" return end
  local text = {}
  for _, l in ipairs(lines) do
    local row = ""
    for _, seg in ipairs(l) do
      if seg.plain then row = row .. seg.plain elseif not seg.img then row = row .. latin(seg[1]) end
    end
    text[#text + 1] = row
  end
  if not printer.newPage() then note = "Check paper and ink" return end
  local pw, ph = printer.getPageSize()
  local y = 1
  for _, row in ipairs(strings.wrap(table.concat(text, "\n"), pw)) do
    if y > ph then
      if not (printer.endPage() and printer.newPage()) then note = "Printer is full or empty" return end
      y = 1
    end
    printer.setCursorPos(1, y)
    printer.write(row)
    y = y + 1
  end
  printer.setPageTitle(title or "Surf")
  note = printer.endPage() and "Printed" or "Printer output is full"
end

local function suggestion()
  if not (completion and edit and not edit.secret and not edit.field and edit.text ~= "") then return "" end
  local words = {}
  for _, f in ipairs(FAVS) do words[#words + 1] = f[2] end
  for _, m in ipairs(marks) do words[#words + 1] = m.url end
  for _, t in ipairs(typed) do words[#words + 1] = t end
  return completion.choice(edit.text, words)[1] or ""
end

-- one picture over the whole screen; any click or key returns to the page
-- the best colours for one picture (median cut, then refined). Black and white stay
-- as they are for the background and the status line, the other 14 follow the picture
function F.palette(img)
  local bins, list = {}, {}
  for i = 1, img.w * img.h, math.max(1, math.floor(img.w * img.h / 40000)) do
    local v = img.pixels[i] or 16777215
    local r, g, b = math.floor(v / 65536), math.floor(v / 256) % 256, v % 256
    local key = math.floor(r / 8) * 1024 + math.floor(g / 8) * 32 + math.floor(b / 8)
    local e = bins[key]
    if not e then
      e = { 0, 0, 0, n = 0 }
      bins[key], list[#list + 1] = e, e
    end
    e[1], e[2], e[3], e.n = e[1] + r, e[2] + g, e[3] + b, e.n + 1
  end
  for _, e in ipairs(list) do e[1], e[2], e[3] = e[1] / e.n, e[2] / e.n, e[3] / e.n end
  pause()
  local weight = { 3, 6, 1 }
  local function measure(box)
    box.score, box.part = 0, 1
    for part = 1, 3 do
      local low, high, sum, square, n = 255, 0, 0, 0, 0
      for _, e in ipairs(box) do
        local v = e[part]
        low, high = math.min(low, v), math.max(high, v)
        sum, square, n = sum + v * e.n, square + v * v * e.n, n + e.n
      end
      local spread = (square - sum * sum / n) * weight[part]
      if high > low and spread > box.score then box.score, box.part = spread, part end
    end
    return box
  end
  local boxes = { measure(list) }
  while #boxes < 14 do
    local pick
    for i, box in ipairs(boxes) do
      if box.score > 0 and (not pick or box.score > boxes[pick].score) then pick = i end
    end
    if not pick then break end
    local box, part, total, seen = boxes[pick], boxes[pick].part, 0, 0
    table.sort(box, function(a, b) return a[part] < b[part] end)
    for _, e in ipairs(box) do total = total + e.n end
    local low, high = {}, {}
    for i, e in ipairs(box) do
      local to = (i == 1 or (i < #box and seen < total / 2)) and low or high
      to[#to + 1] = e
      seen = seen + e.n
    end
    boxes[pick] = measure(low)
    boxes[#boxes + 1] = measure(high)
  end
  local found = {}
  for i, box in ipairs(boxes) do
    local r, g, b, n = 0, 0, 0, 0
    for _, e in ipairs(box) do r, g, b, n = r + e[1] * e.n, g + e[2] * e.n, b + e[3] * e.n, n + e.n end
    found[i] = { r / n, g / n, b / n }
  end
  for _ = 1, 3 do
    pause()
    local sums = {}
    for _, e in ipairs(list) do
      local r, g, b = e[1], e[2], e[3]
      local best, at = 3 * r * r + 6 * g * g + b * b, 0  -- black
      local white = 3 * (r - 255) ^ 2 + 6 * (g - 255) ^ 2 + (b - 255) ^ 2
      if white < best then best, at = white, -1 end
      for i, c in ipairs(found) do
        local off = 3 * (r - c[1]) ^ 2 + 6 * (g - c[2]) ^ 2 + (b - c[3]) ^ 2
        if off < best then best, at = off, i end
      end
      if at > 0 then
        local s = sums[at] or { 0, 0, 0, 0 }
        s[1], s[2], s[3], s[4] = s[1] + r * e.n, s[2] + g * e.n, s[3] + b * e.n, s[4] + e.n
        sums[at] = s
      end
    end
    for i, s in pairs(sums) do found[i] = { s[1] / s[4], s[2] / s[4], s[3] / s[4] } end
  end
  local pal, used = { { colors.black, 0, 0, 0 }, { colors.white, 255, 255, 255 }, own = true }, 0
  for n = 0, 15 do
    local slot = 2 ^ n
    if slot ~= colors.black and slot ~= colors.white and used < #found then
      used = used + 1
      pal[#pal + 1] = { slot, found[used][1], found[used][2], found[used][3] }
    end
  end
  return pal
end

-- one frame of a picture as ready-to-blit rows that fill the screen
function F.frame(img, tw, th)
  local cols = tw
  if img.pixels then cols = math.max(1, math.min(tw, math.floor(th * 3 * img.w / img.h / 2))) end
  local out = {}
  local usual = PAL
  -- only true-colour pictures: NFP and NFT name the standard colours themselves
  if img.rgb and term.setPaletteColor then
    out.pal = F.palette(img)
    PAL = out.pal
  end
  local done, rows = pcall(cells, img, cols)
  PAL = usual
  if not done then error(rows, 0) end
  for y, row in ipairs(rows) do
    if y > th then break end
    local text, fg, bg = {}, {}, {}
    for x, seg in ipairs(row) do
      if x > tw then break end
      text[x], fg[x], bg[x] = seg[1], colors.toBlit(seg[3] or colors.black), colors.toBlit(seg[4] or colors.white)
    end
    out[y] = { table.concat(text), table.concat(fg), table.concat(bg) }
  end
  return out
end

-- one picture over the whole screen. A large copy is downloaded; the frames of a GIF
-- are asked for one by one and played. Space pauses, a click or another key closes.
local function viewPicture(view)
  local tw, th = term.getSize()
  local room = th - 1
  local frames, at, paused, timer, asked, note_ = {}, 1, false, nil, nil, "Loading..."
  local source = F.original(view.src)
  local ext = extension(source)
  local plain = ext == "nfp" or ext == "nft"
  local moving = not (plain or ext == "jpg" or ext == "jpeg" or ext == "png" or ext == "svg")
  local later = {}
  local before = {}  -- the screen's palette, put back on the way out
  if term.setPaletteColor then
    for n = 0, 15 do before[2 ^ n] = { term.getPaletteColor(2 ^ n) } end
  end
  local shown
  local function paint(pal)
    if pal == shown then return end
    shown = pal
    for slot, c in pairs(before) do term.setPaletteColor(slot, c[1], c[2], c[3]) end
    for _, p in ipairs(pal or {}) do term.setPaletteColor(p[1], p[2] / 255, p[3] / 255, p[4] / 255) end
  end

  local function draw()
    term.setBackgroundColor(colors.black)
    local rows = frames[at] or {}
    paint(rows.pal)
    local top = math.max(0, math.floor((room - #rows) / 2))
    for y = 1, room do
      term.setCursorPos(1, y)
      term.clearLine()
      local r = rows[y - top]
      if r then
        term.setCursorPos(math.floor((tw - #r[1]) / 2) + 1, y)
        term.blit(r[1], r[2], r[3])
      end
    end
    term.setCursorPos(1, th)
    term.setTextColor(colors.white)
    term.clearLine()
    local status = note_
    if not status then
      status = #frames > 1 and ("GIF " .. at .. "/" .. #frames .. (paused and " paused" or "") .. "  Space: pause") or "Click to close"
    end
    term.write(status:sub(1, tw))
    if #status > tw then
      term.setCursorPos(1, th - 1)
      term.write(status:sub(tw + 1, tw * 2))
    end
  end

  -- ways to get the picture, tried in turn. PNG, JPEG and GIF are first taken straight
  -- from the site (a GIF comes whole); the converter is for the rest and for failures
  local own = plain or ext == "png" or ext == "jpg" or ext == "jpeg" or ext == "gif" or not CONVERT[ext or ""]
  local ways = plain and { "file" } or own and { "file", "frames", "still" }
    or (moving and { "frames", "still", "file" } or { "still", "file" })
  local way, why = 1, {}

  local function ask(n)
    local address = source
    if ways[way] ~= "file" then
      local encoded = source:gsub("[^%w%-_%.~]", function(ch) return string.format("%%%02X", ch:byte()) end)
      address = PROXY .. encoded .. "&w=" .. math.min(400, tw * 2) .. "&h=" .. math.min(300, room * 3)
        .. "&fit=inside&we&output=png" .. (ways[way] == "frames" and "&page=" .. n or "")
    end
    asked = address
    http.request({ url = address, binary = true, headers = { ["User-Agent"] = "Mozilla/5.0 (compatible; Surf/1.0)",
      ["Accept"] = "image/png,image/jpeg,image/gif,*/*;q=0.5" } })
  end

  local function arrived(ok, res, message)
    asked = nil
    local body = res and res.readAll()
    local code = res and res.getResponseCode and res.getResponseCode()
    if res then res.close() end
    local good, img, problem = false, nil, nil
    local animated = ok and ways[way] == "file" and body and #body <= 1500000 and body:sub(1, 4) == "GIF8"
    if animated then  -- the whole animation comes in one file
      local all = {}
      pcall(F.gif, body, tw * 2, room * 3, function(frame)
        all[#all + 1] = F.frame(frame, tw, room)
      end, 24)
      if #all > 0 then
        frames, at, note_ = all, 1, nil
        if #all > 1 then timer = os.startTimer(0.15) end
        return draw()
      end
    end
    if ok and body and #body <= 1500000 then
      local kind = plain and ext or "png"
      good, img, problem = pcall(picture, body, kind)
      if not good then problem, img = img, nil end
    end
    if img then
      local frame = F.frame(img, tw, room)
      -- the first answer replaces the small copy that was shown while waiting
      if note_ then frames, note_ = { frame }, nil else frames[#frames + 1] = frame end
      if ways[way] == "frames" and #frames < 24 then ask(#frames) end
      if #frames == 2 then timer = os.startTimer(0.15) end
    elseif note_ then
      -- the converter explains itself in a short JSON text
      local reason = (not ok and body and body:match('"message"%s*:%s*"([^"]*)"'))
        or (not ok and ((code and "HTTP " .. code) or tostring(message)))
        or (body and #body > 1500000 and "file is too big") or tostring(problem or "empty answer")
      why[#why + 1] = (ways[way] == "file" and "site: " or "converter: ") .. reason
      if ways[way + 1] then
        way = way + 1
        ask(0)
        draw()
        return
      end
      -- every way failed: keep the small copy, if there is one, and say why
      note_ = (frames[1] and "Small copy only. " or "Cannot open: ") .. table.concat(why, "; ")
    end
    draw()
  end

  local fine, problem = pcall(function()
  if view.img then frames[1] = F.frame(view.img, tw, room) end
  draw()
  if http then ask(0) else note_ = "HTTP is disabled" draw() end

  while true do
    local e = { os.pullEventRaw() }
    local kind = e[1]
    if (kind == "http_success" or kind == "http_failure") and asked and e[2] == asked then
      local held = _G.SURF_HELD and _G.SURF_HELD[e[2]]
      if held then _G.SURF_HELD[e[2]] = nil end
      if kind == "http_success" then arrived(true, held or e[3]) else arrived(false, held or e[4], e[3]) end
    elseif kind == "timer" and timer and e[2] == timer then
      if not paused then at = at % #frames + 1 draw() end
      timer = os.startTimer(0.15)
    elseif kind == "key" and e[2] == keys.space then
      paused = not paused
      draw()
    elseif kind == "mouse_click" or kind == "key" or kind == "terminate" or kind == "term_resize" then
      if kind == "term_resize" then later[#later + 1] = e end
      break
    elseif kind ~= "mouse_up" and kind ~= "mouse_drag" and kind ~= "char" and kind ~= "key_up" then
      later[#later + 1] = e
    end
  end
  end)
  paint(nil)
  if not fine then error(problem, 0) end
  for _, ev in ipairs(later) do
    local handle = ev[1] == "http_success" and ev[3] or ev[1] == "http_failure" and ev[4]
    if type(handle) == "table" and handle.readAll then
      _G.SURF_HELD = _G.SURF_HELD or {}
      _G.SURF_HELD[ev[2]] = handle
    end
    os.queueEvent(table.unpack(ev))
  end
  screen.prev = {}  -- repaint everything
end

-- opens a link: pictures in the viewer, everything else as a page
function F.follow(n)
  local target = links[n]
  local ext = extension(target)
  if F.pics[n] then viewPicture(F.pics[n])
  elseif target:match("^https?://[^/]+/") and (CONVERT[ext] or KIND[ext]) then viewPicture({ src = target })
  else navigate(target) end
end

local function firstPicture()
  for y = scroll + 1, scroll + VIEW do
    for _, seg in ipairs(lines[y] or {}) do
      local view = seg.pic or seg[2] and F.pics[seg[2]]
      if view then return viewPicture(view) end
    end
  end
  note = "No picture on screen"
end

local function act(what)
  note = nil
  if what == "back" then travel(back, "back")
  elseif what == "fwd" then travel(fwd, "fwd")
  elseif what == "reload" then
    if pending or audio or F.loading() then
      pending = nil stopSound()
      if page then page.stopped = true end
      F.flush()  -- show what has already arrived
    elseif url ~= HOME then navigate(url, "reload") end
  elseif what == "home" then navigate(HOME)
  elseif what == "open" then edit = { label = "Address:", text = "" }
  elseif what == "search" then edit = nil navigate(SEARCH)
  elseif what == "mark" then bookmark()
  elseif what == "print" then printPage()
  elseif what == "view" then firstPicture()
  elseif what == "read" and url ~= HOME then
    reading = not reading
    state.reading = reading
    scroll, sel = 0, 0
    if page then layout() fetch() end
  elseif what == "lang" then
    russian = not russian
    if url == HOME then navigate(HOME, "reload") else navigate(url, "reload") end
  end
end

local function move(n)
  scroll = math.max(0, math.min(scroll + n, #lines - VIEW))
end

-- spinning 3D "S" (the Surf icon, extruded) and a Google-like start page
local ART = { "....KKKKKK..", "...KBB..BKY.", "..K.BK..KBYY", "..KBBK...YY.", "..KBBB..YY..", "..KKBB.YY...",
  "....K...BK..", "...Y...KBBK.", "..YY....BBK.", ".Y..KKKKBBK.", "YY.KBBBBBK..", "....KKKKKB.." }
local hits, logo = {}, nil

local function logoModel()
  local ink = { K = { colors.black, colors.gray }, B = { colors.blue, colors.lightBlue }, Y = { colors.yellow, colors.orange } }
  local model, u, t = {}, 1 / 12, 0.11
  local function quad(c, a, b, d, e)
    for _, p in ipairs({ { a, b, d }, { a, d, e } }) do
      model[#model + 1] = { x1 = p[1][1], y1 = p[1][2], z1 = p[1][3], x2 = p[2][1], y2 = p[2][2], z2 = p[2][3],
        x3 = p[3][1], y3 = p[3][2], z3 = p[3][3], c = c, forceRender = true }
    end
  end
  local function filled(r, k) local ch = ART[r] and ART[r]:sub(k, k) or "" return ink[ch] end
  for r = 1, 12 do
    for k = 1, 12 do
      local col = filled(r, k)
      if col then
        local l, rt = (k - 7) * u, (k - 6) * u
        local top, bot = (7 - r) * u, (6 - r) * u
        for _, x in ipairs({ -t, t }) do quad(col[1], { x, bot, l }, { x, bot, rt }, { x, top, rt }, { x, top, l }) end
        if not filled(r - 1, k) then quad(col[2], { -t, top, l }, { -t, top, rt }, { t, top, rt }, { t, top, l }) end
        if not filled(r + 1, k) then quad(col[2], { -t, bot, l }, { -t, bot, rt }, { t, bot, rt }, { t, bot, l }) end
        if not filled(r, k - 1) then quad(col[2], { -t, bot, l }, { -t, top, l }, { t, top, l }, { t, bot, l }) end
        if not filled(r, k + 1) then quad(col[2], { -t, bot, rt }, { -t, top, rt }, { t, top, rt }, { t, bot, rt }) end
      end
    end
  end
  return model
end

-- Pine3D draws into a terminal window; here the window only records the rows for the SlimeOS canvas
local function newLogo(w, h)
  local rows, y = {}, 1
  local real = term.current()
  local capture = {
    setCursorPos = function(_, row) y = row end,
    blit = function(text, fg, bg) rows[y] = { text, fg, bg } end,
    setVisible = function() end, reposition = function() end,
    getPaletteColor = real.getPaletteColor or term.nativePaletteColor,
  }
  local pine = loadPine3D({ create = function() return capture end },
    { current = function() return real end, getSize = function() return w, h end })
  local frame = pine.newFrame(1, 1, w, h)
  frame:setBackgroundColor(colors.white)
  frame:setFoV(50)
  frame:setCamera(-2.65, 0, 0, 0, 0, 0)
  local object = frame:newObject(logoModel(), 0, 0, 0)
  return { w = w, h = h, draw = function(c, left, top, angle)
    object:setRot(0, angle, 0)
    frame:drawObjects({ object })
    frame:drawBuffer()
    for row = 1, h do
      local r = rows[row]
      if r then
        for i = 1, #r[1] do
          c:text(left + i - 1, top + row - 1, r[1]:sub(i, i),
            2 ^ tonumber(r[2]:sub(i, i), 16), 2 ^ tonumber(r[3]:sub(i, i), 16))
        end
      end
    end
  end }
end

local barHits = {}
-- back, forward, reload/stop, home, bookmark, then the address field
local function drawBar(c, w)
  barHits = {}
  local gray, white, black = colors.lightGray, colors.white, colors.black
  c:fill(1, 1, w, 1, " ", black, gray)
  local bw, x = w >= 36 and 3 or 2, 1
  local marked = false
  for _, m in ipairs(marks) do if m.url == url then marked = true end end
  local busy = pending or audio or F.loading()
  for _, b in ipairs({
    { "\27", "back", #back > 0 }, { "\26", "fwd", #fwd > 0 },
    { busy and "X" or "R", "reload", busy or url ~= HOME },
    { "H", "home", url ~= HOME }, { "*", "mark", url ~= HOME }, { "\22", "read", url ~= HOME },
  }) do
    local bg = (b[2] == "mark" and marked or b[2] == "read" and reading and url ~= HOME) and colors.yellow or gray
    c:text(x, 1, (" " .. b[1] .. " "):sub(1, bw), b[3] and black or colors.gray, bg)
    barHits[#barHits + 1] = { x, x + bw - 1, b[2] }
    x = x + bw
  end
  x = x + 1
  local room = math.max(1, w - x + 1)
  c:fill(x, 1, room, 1, " ", black, white)
  if edit and not edit.field and not (url == HOME and edit.label == "Search:") then
    local prefix = edit.label == "Search:" and "? " or ""
    if edit.field then prefix = edit.label .. " " end
    local typedText = (edit.secret or edit.field and edit.field.kind == "password") and string.rep("*", #edit.text) or edit.text
    local shown = (prefix .. typedText .. F.caret):sub(-room)
    c:text(x, 1, shown, edit.all and white or black, edit.all and colors.blue or white)
    c:text(x + #shown, 1, suggestion():sub(1, math.max(0, room - #shown)), colors.gray, white)
  else
    local value = note or sel > 0 and links[sel] or (url ~= HOME and url) or ""
    if value == "" then c:text(x, 1, ("Address"):sub(1, room), colors.gray, white)
    else c:text(x, 1, value:sub(1, room), note and colors.blue or black, white) end
  end
end

-- the sync screen, opened by the button on the home page
function F.openSync()
  F.panel, edit, note, F.sure = true, nil, nil, false
  F.token = { label = "Token:", text = "", secret = true }
end

function F.connect()
  local t = F.token.text:gsub("%s", "")
  t = t:gsub("^cloud", "")
  if t == "" then edit, F.hint = F.token, "empty" return end
  if not t:match("^[%w_]+$") then F.hint = "bad" return end
  edit, F.hint, F.token.text = nil, nil, ""
  F.sync.command("cloud " .. t)
end

function F.drawSync(c, w, h)
  local ru = native()
  local function say(en, r) return ru and r or en end
  local white, black, gray, light = colors.white, colors.black, colors.gray, colors.lightGray
  local bw = math.min(44, w - 2)
  local bx = math.floor((w - bw) / 2) + 1
  c:fill(1, 1, w, h, " ", black, white)
  local function line(y, text, fg, bg)
    if y <= h then c:text(bx, y, text:sub(1, bw), fg or black, bg or white) end
  end
  local function band(y, text, bg)
    c:fill(1, y, w, 1, " ", white, bg)
    c:text(math.max(1, math.floor((w - #text) / 2) + 1), y, text:sub(1, w), white, bg)
  end
  local function button(x, y, text, bg, action)
    if y > h then return x end
    local label = " " .. text .. " "
    c:text(x, y, label, white, bg)
    hits[#hits + 1] = { x, x + #label - 1, y, action }
    return x + #label + 1
  end
  local function back() F.panel, edit, F.hint = nil, nil, nil end

  local what, why, nm, nh, ago = F.sync.info()
  band(2, say("Surf Sync", "\209\232\237\245\240\238\237\232\231\224\246\232\255 Surf"), colors.blue)
  local y = h >= 14 and 4 or 3
  if what == "off" then
    if h >= 14 then
      line(y, say("Bookmarks and history on any computer", "\199\224\234\235\224\228\234\232 \232 \232\241\242\238\240\232\255 \226\229\231\228\229 \241 \226\224\236\232"), gray)
      y = y + 2
    end
    local tiny = bw < 38
    line(y, tiny and "1. GitHub > Tokens" or "1. github.com/settings/tokens", colors.blue)
    line(y + 1, tiny and say("2. Classic token: gist", "2. Classic-\242\238\234\229\237: gist") or say("2. New classic token, tick only: gist", "2. \205\238\226\251\233 classic-\242\238\234\229\237: \242\238\235\252\234\238 gist"))
    line(y + 2, tiny and say("3. Paste: Ctrl+V, Enter", "3. Ctrl+V, \231\224\242\229\236 Enter") or say("3. Click the box, Ctrl+V, Enter", "3. \217\184\235\234\237\232\242\229 \239\238\235\229, Ctrl+V, Enter"))
    y = y + (h >= 13 and 4 or 3)
    local typing = edit == F.token
    local shown = string.rep("*", #F.token.text) .. (typing and F.caret or "")
    local empty = shown == ""
    if empty then shown = bw < 34 and say("Token...", "\210\238\234\229\237...") or say("Click here to paste the token", "\217\184\235\234\237\232\242\229 \232 \226\241\242\224\226\252\242\229 \242\238\234\229\237") end
    local bg = typing and colors.lightBlue or light
    if y <= h then
      c:fill(bx, y, bw, 1, " ", black, bg)
      c:text(bx + 1, y, shown:sub(empty and 1 or -(bw - 2)):sub(1, bw - 2), empty and gray or black, bg)
      hits[#hits + 1] = { bx, bx + bw - 1, y, function() edit, F.hint = F.token, nil end }
    end
    y = y + (h >= 15 and 2 or 1)
    local x = button(bx, y, say("Connect", "\207\238\228\234\235\254\247\232\242\252"), colors.green, F.connect)
    button(x, y, say("Back", "\205\224\231\224\228"), gray, back)
    if F.hint then
      line(y + 1, F.hint == "empty" and say("Paste the token first", "\209\237\224\247\224\235\224 \226\241\242\224\226\252\242\229 \242\238\234\229\237")
        or say("That is not a token, paste it again", "\221\242\238 \237\229 \242\238\234\229\237, \226\241\242\224\226\252\242\229 \231\224\237\238\226\238"), colors.red)
    elseif h >= 16 then
      line(y + 2, say("The token is saved here unencrypted", "\210\238\234\229\237 \245\240\224\237\232\242\241\255 \231\228\229\241\252 \225\229\231 \248\232\244\240\238\226\224\237\232\255"), gray)
    end
    return
  end

  if what == "ok" then
    band(y, say("\7 Connected", "\7 \207\238\228\234\235\254\247\229\237\238"), colors.green)
  elseif what == "busy" then
    band(y, say("Connecting", "\209\238\229\228\232\237\255\254\241\252") .. string.rep(".", math.floor(os.clock() * 3) % 4), colors.orange)
  else
    band(y, say("Could not sync", "\205\229 \239\238\235\243\247\232\235\238\241\252"), colors.red)
  end
  y = y + 2
  if what == "error" then
    local reason = why == "token" and say("GitHub rejected the token", "GitHub \237\229 \239\240\232\237\255\235 \242\238\234\229\237")
      or why == "data" and say("GitHub sent a strange answer", "\209\242\240\224\237\237\251\233 \238\242\226\229\242 \238\242 GitHub")
      or why == "net" and say("No answer, check the network", "\205\229\242 \238\242\226\229\242\224, \239\240\238\226\229\240\252\242\229 \241\229\242\252")
      or say("GitHub error ", "\206\248\232\225\234\224 GitHub ") .. why
    line(y, reason)
    line(y + 1, why == "token" and say("Disconnect and paste a new one", "\206\242\234\235\254\247\232\242\229 \232 \226\241\242\224\226\252\242\229 \237\238\226\251\233") or say("Try again a bit later", "\207\238\239\240\238\225\243\233\242\229 \247\243\242\252 \239\238\231\230\229"), gray)
  else
    line(y, say("Bookmarks: ", "\199\224\234\235\224\228\238\234: ") .. nm)
    line(y + 1, say("Pages in history: ", "\209\242\240\224\237\232\246 \226 \232\241\242\238\240\232\232: ") .. nh)
    if ago then
      line(y + 2, say("Last sync: ", "\206\225\237\238\226\235\229\237\238: ") .. (ago < 60 and say("just now", "\242\238\235\252\234\238 \247\242\238")
        or math.floor(ago / 60) .. say(" min ago", " \236\232\237 \237\224\231\224\228")), gray)
    end
  end
  y = y + (h >= 13 and 4 or 3)
  local x = button(bx, y, say("Sync now", "\206\225\237\238\226\232\242\252"), colors.blue, function() F.sync.now() end)
  button(x, y, say("History", "\200\241\242\238\240\232\255"), colors.purple, function() F.panel = nil navigate("surf:history") end)
  y = y + (h >= 13 and 2 or 1)
  x = button(bx, y, F.sure and say("Sure? Click again", "\210\238\247\237\238? \197\249\184 \240\224\231") or say("Disconnect", "\206\242\234\235\254\247\232\242\252"), colors.red, function()
    if F.sure then F.sync.command("cloud off") F.token.text, F.sure = "", false else F.sure = true end
  end)
  button(x, y, say("Back", "\205\224\231\224\228"), gray, back)
end

local function drawHome(c, w, h)
  hits = {}
  if F.panel then
    F.drawSync(c, w, h)
    drawBar(c, w)
    if not state.timer or os.clock() - state.armed > 1 then
      state.timer, state.armed = os.startTimer(0.1), os.clock()
    end
    return
  end
  c:fill(1, 1, w, h, " ", colors.black, colors.white)
  local ru = native()
  -- the logo frame keeps one shape, so the model fits it at any window size
  local fh = math.max(7, math.min(9, h - 8))
  local fw = math.min(w, math.floor(fh * 20 / 7 + 0.5))
  if not logo or logo.w ~= fw or logo.h ~= fh then logo = newLogo(fw, fh) end
  c.raw = true
  logo.draw(c, math.floor((w - fw) / 2) + 1, 2, os.clock() * 1.6 % (2 * math.pi))

  -- search bar
  local bw = math.min(40, w - 4)
  local bx, by = math.floor((w - bw) / 2) + 1, fh + 2
  local label = ru and " \207\238\232\241\234 " or " Search "
  local cloud = F.sync.info()
  local mark = ru and " \209\232\237\245\240\238\237\232\231\224\246\232\255 " or " Sync "
  local sx = bx + math.floor((bw - #label - #mark - 1) / 2)
  local mx = sx + #label + 1
  c:text(mx, by, mark, colors.white, cloud == "ok" and colors.green or cloud == "error" and colors.red or colors.purple)
  hits[#hits + 1] = { mx, mx + #mark - 1, by, F.openSync }
  c:text(sx, by, label, colors.white, colors.blue)
  hits[#hits + 1] = { sx, sx + #label - 1, by, function() edit = nil navigate(SEARCH) end }

  -- bookmark tiles and recent pages
  local y = by + 2
  local function heading(text)
    c:text(bx, y, text:sub(1, bw), colors.gray, colors.white)
    y = y + 1
  end
  local function tile(x, row, width, height, m, bg)
    local name = (m.title or m.url):sub(1, width - 2)
    c:fill(x, row, width, height, " ", colors.white, bg)
    c:text(x + math.floor((width - #name) / 2), row, name, colors.white, bg)
    for r = row, row + height - 1 do
      hits[#hits + 1] = { x, x + width - 1, r, function() edit = nil navigate(m.url) end }
    end
  end
  if #marks > 0 and y + 1 < h then
    heading(ru and "\199\224\234\235\224\228\234\232" or "Bookmarks")
    local per = bw >= 36 and 3 or 2
    local width = math.floor((bw - per + 1) / per)
    local tones = { colors.blue, colors.green, colors.purple, colors.red, colors.brown, colors.cyan }
    for i, m in ipairs(marks) do
      local col, row = (i - 1) % per, y + math.floor((i - 1) / per) * 2
      if i > per * 2 or row >= h then break end
      tile(bx + col * (width + 1), row, width, 1, m, tones[(i - 1) % #tones + 1])
    end
    y = y + math.min(2, math.ceil(#marks / per)) * 2 - 1
  end
  if #recent > 0 and y < h then
    heading(ru and "\205\229\228\224\226\237\232\229" or "Recent")
    for i, m in ipairs(recent) do
      if i > 2 or y > h then break end
      c:text(bx, y, ("\7 " .. (m.title or m.url)):sub(1, bw), colors.blue, colors.white)
      hits[#hits + 1] = { bx, bx + bw - 1, y, function() edit = nil navigate(m.url) end }
      y = y + 1
    end
  end
  if #marks == 0 and #recent == 0 and y < h then
    heading(ru and "\206\242\234\240\238\233\242\229 \241\224\233\242 \232 \237\224\230\236\232\242\229 *" or "Open a site and press * to keep it")
  end
  c.raw = false
  drawBar(c, w)
  -- keep spinning
  if not state.timer or os.clock() - state.armed > 1 then
    state.timer, state.armed = os.startTimer(0.1), os.clock()
  end
end

-- the selected columns of a page row, or nil
function F.span(n)
  local s = state.msel
  if not s then return end
  local a, b = s[1], s[2]
  if a.row > b.row or (a.row == b.row and a.col > b.col) then a, b = b, a end
  if n < a.row or n > b.row then return end
  return n == a.row and a.col or 1, n == b.row and b.col or 1000
end

-- the parts of row n that fall inside the selection
function F.picked(n, each)
  local from, to = F.span(n)
  if not from then return end
  local at = 0
  for _, seg in ipairs(lines[n] or {}) do
    local a, b = math.max(from - at, 1), math.min(to - at, #seg[1])
    if a <= b then each(seg, at + a, a, b) end
    at = at + #seg[1]
  end
end

function F.selected()
  if not state.msel then return end
  local out = {}
  for n = 1, #lines do
    if F.span(n) then
      local parts, picture = {}, false
      F.picked(n, function(seg, _, a, b)
        if seg.plain then parts[#parts + 1] = seg.plain
        elseif seg.img or seg.font then picture = true
        else parts[#parts + 1] = latin(seg[1]:sub(a, b)) end
      end)
      local row = table.concat(parts):gsub("%s+$", "")
      if row ~= "" or not picture then out[#out + 1] = row end
    end
  end
  local text = table.concat(out, "\n")
  if text ~= "" then return text end
end

local function onDraw(_, c)
  local w, h = c:width(), c:height()
  -- the system blink timer redraws the window while something is being typed
  state.typing = edit ~= nil
  F.caret = state.caretOn == false and " " or "|"
  if w - 1 ~= CW then
    CW = w - 1
    if page then layout() fetch() end
  end
  VIEW = math.max(1, h - 1)
  move(0)
  applyTheme(url ~= HOME and surfWin ~= nil and wm.getFocused() == surfWin)
  if url == HOME then return drawHome(c, w, h) end
  local gray, white, black = colors.lightGray, colors.white, colors.black
  drawBar(c, w)
  c:fill(1, 2, w, VIEW, " ", black, paper or white)
  c.raw = true
  c.raw = true
  for y = 1, VIEW do
    local at = 1
    for _, seg in ipairs(lines[y + scroll] or {}) do
      local on = seg[2] and seg[2] == sel
      if at <= CW then
        local fg, bg = on and white or seg[3] or seg[2] and colors.blue or black, on and colors.blue or seg[4] or paper or white
        if on and seg.font then
          fg, bg = seg[3] == white and colors.blue or white, seg[4] == white and colors.blue or white
        end
        local shown, control = seg[1], seg[2] and F.controls[seg[2]]
        if edit and edit.field and control and control.n == edit.field.n and not seg.img then
          local typed = edit.field.kind == "password" and string.rep("*", #edit.text) or edit.text
          shown = (typed:gsub("%s", " ") .. F.caret):sub(-#seg[1])
          shown = shown .. string.rep(" ", #seg[1] - #shown)
          fg, bg = edit.all and black or white, edit.all and colors.lightBlue or colors.blue
        end
        c:text(at, 1 + y, shown:sub(1, CW - at + 1), fg, bg)
      end
      at = at + #seg[1]
    end
  end
  for y = 1, VIEW do
    F.picked(y + scroll, function(seg, col, a, b)
      if (seg.font or not seg.img) and col <= CW then
        c:text(col, 1 + y, seg[1]:sub(a, math.min(b, a + CW - col)), white, colors.blue)
      end
    end)
  end
  c.raw = false
  c.raw = false
  c:fill(w, 2, 1, VIEW, "\127", colors.gray, white)
  c:text(w, 2, "\30", black, gray)
  c:text(w, 1 + VIEW, "\31", black, gray)
  local max = math.max(0, #lines - VIEW)
  if max > 0 and VIEW > 2 then
    c:text(w, 3 + math.floor(scroll / max * (VIEW - 3) + 0.5), " ", black, colors.blue)
  end
end

function F.submit(form, button)
  if not form or not form.action then note = "This button needs JavaScript" return end
  local parts = {}
  for _, c in ipairs(form.fields) do
    local kind, value = c.kind, c.value
    if kind == "submit" or kind == "button" or kind == "reset" or kind == "image" then
      if c ~= button then value = nil end
    elseif kind == "checkbox" or kind == "radio" then value = value and c.on or nil
    elseif kind == "select" then value = c.options[value] and c.options[value].value
    end
    if c.name and c.name ~= "" and value then parts[#parts + 1] = query(c.name) .. "=" .. query(value) end
  end
  local data, target = table.concat(parts, "&"), form.action:gsub("#.*", "")
  if form.post then F.body = data
  else target = target:gsub("%?.*", "") .. "?" .. data end
  -- RetroWEB turns Russian into "?????", so such searches go to FrogFind
  local russianQuery = target:match("^https?://retroweb%.bjrno%.com") and data:match("=([^&]*%%D[01]%%[^&]*)")
  if russianQuery then
    F.body = nil
    target = "http://frogfind.com/?q=" .. russianQuery
  end
  navigate(target)
end

-- a click or Enter on a field or button
function F.activate(id)
  local c = F.controls[id]
  local kind = c.kind
  sel = id
  if kind == "submit" or kind == "image" then F.submit(c.form, c) return end
  if kind == "button" then note = "This button needs JavaScript" return end
  if kind == "reset" then F.values = {}
  elseif kind == "checkbox" then F.values[c.n] = not c.value
  elseif kind == "radio" then
    for _, other in ipairs(c.form and c.form.fields or {}) do
      if other.kind == "radio" and other.name == c.name then F.values[other.n] = false end
    end
    F.values[c.n] = true
  elseif kind == "select" then
    if #c.options > 0 then F.values[c.n] = c.value % #c.options + 1 end
  else
    edit = { label = (c.name or "Text") .. ":", text = c.value, field = c }
    return
  end
  layout()
end

-- keeps what was typed into a field
function F.commit()
  if edit and edit.field then
    F.values[edit.field.n] = edit.text
    edit = nil
    layout()
    return true
  end
end

local function onClick(_, x, y)
  local w = CW + 1
  state.pageAll, state.msel = nil, nil
  F.commit()
  if y == 1 then
    for _, hit in ipairs(barHits) do
      if x >= hit[1] and x <= hit[2] then
        local busy = pending or audio or F.loading()
        edit = nil
        if hit[3] ~= "reload" or busy or url ~= HOME then act(hit[3]) end
        return
      end
    end
    if not edit then act("open") end
    return
  end
  if url == HOME then
    for _, hit in ipairs(hits) do
      if x >= hit[1] and x <= hit[2] and y == hit[3] then hit[4]() break end
    end
    return
  end
  edit = nil
  if y <= 1 + VIEW then
    local row = y - 1
    if x == w then
      if row == 1 then move(-1) elseif row == VIEW then move(1)
      else move(row <= VIEW / 2 and -VIEW or VIEW) end
      return
    end
    local at = 0
    for _, seg in ipairs(lines[row + scroll] or {}) do
      if x > at and x <= at + #seg[1] then
        if seg[2] then
          if F.controls[seg[2]] then F.activate(seg[2])
          elseif F.cmds[seg[2]] then sel = seg[2] F.run(F.cmds[seg[2]])
          else F.follow(seg[2]) end
          return
        end
        if seg.pic then viewPicture(seg.pic) return end
      end
      at = at + #seg[1]
    end
    -- plain text or empty space: a drag from here selects
    state.mark = { row = row + scroll, col = x }
    wm.textSelect = surfWin
  end
end

local HOT = { g = "open", s = "search", h = "home", f = "fwd", r = "reload", b = "mark", p = "print", t = "lang", v = "view", m = "read" }

local function onChar(_, ch)
  if url == HOME and not edit then return true end
  state.pageAll = nil
  F.replace()
  if edit then edit.text = edit.text .. ch
  elseif HOT[ch:lower()] then act(HOT[ch:lower()]) end
  return true
end

local function onKey(_, key)
  if edit then
    if key == keys.backspace then
      if edit.all then F.replace() else edit.text = edit.text:sub(1, -2) end
    elseif key == keys.tab then
      if edit.field then F.commit() else edit.text = edit.text .. suggestion() end
    elseif key == keys.enter and edit.field then
      local form, fields = edit.field.form, 0
      for _, c in ipairs(form and form.fields or {}) do
        if c.kind ~= "hidden" and c.kind ~= "submit" and c.kind ~= "checkbox" and c.kind ~= "radio" then fields = fields + 1 end
      end
      local n = edit.field.n
      F.commit()
      -- like a browser search box: one field, Enter sends it
      if fields == 1 then
        for _, c in ipairs(F.controls[sel] and F.controls[sel].form and F.controls[sel].form.fields or {}) do
          if c.n == n then F.submit(c.form) break end
        end
      end
    elseif key == keys.enter then
      if edit.secret then F.connect() return true end
      local text, search = edit.text, edit.label == "Search:"
      edit = nil
      if text ~= "" then
        typed[#typed + 1] = text
        if search then
          navigate(SEARCH)
        else go(text) end
      end
    else return false end
    return true
  end
  if key == keys.up then move(-1)
  elseif key == keys.down then move(1)
  elseif key == keys.pageUp then move(-VIEW)
  elseif key == keys.pageDown then move(VIEW)
  elseif key == keys.backspace and F.panel and url == HOME then F.panel = nil
  elseif key == keys.backspace then act("back")
  elseif key == keys.tab and #links > 0 then
    sel = sel % #links + 1
    for n, l in ipairs(lines) do
      for _, seg in ipairs(l) do
        if seg[2] == sel and (n <= scroll or n > scroll + VIEW) then scroll = 0 move(n - 2) end
      end
    end
  elseif key == keys.enter and F.controls[sel] then F.activate(sel)
  elseif key == keys.enter and F.cmds[sel] then F.run(F.cmds[sel])
  elseif key == keys.enter and links[sel] then F.follow(sel)
  else return false end
  return true
end

state.menuAction = function(what) edit = nil act(what) end

-- Ctrl shortcuts. Ctrl+V itself arrives as a "paste" event
state.shortcut = function(key, copy)
  if key == keys.a then
    if edit then edit.all = true
    else state.msel, state.pageAll, note = nil, true, "Page selected, Ctrl+C copies it" end
  elseif key == keys.c or key == keys.x then
    local text
    if edit then
      if not (edit.secret or edit.field and edit.field.kind == "password") then text = edit.text end
    elseif state.msel then text = F.selected()
    elseif state.pageAll then
      local out = {}
      for _, row in ipairs(lines) do
        local parts = {}
        for _, seg in ipairs(row) do if not seg.img then parts[#parts + 1] = seg[1] end end
        out[#out + 1] = table.concat(parts)
      end
      text = table.concat(out, "\n")
    elseif url ~= HOME then text = sel > 0 and not F.controls[sel] and links[sel] or url
    end
    if text and text ~= "" then
      copy(text)
      if key == keys.x and edit then edit.text, edit.all = "", nil end
      if not edit then state.pageAll, note = nil, "Copied" end
    end
  elseif key == keys.l then
    edit = { label = "Address:", text = url ~= HOME and url or "", all = true }
  elseif key == keys.d then bookmark()
  elseif key == keys.r then act("reload")
  elseif key == keys.backspace and edit then
    edit.text, edit.all = edit.all and "" or (edit.text:gsub("[^%s/%.]*[%s/%.]*$", "")), nil
  elseif key ~= keys.v then return false
  end
  return true
end

-- typing over a selection replaces it
function F.replace()
  if edit and edit.all then edit.text, edit.all = "", nil end
end
-- Copy, Cut, Paste and Select All from the system's Edit menu
state.clip = function(what, clip)
  local function copy(t) clip.setClipboardText(t) end
  if what == "copy" then state.shortcut(keys.c, copy)
  elseif what == "cut" then state.shortcut(keys.x, copy)
  elseif what == "selectall" then state.shortcut(keys.a, copy)
  elseif what == "paste" then
    local t = clip.getClipboardText()
    if t then F.paste(t) end
  end
end

function F.paste(text)
  if not edit then edit = F.panel and F.token or { label = "Address:", text = "" } end
  F.replace()
  edit.text = edit.text .. (text:gsub("[\r\n]", ""))
end

state.can = function() return #back > 0, #fwd > 0, (pending or audio) ~= nil or F.loading() end

return function()
  if wm.focus("surf") then return end
  local w, h = screen.w, math.max(10, screen.h - 1)
  show(homePage(), HOME)
  local win = wm.createWindow({ kind = "surf", title = "Surf", x = 1, y = 2,
    w = w, h = h, minW = 26, minH = 10, state = state,
    onDraw = onDraw, onClick = onClick, onKey = onKey, onChar = onChar,
    onPaste = function(_, text) F.paste(text) end,
    onDrag = function(_, x, y)
      if not state.mark or url == HOME then return end
      if y < 2 then move(-1) elseif y > 1 + VIEW then move(1) end
      local row = math.max(1, math.min(y - 1, VIEW)) + scroll
      state.msel = { state.mark, { row = row, col = math.max(1, math.min(x, CW)) } }
    end,
    onScroll = function(_, dir) if url ~= HOME then move(dir * 3) end end,
    onTimer = function() state.timer = nil return F.flush() or url == HOME end,
    onAudioEmpty = function() feed() return true end,
    onClose = function() applyTheme(false) stopSound() end })
  surfWin = win
  win.onHttp = safeHttp
end
