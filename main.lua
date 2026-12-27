local gap = 300
local startTime = 19
local legTime = 18
local carX = 0
local speed = 0
local distance = 0
local curve = 0
local offRoad = false

local ahead = 0
local steer = 0
local skyX = 0
local state = "racing"
local timeLeft = startTime
local raceTime = 0
local score = 0
local checkpoint = 1
local best
local background
local grass, grassRow

function love.load()
  background = love.graphics.newImage("mountains.png")
  background:setFilter("nearest", "nearest")

  grass = love.graphics.newImage("grass.png")
  grass:setFilter("nearest", "nearest")
  grassRow = love.graphics.newQuad(0, 0, grass:getWidth(), 1, grass:getWidth(), grass:getHeight())

    if love.filesystem.getInfo("best.txt") then
    best = tonumber(love.filesystem.read("best.txt"))
  end
end

local track = {
  {80, 0},
  {50, 0.6},
  {30, 0},
  {40, -1.2},
  {30, 1},
  {90, 0},
  {80, -0.5},
  {30, 0},
  {35, 1.2}, {35, -1.2},
  {60, 0},
  {50, 1},
  {20, 0.5},
}

local trackLength = 0
for _, part in ipairs(track) do
  trackLength = trackLength + part[1]
end

function getCurve(d)
  d = (d / 3) % trackLength

  for _, part in ipairs(track) do
    local length, bend = part[1], part[2]
    if d < length then
      local t = d / length
      return bend * math.min(1, t * 4, (1 - t) * 4)
    end
    d = d - length
  end

  return 0
end

function drawRidge(w, horizon, heights, r, g, b)
  local step = w / (#heights - 1)

  for i = 1, #heights - 1 do
    local x = (i - 1) * step

    if i % 2 == 0 then
      love.graphics.setColor(r, g, b)
    else
      love.graphics.setColor(r * 0.8, g * 0.8, b * 0.8)
    end

    love.graphics.polygon("fill",
      x, horizon,
      x, horizon - heights[i],
      x + step, horizon - heights[i + 1],
      x + step, horizon)
  end
end

function drawMountains(w, horizon)
  drawRidge(w, horizon, {60, 110, 80, 150, 90, 130, 70, 120, 60}, 0.45, 0.5, 0.65)
  drawRidge(w, horizon, {50, 30, 45, 15, 10, 20, 12, 40, 35, 55, 45}, 0.15, 0.4, 0.2)
end

function drawRoad(w, h, horizon)
  local roadHeight = h - horizon

  for i = 0, roadHeight, 4 do
    local p = i / roadHeight
    local y = horizon + i
    local roadW = w * 0.05 + w * 0.75 * p
    local bend = ahead * (1 - p) ^ 2 * w * 0.3
    local x = w / 2 - roadW / 2 + bend - carX * p

    local depth2 = 1 / (p + 0.1)
    if math.floor((depth2 * 3 + distance) / 4) % 2 == 0 then
      love.graphics.setColor(0.32, 0.68, 0.32)
    else
      love.graphics.setColor(0.34, 0.70, 0.32)
    end
    love.graphics.rectangle("fill", 0, y, w, 4)

    --asphalltt
    love.graphics.setColor(0.35, 0.35, 0.3)
    love.graphics.rectangle("fill", x, y, roadW, 4)

    -- red n white edges
    local depth = 1 / (p + 0.1)
     if math.floor(depth * 3 + distance) % 2 == 0 then
      love.graphics.setColor(0.35, 0.25, 0.15)
    else
      love.graphics.setColor(0.55, 0.45, 0.3)
    end
    local edge = 2 + 18 * p
    love.graphics.rectangle("fill", x, y, edge, 4)
    love.graphics.rectangle("fill", x + roadW - edge, y, edge, 4)
  end
end

function love.update(dt)
  if state ~= "racing" then
    return end
  if love.keyboard.isDown("up", "w") then
    speed = speed + 10 * dt
  elseif love.keyboard.isDown("down", "s") then
    speed = speed - 25 * dt
  else
    speed = speed - 8 * dt
  end
  if offRoad and speed > 5 then
    speed = speed - 20 * dt
  end
  speed = math.max(0, math.min(20, speed))
  distance = distance + speed * dt

  curve = getCurve(distance)
  ahead = getCurve(distance + 30)
  skyX = skyX - curve * speed * 3 * dt

  local input = 0
  if love.keyboard.isDown("left", "a") then input = input - 1 end
  if love.keyboard.isDown("right", "d") then input = input + 1 end
  steer = steer + (input - steer) * math.min(1, 8 * dt)

  local grip = math.min(1, speed / 8)
  carX = carX + steer * 350 * grip * dt
  carX = carX - curve * speed * speed * 0.5 * dt

  local w = love.graphics.getWidth()
  carX = math.max(-w * 0.45, math.min(w * 0.45, carX))
  offRoad = math.abs(carX) > w * 0.4 - 90
  updateRace(dt)
end

function face(r, g, b, points, horizon)
  local camHeight = love.graphics.getHeight() - 30 - horizon
  local middle = love.graphics.getWidth() / 2
  local screen = {}

  for i = 1, #points, 3 do
    local x, y, z = points[i], points[i + 1], points[i + 2]
    x = x + steer * (z - 110) * 0.35
    local s = 400 / (400 + z)
    table.insert(screen, middle + x * s)
    table.insert(screen, horizon + (camHeight - y) * s)
  end

  love.graphics.setColor(r, g, b)
    love.graphics.polygon("fill", screen)
end

function drawCar(horizon)
  local function f(r, g, b, p) face(r, g, b, p, horizon) end

  -- shadow
  f(0.2, 0.2, 0.17, {-95,0,-10, 95,0,-10, 95,0,230, -95,0,230})
  for _, z in ipairs({180, 5}) do
    f(0.05, 0.05, 0.05, {-108,0,z, -72,0,z, -72,45,z, -108,45,z})
    f(0.05, 0.05, 0.05, {72,0,z, 108,0,z, 108,45,z, 72,45,z})
  end

  --lower body
  f(0.5, 0.03, 0.03, {-80, 20,0, -80,70,0, -80,70,220, -80,20,220})
  f(0.5, 0.03, 0.03, {80,20,0, 80,70,0, 80,70,220, 80,20,220})
  f(0.95, 0.2, 0.15, {-80,70,0, 80,70,0, 80,70,220, -80,70,220})
  f(0.7, 0.06, 0.06, {-80,20,0, 80,20,0, 80,70,0, -80,70,0})

  -- cabin: sides, rear window, roof
  f(0.15, 0.25, 0.35, {-70,70,60, -50,125,95, -50,125,160, -70,70,185})
  f(0.15, 0.25, 0.35, {70,70,60, 50,125,95, 50,125,160, 70,70,185})
  f(0.4, 0.6, 0.75, {-70,70,60, 70,70,60, 50,125,95, -50,125,95})
  f(0.95, 0.95, 0.95, {-50,125,95, 50,125,95, 50,125,160, -50,125,160})
  f(0.85, 0.1, 0.1, {-12,125,95, 12,125,95, 12,125,160, -12,125,160})

  -- bumper and lights
  f(0.95, 0.95, 0.95, {-82,15,-2, 82,15,-2, 82,32,-2, -82,32,-2})
  f(1, 0.55, 0.1, {-72,44,-2, -42,44,-2, -42,60,-2, -72,60,-2})
  f(1, 0.55, 0.1, {42,44,-2, 72,44,-2, 72,60,-2, 42,60,-2})
  f(0.05, 0.05, 0.05, {-108,0,-3, -72,0,-3, -72,45,-3, -108,45,-3})
  f(0.05, 0.05, 0.05, {72,0,-3, 108,0,-3, 108,45,-3, 72,45,-3})
end

function drawTree(x, y, s)
  love.graphics.setColor(0.35, 0.22, 0.12)
  love.graphics.rectangle("fill", x - 6 * s, y - 30 * s, 12 * s, 30 * s)
  love.graphics.setColor(0.08, 0.3, 0.12)
  love.graphics.polygon("fill", x - 40 * s, y - 25 * s, x, y - 110 * s, x + 40 * s, y - 25 * s)
end

function drawTrees(w, h, horizon)
  for n = 5, 1, -1 do                        -- far ones first
    local rel = n * 6 - distance % 6         -- how far ahead
    local p = 3 / rel - 0.1                  -- same scale as the road

    if p > 0 and p < 1.3 then
      local y = horizon + p * (h - horizon)
      local middle = w / 2 + ahead * (1 - p) ^ 2 * w * 0.3
      local side = (w * 0.05 + w * 0.75 * p) / 2 + 20 + 70 * p

      drawTree(middle - side, y, 0.2 + p * 1.5)
      drawTree(middle + side, y, 0.2 + p * 1.5)
    end
  end
end

function updateRace(dt)
  raceTime = raceTime + dt
  timeLeft = timeLeft - dt
  score = math.floor(distance)

  if distance >= checkpoint * gap then
    if checkpoint == 4 then
      state = "finished"
      score = score + math.floor(timeLeft) * 100
      if not best or raceTime < best then
        best = raceTime
        love.filesystem.write("best.txt", tostring(best))
      end
    else
      checkpoint = checkpoint + 1
      timeLeft = legTime
    end
  elseif timeLeft <= 0 then
    timeLeft = 0
    state = "timeup"
  end

  if state ~= "racing" then speed = 0 end
end

function love.keypressed(key)
  if key == "r" then
    carX, speed, distance, curve, ahead, steer, skyX = 0, 0, 0, 0, 0, 0, 0
    offRoad, state = false, "racing"
    timeLeft, raceTime, score, checkpoint = startTime, 0, 0, 1
  end
end

function drawGate(w, h, horizon)
    local rel = checkpoint * gap - distance
  local p = 3 / (rel + 3) - 0.1
  if p <= 0 or p > 1 then return end

  local y = horizon + p * (h - horizon)
  local roadW = w * 0.05 + w * 0.75 * p
  local x = w / 2 - roadW / 2 + ahead * (1 - p) ^ 2 * w * 0.3 - carX * p

  local rows = checkpoint == 4 and 3 or 1
  local box = 4 + 10 * p

  for r = 0, rows - 1 do
    for k = 0, 7 do
      local c = (k + r) % 2
      if checkpoint == 4 then
        love.graphics.setColor(c, c, c)
      else
        love.graphics.setColor(1, 0.85, 0)
      end
      love.graphics.rectangle("fill", x + k * roadW / 8, y + r * box, roadW / 8, box)
    end
  end
end

function drawHUD(w, h)
  love.graphics.setColor(0, 0, 0)
  love.graphics.print("Speed: " .. math.floor(speed * 9) .. " km/h", 10, 10, 0, 2, 2)
  love.graphics.print("Time: " .. math.ceil(timeLeft), 10, 40, 0, 2, 2)
  love.graphics.print("Score: " .. score, 10, 70, 0, 2, 2)
    local name = checkpoint == 4 and "Finish" or "Checkpoint " .. checkpoint
  love.graphics.print(name .. ": " .. math.max(0, math.floor(checkpoint * gap - distance)), 10, 130, 0, 2, 2)
  if best then
    love.graphics.print(string.format("Best: %.1f s", best), 10, 100, 0, 2, 2)
  end

  if state ~= "racing" then
    local msg = "TIME UP!!!"
    if state == "finished" then
      msg = string.format("Finish! %.1f s", raceTime)
    end
    love.graphics.printf(msg .. "\nPress R to restart", 0, h * 0.4, w / 3, "center", 0, 3, 3)
  end
end

function love.draw()
  local w = love.graphics.getWidth()
  local h = love.graphics.getHeight()
  local horizon = h * 0.3
  love.graphics.setColor(0.5, .75, 1)
  love.graphics.rectangle("fill", 0, 0, w, horizon)
  love.graphics.setColor(0.2, 0.6, .2)
  love.graphics.rectangle("fill", 0, horizon, w, h - horizon)
    love.graphics.setColor(1, 1, 1)
  local s = horizon / background:getHeight()
  local tile = background:getWidth() * s

  for x = skyX % tile - tile, w, tile do
    love.graphics.draw(background, x, 0, 0, s, s)
  end
  drawRoad(w, h, horizon)
  drawGate(w, h, horizon)
  drawTrees(w, h, horizon)
  love.graphics.push()
  if offRoad and speed > 0 then
    love.graphics.translate(love.math.random(-4, 4), love.math.random(-4, 4))
  end
  drawCar(horizon)
  love.graphics.pop()
  drawHUD(w, h)
end
