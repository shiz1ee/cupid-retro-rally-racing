local carX = 0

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
    local x = w / 2 - roadW / 2

    --asphalltt
    love.graphics.setColor(0.35, 0.35, 0.3)
    love.graphics.rectangle("fill", x, y, roadW, 4)

    -- red n white edges
    if math.floor(i / 20) % 2 == 0 then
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
  if love.keyboard.isDown("left", "a") then
    carX = carX - 300 * dt
  end
  if love.keyboard.isDown("right", "d") then
    carX = carX + 300 * dt
  end

  local limit = love.graphics.getWidth() * 0.3
  carX = math.max(-limit, math.min(limit, carX))
end

function face(r, g, b, points, horizon)
  local camHeight = love.graphics.getHeight() - 30 - horizon
  local middle = love.graphics.getWidth() / 2
  local screen = {}

  for i = 1, #points, 3 do
    local x, y, z = points[i], points[i + 1], points[i + 2]
    local s = 400 / (400 + z)
    table.insert(screen, middle + (carX + x) * s)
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

function love.draw()
  local w = love.graphics.getWidth()
  local h = love.graphics.getHeight()
  local horizon = h * 0.3
  love.graphics.setColor(0.5, .75, 1)
  love.graphics.rectangle("fill", 0, 0, w, horizon)
  love.graphics.setColor(0.2, 0.6, .2)
  love.graphics.rectangle("fill", 0, horizon, w, h - horizon)
  drawMountains(w, horizon)
  drawRoad(w, h, horizon)
  drawCar(horizon)
end
