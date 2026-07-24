-- ARCADE: a demo cabinet of classic games sharing one shell.
--   MENU:  B0 = next,  B1 = play
--   GAME:  B1 = back to menu (universal),  B0 = action/fire/rotate,  tilt = move
-- Games: PONG, SNAKE, FLAPPY, INVADERS, ASTEROIDS, TETRIS.

G = {}
games = {"PONG", "SNAKE", "FLAPPY", "INVADERS", "ASTEROIDS", "TETRIS"}
local mode = "menu"
local sel = 1
t = 0

-- shared helpers (globals so each game fragment can use them) ------------
function clamp(v, a, b) if v < a then return a elseif v > b then return b else return v end end
function ctext(y, s, sz, r, g, b)
  screen.text(floor((240 - #s * 6 * sz) / 2), y, s, sz, r, g, b)
end
function overlay(msg, sub)
  screen.fill_rect(20, 42, 200, 50, 0, 0, 0)
  screen.rect(20, 42, 200, 50, 220, 70, 70)
  ctext(50, msg, 2, 255, 90, 90)
  ctext(76, sub, 1, 225, 225, 225)
end
function hintmenu() screen.text(186, 125, "B1:MENU", 1, 190, 190, 190) end

------------------------------ PONG -------------------------------------
local pg
G.PONG = {}
function G.PONG.reset()
  pg = {py = 52, ey = 52, bx = 120, by = 67, vx = -2.3, vy = 1.5, ps = 0, es = 0, over = false}
end
function G.PONG.event(e) if pg.over then G.PONG.reset() end end
function G.PONG.tick(dt)
  if not pg.over then
    local _, ay = imu.accel()
    pg.py = clamp(pg.py + ay * 180 * dt / 1000, 0, 105)
    pg.ey = clamp(pg.ey + clamp(pg.by - 15 - pg.ey, -2.0, 2.0), 0, 105)
    pg.bx = pg.bx + pg.vx; pg.by = pg.by + pg.vy
    if pg.by < 2 then pg.by = 2; pg.vy = -pg.vy; buzzer.beep(300, 12) end
    if pg.by > 133 then pg.by = 133; pg.vy = -pg.vy; buzzer.beep(300, 12) end
    if pg.vx < 0 and pg.bx <= 12 and pg.by >= pg.py and pg.by <= pg.py + 30 then
      pg.vx = -pg.vx; pg.vy = pg.vy + (pg.by - (pg.py + 15)) * 0.08; buzzer.beep(600, 12)
    end
    if pg.vx > 0 and pg.bx >= 228 and pg.by >= pg.ey and pg.by <= pg.ey + 30 then
      pg.vx = -pg.vx; buzzer.beep(600, 12)
    end
    if pg.bx < 0 then pg.es = pg.es + 1; pg.bx = 120; pg.by = 67; pg.vx = 2.3; pg.vy = 1.5
      if pg.es >= 7 then pg.over = true end end
    if pg.bx > 240 then pg.ps = pg.ps + 1; pg.bx = 120; pg.by = 67; pg.vx = -2.3; pg.vy = 1.5
      if pg.ps >= 7 then pg.over = true end end
  end
  screen.clear(8, 10, 20)
  for y = 2, 132, 12 do screen.fill_rect(119, y, 2, 7, 50, 50, 70) end
  screen.fill_rect(6, floor(pg.py), 5, 30, 90, 200, 255)
  screen.fill_rect(229, floor(pg.ey), 5, 30, 255, 120, 120)
  screen.fill_rect(floor(pg.bx) - 2, floor(pg.by) - 2, 5, 5, 255, 255, 255)
  ctext(4, pg.ps .. " : " .. pg.es, 2, 220, 220, 220)
  if pg.over then overlay("GAME OVER", (pg.ps > pg.es and "YOU WIN!" or "CPU WINS") .. "  B0:RETRY") end
  hintmenu()
end

------------------------------ SNAKE ------------------------------------
local sn
G.SNAKE = {}
local function sn_free(c, r)
  for _, b in ipairs(sn.body) do if b[1] == c and b[2] == r then return false end end
  return true
end
local function sn_hit(c, r)
  for i = 1, #sn.body - 1 do
    local b = sn.body[i]; if b[1] == c and b[2] == r then return true end
  end
  return false
end
function G.SNAKE.reset()
  math.randomseed(floor(t * 1000) + 7)
  sn = {body = {{20, 10}}, dc = 1, dr = 0, ndc = 1, ndr = 0, step = 0, score = 0, over = false}
  sn.food = {math.random(0, 39), math.random(0, 19)}
end
function G.SNAKE.event(e) if sn.over then G.SNAKE.reset() end end
function G.SNAKE.tick(dt)
  if not sn.over then
    local ax, ay = imu.accel()
    if math.abs(ax) > math.abs(ay) then
      if ax > 0.25 and sn.dc ~= -1 then sn.ndc, sn.ndr = 1, 0
      elseif ax < -0.25 and sn.dc ~= 1 then sn.ndc, sn.ndr = -1, 0 end
    else
      if ay > 0.25 and sn.dr ~= -1 then sn.ndc, sn.ndr = 0, 1
      elseif ay < -0.25 and sn.dr ~= 1 then sn.ndc, sn.ndr = 0, -1 end
    end
    sn.step = sn.step + dt
    if sn.step >= 130 then
      sn.step = 0
      sn.dc, sn.dr = sn.ndc, sn.ndr
      local h = sn.body[1]
      local nc, nr = h[1] + sn.dc, h[2] + sn.dr
      if nc < 0 or nc >= 40 or nr < 0 or nr >= 20 or sn_hit(nc, nr) then
        sn.over = true; buzzer.beep(150, 120)
      else
        table.insert(sn.body, 1, {nc, nr})
        if nc == sn.food[1] and nr == sn.food[2] then
          sn.score = sn.score + 1; buzzer.beep(900, 25)
          repeat sn.food = {math.random(0, 39), math.random(0, 19)} until sn_free(sn.food[1], sn.food[2])
        else
          table.remove(sn.body)
        end
      end
    end
  end
  screen.clear(10, 26, 12)
  screen.fill_rect(sn.food[1] * 6, 12 + sn.food[2] * 6, 6, 6, 240, 70, 70)
  for i, b in ipairs(sn.body) do
    local g = (i == 1) and 235 or 165
    screen.fill_rect(b[1] * 6, 12 + b[2] * 6, 6, 6, 40, g, 60)
  end
  screen.text(4, 2, "SCORE " .. sn.score, 1, 220, 220, 220)
  if sn.over then overlay("GAME OVER", "SCORE " .. sn.score .. "  B0:RETRY") end
  hintmenu()
end

------------------------------ FLAPPY -----------------------------------
local fp
G.FLAPPY = {}
function G.FLAPPY.reset()
  math.randomseed(floor(t * 1000) + 3)
  fp = {y = 67, vy = 0, px = {}, spawn = 900, score = 0, over = false}
end
function G.FLAPPY.event(e)
  if fp.over then G.FLAPPY.reset() else fp.vy = -3.4; buzzer.beep(700, 18) end
end
function G.FLAPPY.tick(dt)
  if not fp.over then
    fp.vy = fp.vy + 0.28
    fp.y = fp.y + fp.vy
    if fp.y < 4 then fp.y = 4; fp.vy = 0 end
    if fp.y > 131 then fp.over = true; buzzer.beep(150, 150) end
    fp.spawn = fp.spawn + dt
    if fp.spawn > 1150 then
      fp.spawn = 0
      table.insert(fp.px, {x = 240, gap = math.random(32, 103), scored = false})
    end
    for _, p in ipairs(fp.px) do
      p.x = p.x - 2.8
      if p.x < 66 and p.x + 14 > 54 and (fp.y - 5 < p.gap - 22 or fp.y + 5 > p.gap + 22) then
        fp.over = true; buzzer.beep(150, 150)
      end
      if not p.scored and p.x + 14 < 54 then p.scored = true; fp.score = fp.score + 1; buzzer.beep(1000, 25) end
    end
    while fp.px[1] and fp.px[1].x < -16 do table.remove(fp.px, 1) end
  end
  screen.clear(60, 140, 210)
  for _, p in ipairs(fp.px) do
    local x = floor(p.x)
    screen.fill_rect(x, 0, 14, p.gap - 22, 40, 170, 60)
    screen.fill_rect(x, p.gap + 22, 14, 135 - (p.gap + 22), 40, 170, 60)
  end
  screen.fill_rect(54, floor(fp.y) - 5, 12, 10, 255, 220, 60)
  screen.text(4, 2, "SCORE " .. fp.score, 1, 255, 255, 255)
  if fp.over then overlay("GAME OVER", "SCORE " .. fp.score .. "  B0:RETRY") end
  hintmenu()
end

------------------------------ INVADERS ---------------------------------
local inv_x, inv_fx, inv_fy, inv_dir, inv_bul, inv_a, inv_sc, inv_ov, inv_win, inv_sp
local function inv_pos(i) return inv_fx + ((i - 1) % 6) * 30, inv_fy + floor((i - 1) / 6) * 18 end
local function inv_new()
  inv_a = {} for i = 1, 18 do inv_a[i] = true end
  inv_fx = 25 inv_fy = 14 inv_dir = 1
end
G.INVADERS = {
 reset = function()
  math.randomseed(floor(t * 1000) + 11)
  inv_x = 115 inv_bul = {} inv_sc = 0 inv_ov = false inv_win = false inv_sp = 42
  inv_new()
 end,
 tick = function(dt)
  local s = dt / 1000
  screen.clear(0, 0, 0)
  if not inv_ov then
   local ax = imu.accel()
   inv_x = clamp(inv_x + ax * 260 * s, 12, 228)
   inv_fx = inv_fx + inv_dir * inv_sp * s
   local mn, mx, any = 999, -999, false
   for i = 1, 18 do if inv_a[i] then any = true local x = inv_pos(i)
     if x < mn then mn = x end if x > mx then mx = x end end end
   if not any then inv_win = true inv_ov = true
   else
    if mn < 6 or mx > 218 then inv_dir = -inv_dir
      inv_fx = inv_fx + inv_dir * inv_sp * s inv_fy = inv_fy + 10 end
    for i = 1, 18 do if inv_a[i] then local _, y = inv_pos(i)
      if y + 10 >= 112 then inv_ov = true end end end
   end
   local nb = {}
   for _, b in ipairs(inv_bul) do
    b.y = b.y - 300 * s
    if b.y > 0 then
     local hit = false
     for i = 1, 18 do if inv_a[i] then local ax2, ay2 = inv_pos(i)
       if b.x >= ax2 and b.x <= ax2 + 14 and b.y >= ay2 and b.y <= ay2 + 10 then
         inv_a[i] = false hit = true inv_sc = inv_sc + 10 buzzer.beep(900, 20) break end end end
     if not hit then nb[#nb + 1] = b end
    end
   end
   inv_bul = nb
  end
  for i = 1, 18 do if inv_a[i] then local x, y = inv_pos(i)
    screen.fill_rect(x, y, 14, 8, 80, 220, 120)
    screen.fill_rect(x + 2, y + 8, 3, 3, 80, 220, 120)
    screen.fill_rect(x + 9, y + 8, 3, 3, 80, 220, 120) end end
  for _, b in ipairs(inv_bul) do screen.fill_rect(floor(b.x), floor(b.y), 2, 6, 255, 240, 80) end
  screen.fill_rect(floor(inv_x) - 10, 120, 20, 6, 120, 180, 255)
  screen.fill_rect(floor(inv_x) - 2, 116, 4, 4, 120, 180, 255)
  ctext(2, "SCORE " .. inv_sc, 1, 255, 255, 255)
  if inv_ov then
   if inv_win then overlay("YOU WIN", "B0:PLAY AGAIN")
   else overlay("GAME OVER", "B0:RETRY") end
  end
  hintmenu()
 end,
 event = function(e)
  if e.name == "button" and e.index == 0 then
   if inv_ov then G.INVADERS.reset()
   elseif #inv_bul < 3 then
    inv_bul[#inv_bul + 1] = {x = inv_x, y = 114} buzzer.beep(1600, 15)
   end
  end
 end,
}

------------------------------ ASTEROIDS --------------------------------
local ast_W, ast_H = 240, 135
local ast_s, ast_b, ast_r, ast_sc, ast_over, ast_nr
local sin, cos, atan, sqrt, pi = math.sin, math.cos, math.atan, math.sqrt, math.pi
local function ast_addrock(x, y, rad)
  local a = math.random() * 6.28
  local sp = 14 + math.random() * 26
  ast_r[#ast_r + 1] = {x = x, y = y, vx = cos(a) * sp, vy = sin(a) * sp, r = rad}
end
local function ast_wave(n)
  for i = 1, n do ast_addrock(math.random(0, ast_W), math.random(0, 12), 8) end
end
local function ast_reset()
  math.randomseed(floor(t * 1000) + 7)
  ast_s = {x = 120, y = 67, vx = 0, vy = 0, a = -pi / 2}
  ast_b = {}; ast_r = {}; ast_sc = 0; ast_over = false; ast_nr = 3
  ast_wave(ast_nr)
end
local function ast_tick(dt)
  local s = dt / 1000
  screen.clear(0, 0, 10)
  if not ast_over then
    local ax, ay = imu.accel()
    ax = ax or 0; ay = ay or 0
    local m = sqrt(ax * ax + ay * ay)
    if m > 0.15 then
      ast_s.a = atan(ay, ax)
      ast_s.vx = ast_s.vx + cos(ast_s.a) * m * 120 * s
      ast_s.vy = ast_s.vy + sin(ast_s.a) * m * 120 * s
    end
    ast_s.vx = ast_s.vx * 0.99; ast_s.vy = ast_s.vy * 0.99
    ast_s.x = (ast_s.x + ast_s.vx * s) % ast_W
    ast_s.y = (ast_s.y + ast_s.vy * s) % ast_H
    for i = #ast_b, 1, -1 do local u = ast_b[i]
      u.x = (u.x + u.vx * s) % ast_W; u.y = (u.y + u.vy * s) % ast_H; u.l = u.l - s
      if u.l <= 0 then table.remove(ast_b, i) end
    end
    for _, k in ipairs(ast_r) do
      k.x = (k.x + k.vx * s) % ast_W; k.y = (k.y + k.vy * s) % ast_H
    end
    for i = #ast_r, 1, -1 do local k = ast_r[i]
      for j = #ast_b, 1, -1 do local u = ast_b[j]
        local dx = k.x - u.x; local dy = k.y - u.y
        if dx * dx + dy * dy < (k.r + 2) * (k.r + 2) then
          table.remove(ast_b, j); ast_sc = ast_sc + 10; buzzer.beep(880, 30)
          if k.r > 5 then ast_addrock(k.x, k.y, 4); ast_addrock(k.x, k.y, 4) end
          table.remove(ast_r, i); break
        end
      end
    end
    for _, k in ipairs(ast_r) do
      local dx = k.x - ast_s.x; local dy = k.y - ast_s.y
      if dx * dx + dy * dy < (k.r + 5) * (k.r + 5) then ast_over = true; buzzer.beep(140, 300) end
    end
    if #ast_r == 0 then ast_nr = ast_nr + 1; ast_wave(ast_nr) end
  end
  for _, k in ipairs(ast_r) do
    local x, y, r = floor(k.x), floor(k.y), k.r
    screen.fill_rect(x - r, y - r, r * 2, r * 2, 150, 120, 90)
    screen.rect(x - r, y - r, r * 2, r * 2, 205, 185, 140)
  end
  for _, u in ipairs(ast_b) do screen.fill_rect(floor(u.x) - 1, floor(u.y) - 1, 2, 2, 255, 255, 0) end
  local a, x, y = ast_s.a, ast_s.x, ast_s.y
  screen.fill_triangle(floor(x + cos(a) * 8), floor(y + sin(a) * 8),
    floor(x + cos(a + 2.5) * 6), floor(y + sin(a + 2.5) * 6),
    floor(x + cos(a - 2.5) * 6), floor(y + sin(a - 2.5) * 6), 0, 255, 180)
  screen.text(4, 4, "SCORE " .. ast_sc, 1, 255, 255, 255)
  if ast_over then overlay("GAME OVER", "B0 RETRY") end
  hintmenu()
end
local function ast_event(e)
  if ast_over then ast_reset() return end
  local a = ast_s.a
  ast_b[#ast_b + 1] = {x = ast_s.x + cos(a) * 8, y = ast_s.y + sin(a) * 8,
                       vx = cos(a) * 160 + ast_s.vx, vy = sin(a) * 160 + ast_s.vy, l = 0.9}
  buzzer.beep(1200, 20)
end
G.ASTEROIDS = {reset = ast_reset, tick = ast_tick, event = ast_event}

------------------------------ TETRIS -----------------------------------
local tS={{c={0,220,220},o={{-1,0},{0,0},{1,0},{2,0}}},{c={230,220,0},o={{0,0},{1,0},{0,1},{1,1}},n=1},{c={190,0,230},o={{-1,0},{0,0},{1,0},{0,1}}},{c={0,220,0},o={{0,0},{1,0},{-1,1},{0,1}}},{c={230,0,0},o={{-1,0},{0,0},{0,1},{1,1}}},{c={0,90,235},o={{-1,0},{0,0},{1,0},{-1,1}}},{c={235,140,0},o={{-1,0},{0,0},{1,0},{1,1}}}}
local tB,tC,tX,tY,tT,tN,tSc,tL,tG,tM,tO,tD
local tsp,tlk
local function thit(px,py,cs)
for i=1,4 do local x=px+cs[i][1];local y=py+cs[i][2]
if x<1 or x>10 or y>20 then return true end
if y>=1 and tB[y][x]~=0 then return true end end
return false end
tsp=function()
local k=math.random(7);local s=tS[k];tT=k;tN=s.n;tC={}
for i=1,4 do tC[i]={s.o[i][1],s.o[i][2]} end
tX=5;tY=2;if thit(tX,tY,tC) then tO=true end end
tlk=function()
for i=1,4 do local x=tX+tC[i][1];local y=tY+tC[i][2];if y>=1 then tB[y][x]=tT end end
buzzer.beep(300,20)
local nb={};for i=1,20 do nb[i]={};for j=1,10 do nb[i][j]=0 end end
local w,cl=20,0
for y=20,1,-1 do local f=true
for x=1,10 do if tB[y][x]==0 then f=false;break end end
if f then cl=cl+1 else for x=1,10 do nb[w][x]=tB[y][x] end;w=w-1 end end
tB=nb
if cl>0 then tL=tL+cl;tSc=tSc+({40,100,300,1200})[cl];buzzer.beep(700,45) end
tsp() end
local function trot()
if tN then return end
local n={};for i=1,4 do n[i]={-tC[i][2],tC[i][1]} end
for _,k in ipairs({0,-1,1,-2,2}) do
if not thit(tX+k,tY,n) then tX=tX+k;tC=n;buzzer.beep(520,15);return end end end
local function trst()
math.randomseed(floor(t*1000)+7919)
tB={};for i=1,20 do tB[i]={};for j=1,10 do tB[i][j]=0 end end
tSc=0;tL=0;tG=0;tM=0;tO=false;tD=false;tsp() end
local function tcl(x,y,c) screen.fill_rect((y-1)*12+1,10+(x-1)*12+1,10,10,c[1],c[2],c[3]) end
local function tdr()
screen.clear(8,8,14);screen.rect(0,9,240,122,80,80,95)
for y=1,20 do for x=1,10 do local v=tB[y][x];if v~=0 then tcl(x,y,tS[v].c) end end end
if not tO then local c=tS[tT].c
for i=1,4 do local x=tX+tC[i][1];local y=tY+tC[i][2];if y>=1 then tcl(x,y,c) end end end
screen.text(2,1,"TETRIS  "..tSc.."   LN "..tL,1,200,200,255) end
G.TETRIS={reset=trst,tick=function(dt)
if not tO then
local ax,ay=imu.accel()
tM=tM-dt
if tM<=0 then local d=0
if ay<-0.3 then d=-1 elseif ay>0.3 then d=1 end
if d~=0 and not thit(tX+d,tY,tC) then tX=tX+d;tM=160 end end
tD=ax>0.55
local iv=tD and 130 or math.max(150,560-tL*12)
tG=tG+dt
while tG>=iv do tG=tG-iv
if thit(tX,tY+1,tC) then tlk();break else tY=tY+1 end
if tO then break end end end
tdr();if tO then overlay("GAME OVER","B0:RETRY "..tSc) end;hintmenu()
end,event=function(e)
if e.name=="button" and e.index==0 then if tO then trst() else trot() end end
end}

--------------------------------------------------------------------------
-- menu + lifecycle
--------------------------------------------------------------------------
local function draw_menu()
  screen.clear(6, 6, 14)
  ctext(4, "ARCADE", 3, 120, 200, 255)
  for i, name in ipairs(games) do
    local y = 34 + (i - 1) * 14
    if i == sel then
      screen.fill_rect(40, y - 1, 160, 13, 40, 80, 160)
      ctext(y, name, 2, 255, 255, 255)
    else
      ctext(y, name, 2, 150, 150, 170)
    end
  end
  screen.text(4, 125, "B0:NEXT", 1, 190, 190, 190)
  screen.text(190, 125, "B1:PLAY", 1, 190, 190, 190)
end

function init(ctx)
  screen.set_brightness(190)
  mode, sel = "menu", 1
end

function on_tick(ctx, dt)
  t = t + dt / 1000
  if mode == "menu" then draw_menu() else G[mode].tick(dt) end
  screen.flip()
end

function on_event(ctx, e)
  if e.name ~= "button" then return end
  if mode == "menu" then
    if e.index == 0 then sel = sel % #games + 1; buzzer.beep(880, 25)
    else mode = games[sel]; G[mode].reset(); buzzer.beep(1320, 35) end
  else
    if e.index == 1 then mode = "menu"; buzzer.beep(440, 35)
    else G[mode].event(e) end
  end
end
