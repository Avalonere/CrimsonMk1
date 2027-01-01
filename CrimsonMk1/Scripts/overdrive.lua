-- Overdrive: the fan-made loadout. main.lua loads this file once and calls it only in flights that run in Overdrive.
-- X holds main.lua's helpers. Every function works on the flight state s; Overdrive's own part of it is s.od.
return function(X)
local CFG=X.cfg.overdrive
-- A feature that is switched off gets the values that make it do nothing. The others are asked for where they start.
for name,off in pairs{flak_trail={flak_bursts=0},overload={overload_power=0},orbital_strike={overload_strike=0}} do
 if not CFG[name] then for k,v in pairs(off) do CFG[k]=v end end
end
local vec,sub,along,dot,len,unit,rot=X.vec,X.sub,X.along,X.dot,X.len,X.unit,X.rot
local valid,alive,where=X.valid,X.alive,X.where
local OD={}
local COLD={R=6,G=9,B=16,A=1}           -- of a sentinel's beam that stops a missile
local TEAL={R=0.4,G=10,B=5.8,A=1}       -- of its other beams: a pale core with teal edges
local EMBER={R=2.5,G=0.7,B=0.1,A=1}       -- the circle around the EUBM's blast: close to the blast's own colour
local HOT={R=30,G=1,B=3,A=1}             -- the beam in an overload: white-hot with crimson edges
local BURN={{R=10,G=5,B=0.2,A=1},{R=6,G=0.55,B=0,A=1},{R=6,G=0,B=0,A=1},{R=10,G=0,B=0.4,A=1}}   -- the beam by phase, as the engine flame: gold, orange, red-orange, crimson. The screen shifts bright colours: green turns red to amber, pure red looks orange, and only a little blue makes it crimson
local WAVE,STRONG={R=5,G=0.7,B=0,A=1},{R=5,G=0.05,B=0.05,A=1}   -- the shock wave: orange, the stronger one crimson. Brighter ones turn white and pink
local W='/Game/ProjectWingman/Blueprints/Weapons/'
X.path.nuke=W..'WeaponProjectiles/Missile/EUBM.EUBM_C'
X.path.beam=W..'Beam/BP_WeaponBeam.BP_WeaponBeam_C'

X.path.shell=W..'WeaponProjectiles/Projectile/Cannon_GP.Cannon_GP_C'
X.path.flak=W..'WeaponProjectiles/Flak/BP_FlakSmall.BP_FlakSmall_C'
X.path.flame='/Game/Assets/Particles/Explosion/P_FlakSmall.P_FlakSmall'

local function now(s,name) local v=CFG[name] return type(v)=='table' and v[math.min(s.phase,#v)] or v end   -- a setting with one value per phase
local function nose(s) local m=s.pawn.ThirdPersonModel return vec(m:K2_GetComponentLocation()),vec(m:GetForwardVector()) end   -- of the visible aircraft, as in main.lua
local function world(s,v)                 -- a point given in the visible aircraft's own axes
 local m,o,f=s.pawn.ThirdPersonModel,nose(s) return along(along(along(o,f,v[1]),vec(m:GetRightVector()),v[2]),vec(m:GetUpVector()),v[3])
end

local function eye(s) local c=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerCameraManager(s.pawn,0) return valid(c) and vec(c:GetCameraLocation()) end
-- The game draws a beam as two flat strips that cross at a right angle, whose ends and light patterns show as an X from near the beam's line.
-- Rolled so that one strip faces the camera, the other is seen edge-on and vanishes: one clean beam from every side.
local function face(s,from,d)
 local r,c=rot(d),eye(s) if not c then return r end
 local v,y=sub(c,from),math.rad(r.Yaw) local right={X=-math.sin(y),Y=math.cos(y),Z=0}
 local up={X=-d.Z*right.Y,Y=d.Z*right.X,Z=d.X*right.Y-d.Y*right.X} r.Roll=math.deg(math.atan(dot(v,right),dot(v,up))) return r
end
local function hue(s) return s.od.over and HOT or BURN[math.min(s.phase,#BURN)] end   -- of the beam and of what splits off it
local function tint(b,c,glow)             -- colours a beam and the glow at its start (glow: how bright, 1 = as the game's)
 b:ChangeBeamColor(c) local k=(glow or 1)/math.max(c.R,c.G,c.B) local g={R=c.R*k,G=c.G*k,B=c.B*k,A=1} local f=b.ChildActor.ChildActor
 b.K2Node_CustomEvent_NewColor=g   -- the game gives the glow the beam's colour half a second later, ten times too bright: this is what it reads then
 if valid(f) then for _,n in ipairs{'AnamorphicColor_01','AnamorphicColor_02'} do f.MaterialInstance:SetVectorParameterValue(FName(n),g) end end
end
local function pulse(s,from,to,width,life,volume,fade,gun)   -- a beam between two points. The stock beam takes 3 s to reach its full length: start at the end of that
 local d=sub(to,from) local b=X.spawn('beam',from,rot(d),1,function(a) a.BeamDistance=len(d)/100 a.BeamWidth=width a.DamageValue=0 end)
 b:SetActorEnableCollision(false) b:StartBeam() b.Timeline_1:SetNewTime(2.98) b:K2_SetActorRotation(face(s,from,unit(d)),true) b.DamageValue=0 if gun then gun[3]=X.fix(to) end if life then b:SetLifeSpan(life+0.1) s.od.pulses[#s.od.pulses+1]={b=b,stop=s.now+life,fade=fade,gun=gun,far=len(d)/100,width=width} end
 if volume then b.S_BeamStart:SetVolumeMultiplier(volume) b.S_BeamNoise_LOOP:SetVolumeMultiplier(volume) end return b
end
local function muzzle(s,q) return world(s,q.at) end   -- a sentinel's place
-- The firing arc of a tip: whether a beam from there to this place stays clear of the aircraft, by the shape of its model. Every tip covers its own side and 15 degrees of the other,
-- a fin tip nothing that is ahead and below, where the wings are.
local function clear(s,q,p)
 local m,d=s.pawn.ThirdPersonModel,unit(sub(p,muzzle(s,q))) local r,u=dot(d,vec(m:GetRightVector())),dot(d,vec(m:GetUpVector())) if q.at[2]<0 then r=-r end   -- r: outwards
 return r>-0.25 and (not q.fin or u>-0.17-0.3*math.max(r,0) or dot(d,vec(m:GetForwardVector()))<0.36*r)
end
local function tip(s,q,p) if not clear(s,q,p) then for _,k in ipairs(s.od.guns) do if clear(s,k,p) then return k end end end return q end   -- where the shot of sentinel q starts: at its own tip, or at the first other one with a clear line. The two wing tips together see every direction
local SIDES=16                            -- of a ring of light
local function pulseTick(s)               -- a sentinel's beam stays on its muzzle and its target, one from a sphere on the sphere (gun: {gun or sphere, enemy or nil, its last place}); every pulse fades over its last `fade` seconds
 local L=s.od.pulses for i=#L,1,-1 do local p=L[i] local q=p.gun and p.gun[1]
  if not valid(p.b) then table.remove(L,i) elseif s.now>=p.stop then table.remove(L,i) p.b:K2_DestroyActor()
  else local g=p.ring
   if g then local c=g.at and X.place(g.at) or vec(s.pawn:K2_GetActorLocation()) local k=math.min(1,(s.now-g.t)/g.grow) local r=math.max(100,g.radius*(1-(1-k)^2)) p.far=2.2*r*math.sin(math.pi/SIDES)/100   -- a tenth longer than the side, so that no gap opens
    p.b:K2_SetActorLocation({X=c.X+r*math.cos(g.a),Y=c.Y+r*math.sin(g.a),Z=c.Z+g.up},false,{},true) end
   if q and (not q.kind or valid(q.a)) then local from=q.kind and vec(q.a:K2_GetActorLocation()) or muzzle(s,q) if p.gun[2] and alive(p.gun[2]) then p.gun[3]=X.fix(where(p.gun[2])) end local d=sub(X.place(p.gun[3]),from) p.far=len(d)/100 p.b:K2_SetActorLocationAndRotation(from,face(s,from,unit(d)),false,{},true) end
   local k=math.max(0.02,math.min(1,(p.stop-s.now)/p.fade)) p.b.BeamWidth=p.width*k p.b.BeamIntensity=k p.b.BeamDistance=p.far/k   -- the intensity dims the flare at the beam's start, but shortens the beam as much
  end
 end
end
local function attach(s,b,aimed) b.RootComponent:K2_AttachToComponent(s.pawn.ThirdPersonModel,FName('None'),1,1,1,false) b.RootComponent:SetAbsolute(false,aimed,false) end   -- aimed: at a target. The place follows the aircraft between two updates of the script, the direction must not
local function sentinelBeam(s,q,e,at)     -- at: a place, for a target that is gone at once
 q=tip(s,q,e and where(e) or at) local from,c=muzzle(s,q),eye(s) local w=(at and 0.14 or 0.1)*(c and len(sub(c,vec(s.pawn.ThirdPersonModel:K2_GetComponentLocation())))<1500 and 0.6 or 1) local b=pulse(s,from,e and where(e) or at,w,0.3,0.4,0.12,{q,e}) attach(s,b,true) tint(b,at and COLD or TEAL,0)   -- w: narrower in the views from inside, where it passes close by. Without the glow, which would stand on the fin tip as a bead
end
local function ring(s,at,up,radius,width,grow,life,fade,color,volume)   -- a level circle of light that grows to its radius within `grow` seconds. at: a fixed place, nil: it moves with the aircraft; up: its height above that
 local c=at and X.place(at) or vec(s.pawn:K2_GetActorLocation())
 for i=1,SIDES do local a=2*math.pi*i/SIDES local p={X=c.X+100*math.cos(a),Y=c.Y+100*math.sin(a),Z=c.Z+up} local b=pulse(s,p,along(p,{X=-math.sin(a),Y=math.cos(a),Z=0},40),width*1.41,life,i==1 and volume or 0,fade)
  b:K2_SetActorRotation({Pitch=0,Yaw=math.deg(a)+90+180/SIDES,Roll=45},true) tint(b,color) local f=b.ChildActor.ChildActor if valid(f) then f:SetActorHiddenInGame(true) end   -- without the flare at the start of each beam, which would look like a bead
  s.od.pulses[#s.od.pulses].ring={at=at,up=up,a=a,radius=radius,t=s.now,grow=grow} end
end

---------------------------------------------------------------- bursts of flak: the game's small one. It never ends by itself, not even with the mission, and costs frame time as long as it exists, so the script removes each one. Its smoke blackens the screen of whoever flies into it, so only a burst far away gets some, and that is gone before the aircraft is there
local NEAR,FAR=100000,130000
local function flame(s,at,guard)          -- guard: of the flak guard, close by: with splinters. The missile's own explosion adds the smoke
 local gs,o=StaticFindObject('/Script/Engine.Default__GameplayStatics'),s.od local t=X.obj(X.path.flame) local k=t:GetAddress()
 if k~=o.flame then o.flame=k for i=1,#t.Emitters do local e=t.Emitters[i] local n=e.LODLevels[1].RequiredModule.Material:GetFName():ToString() if n:find('Smoke') then e.EmitterName=FName('CrimsonSmoke') elseif n:find('hrapnel') then e.EmitterName=FName('CrimsonShrapnel') end end end
 local d=len(sub(at,vec(s.pawn:K2_GetActorLocation()))) local z=math.min(0.55,d/450000)*(0.8+0.4*math.random()) if guard then z=math.max(0.22,z) end   -- closer by it is smaller, so that it never takes more of the screen
 local c=gs:SpawnEmitterAtLocation(s.pawn,t,at,{Pitch=0,Yaw=0,Roll=0},{X=z,Y=z,Z=z},true,0,true) if not valid(c) then return end s.count.flames=s.count.flames+1
 local plain=guard or d<FAR or o.puffs>=60
 if plain then c:SetEmitterEnable(FName('CrimsonSmoke'),false) if not guard then c:SetEmitterEnable(FName('CrimsonShrapnel'),false) end else o.puffs=o.puffs+1 end
 o.smoke[#o.smoke+1]={c=c,at=X.fix(at),z=z,t=s.now+2+math.random(),plain=plain}
end
local function smokeTick(s)
 local o=s.od if #o.smoke==0 or s.now<o.puff then return end o.puff=s.now+0.03 local here=vec(s.pawn:K2_GetActorLocation())
 for i=#o.smoke,1,-1 do local q=o.smoke[i] if not q.plain and q.t>s.now and len(sub(X.place(q.at),here))<NEAR then q.t=s.now end   -- it shrinks to nothing within a second
  local k=(s.now-q.t)/(q.plain and 0.01 or 0.9) local there=valid(q.c) if not there or k>=1 then if there then q.c:K2_DestroyComponent(q.c) end table.remove(o.smoke,i) if not q.plain then o.puffs=o.puffs-1 end elseif k>0 then local z=q.z*(1-k) q.c:SetWorldScale3D({X=z,Y=z,Z=z}) end end
end
---------------------------------------------------------------- blasts, shock waves, flak, Cordium spheres and the beam destroy the enemy missiles in them
local sortMissiles
local function destroyMissiles(s,hit)     -- those for which hit(place,missile) is true; returns how many
 sortMissiles(s) local o,n=s.od,0 for i=#o.threats,1,-1 do local m=o.threats[i]
  if valid(m) and m.s_launched and m.g_Team~=s.pawn.g_Team and hit(vec(m:K2_GetActorLocation()),m) then table.remove(o.threats,i) m.g_BaseDamage=0 m:ForceExplosion() n=n+1 end
 end return n
end
local function clearMissiles(s,at,R) return destroyMissiles(s,function(p) if len(sub(p,at))<R then X.burst(p,1) return true end end) end
local function sphereWall(s)              -- the open Cordium spheres
 local o=s.od if #s.spheres==0 or s.now<o.wall then return end o.wall=s.now+0.05 if #o.threats==0 and #o.idle==0 then return end
 local open={} for _,q in ipairs(s.spheres) do local r=valid(q.a) and X.sphereRadius(q) or 0 if r>0 then open[#open+1]={at=vec(q.a:K2_GetActorLocation()),r=r} end end if #open==0 then return end
 s.count.burnt=s.count.burnt+destroyMissiles(s,function(p) for _,q in ipairs(open) do if len(sub(p,q.at))<q.r then return true end end end)
end

---------------------------------------------------------------- EUBM: the game's unused nuclear missile. It flies and explodes, but hurts one unit like a normal missile
local function nuke(s,a)                  -- a: the missile the player has just launched from the fourth slot
 local o=s.od s.busy=math.max(s.busy,s.now+CFG.nuke_flight+4) s.far=math.max(s.far,s.busy)   -- its targets stay listed however far the aircraft flies away
 X.refresh(true) local u=a.t_Target local e=a.t_TargetAvail==true and valid(u) and s.by[u:GetAddress()] or X.current()   -- the player's own choice, at any distance
 if not e then e=X.inFront(1,60,CFG.nuke_range*100)[1] end
 a.g_BaseDamage=0 a.MissileLifetime=CFG.nuke_flight a.l_Acceleration=900 o.flying[#o.flying+1]={a=a,e=e,q=e and X.fix(where(e)),t=s.now,at=X.fix(vec(a:K2_GetActorLocation()))}
 s.count.nukes=s.count.nukes+1
end
local function blast(s,q)                 -- q: the place, as stored by fix()
 X.refresh(true) local at=X.place(q) local R=CFG.nuke_radius*100 local n=0 ring(s,q,0,R,8,0.3,1.6,1.3,EMBER,1)
 local done={} for round=1,2 do        -- the second round is for hulls whose last turret the first one destroyed
  if round==2 then X.refresh(true) end
  for _,e in ipairs(s.list) do if alive(e) then local d,k=X.off(e,at,R),e.u:GetAddress() if d<R and not done[k] and X.hurt(e,CFG.nuke_damage*(1-0.7*d/R)) then done[k]=true n=n+1 end end end end
 local m=clearMissiles(s,at,R) s.count.blasted=s.count.blasted+m
 s.count.nukeHits=s.count.nukeHits+n X.log(string.format('EUBM burst %.1f km away, %d units and %d missiles in the blast',len(sub(at,vec(s.pawn:K2_GetActorLocation())))/100000,n,m))
end
-- The game's explosion also creates a radar jammer that stays for good: leave it out. Its orange screen is on from one frame to the
-- next and stays; here it rises within 0.3 s of the flash and fades out again. The boom follows by itself, 0.44 s per km later.
function OD.explosion(s,a)                -- one that is not in o.flying: it went off right after the launch, before launchTick saw it
 local by=a.Instigator if not valid(by) or by:GetAddress()~=s.key then return end   -- somebody else's
 local o,at=s.od,vec(a:K2_GetActorLocation()) local own,off for i,m in ipairs(o.flying) do local d=len(sub(at,X.place(m.at))) if not own or d<off then own,off=i,d end end
 if own and off<=50000 then table.remove(o.flying,own) elseif not (CFG.eubm and s.fourth) then return end local q=X.fix(at) X.later(0,function() blast(s,q) end)
 a.UseJammer=false a.PostProcess.bEnabled=false if CFG.nuke_haze+CFG.nuke_fade>0 then o.haze[#o.haze+1]={a=a,t=s.now} end
end
local function hazeTick(s)
 local fade=math.max(CFG.nuke_fade,0.01)
 for i=#s.od.haze,1,-1 do local h=s.od.haze[i] local k=s.now-h.t
  if not valid(h.a) then table.remove(s.od.haze,i)
  else local w=math.min(1,k/0.3,(0.3+CFG.nuke_haze+fade-k)/fade)
   if w<=0 and k>0 then h.a.PostProcess.bEnabled=false table.remove(s.od.haze,i) else h.a.PostProcess.BlendWeight=w*w*(3-2*w) h.a.PostProcess.bEnabled=true end
  end
 end
end
local NUKE_TURN=40                        -- degrees per second towards a second target; the game's own guidance gives up on one that is far off the nose
local function nextTarget(s,m,at)         -- the missile's target is gone: the enemy nearest to that place (m.q) among those that a turn at this speed can still reach
 local q,f=X.place(m.q),vec(m.a:GetActorForwardVector()) local e local best,turn=2*CFG.nuke_radius*100,2*m.a.p_CurrentForwardSpeed/math.rad(NUKE_TURN)
 for _,x in ipairs(s.list) do local v=sub(where(x),at) local d,c=len(sub(where(x),q)),dot(unit(v),f) if d<best and alive(x) and c>0.5 and len(v)>turn*math.sqrt(1-math.min(1,c*c)) then e,best=x,d end end
 if e then m.e,m.min,m.rel=e,nil,sub(where(e),at) m.steered=s.now s.count.nukeTurns=s.count.nukeTurns+1 end
end
local function nukeTick(s)
 for i=#s.od.flying,1,-1 do local m=s.od.flying[i]
  if not valid(m.a) or s.now-m.t>CFG.nuke_flight+3 then table.remove(s.od.flying,i)
  else
   local at=vec(m.a:K2_GetActorLocation()) m.at=X.fix(at) if m.e and alive(m.e) and s.now-m.t>0.3 then m.a.t_Target=m.e.u m.a.t_TargetAvail=true end
   if m.e and not alive(m.e) and m.q then nextTarget(s,m,at) end
   if m.e and alive(m.e) then
    m.q=X.fix(where(m.e)) local rel=sub(where(m.e),at) local d=len(rel) if m.rel then m.speed,m.dir=math.min(m.a.p_CurrentForwardSpeed,X.missileTop),vec(m.a:GetActorForwardVector()) X.steer(m,rel,sub(rel,m.rel),s.now-m.steered,NUKE_TURN) m.rel,m.steered=rel,s.now end m.min=math.min(m.min or d,d)
    if s.now-m.t>1 and (d<12000 or m.min<60000 and d>m.min+2000) then m.a:ForceExplosion() end
   end
  end
 end
end

---------------------------------------------------------------- ORS: replaces the STDM. Slugs fall on the target from above
-- The target gets the slugs that destroy it, the next enemies around it (q: its last place) those that are left over. ok: which enemies a slug can still turn to.
local function strikeTarget(s,e,q,ok)
 local due,at,L={},X.place(q),{} for _,g in ipairs(s.od.slugs) do if valid(g.a) then due[g.e]=(due[g.e] or 0)+1 end end
 for _,x in ipairs(s.list) do local d=x==e and -1 or len(sub(where(x),at)) if d<CFG.strike_spread*100 and alive(x) and (not ok or ok(x)) then L[#L+1]={e=x,d=due[x] and math.min(d,0) or d} end end   -- those that have some already come before the rest
 table.sort(L,function(a,b) return a.d<b.d end) for _,x in ipairs(L) do if (due[x.e] or 0)*CFG.strike_damage<x.e.a.g_Health then return x.e end end return L[1] and L[1].e
end
local function strike(s,e,n)              -- n: only so many slugs, without the flash and sound of a launch
 local at=e and where(e) or along(vec(s.pawn:K2_GetActorLocation()),select(2,nose(s)),300000)
 local top,count=CFG.strike_height*100,n or CFG.strike_slugs s.count.strikes=s.count.strikes+1 s.busy=math.max(s.busy,s.now+2+count*0.15+top/X.slugSpeed) s.far=math.max(s.far,s.busy) local q={e=e,at=X.fix(at)}   -- shared by the strike's slugs: the target and its last place
 if not n then X.flash({X=at.X,Y=at.Y,Z=at.Z+top},4,1.2) X.sound('charge',1,1.2) end
 for i=1,count do X.later(0.6+i*0.15,function()
  if e and alive(e) then q.at=X.fix(where(e)) end local e=e and strikeTarget(s,e,q.at) local at=e and where(e) or X.place(q.at)
  local r=X.randomDir() local from={X=at.X+r.X*4000,Y=at.Y+r.Y*4000,Z=at.Z+top}
  local a=X.slug(from,unit(sub(e and X.meet(e,from,X.slugSpeed) or at,from)),CFG.strike_damage,math.max(5,top/X.slugSpeed+1)) X.noTrace(a) OD.splitSlug(s,a,from,nil,top/X.slugSpeed+2)
  if e then s.od.slugs[#s.od.slugs+1]={a=a,e=e,q=q,t=s.now+top/X.slugSpeed+0.5} end
 end) end
end
local function strikeTick(s)              -- the slugs keep correcting on the way down, or a turning fighter would never be hit
 for i=#s.od.slugs,1,-1 do local g=s.od.slugs[i] if alive(g.q.e) then g.q.at=X.fix(where(g.q.e)) end
  if valid(g.a) and s.now<=g.t and not alive(g.e) then   -- its target is gone: another one, if that lies within 60 degrees of its course
   local p,f=vec(g.a:K2_GetActorLocation()),vec(g.a:GetActorForwardVector()) local e=strikeTarget(s,nil,g.q.at,function(x) return dot(unit(sub(where(x),p)),f)>0.5 end)
   if e then g.e,g.t=e,s.now+len(sub(where(e),p))/X.slugSpeed+0.5 s.busy,s.far=math.max(s.busy,g.t),math.max(s.far,g.t) s.count.strikeTurns=s.count.strikeTurns+1 end
  end
  if s.now>g.t or not valid(g.a) or not alive(g.e) then table.remove(s.od.slugs,i)
  else local p=vec(g.a:K2_GetActorLocation()) local d=sub(where(g.e),p) if len(d)>15000 then d=unit(sub(X.meet(g.e,p,X.slugSpeed),p)) g.a:K2_SetActorRotation(rot(d),true) g.a.PenetrateImmunity=X.pierces(p,d) end end
 end
end
local function standardMissile(s,m)        -- a launched STDM is taken away and its target gets the strike
 s.far=math.max(s.far,s.now+1) X.refresh(true) local u=m.t_Target local e=m.t_TargetAvail==true and valid(u) and s.by[u:GetAddress()] or X.current()
 if not e or e.d>CFG.strike_range*100 then e=X.inFront(1,30,CFG.strike_range*100)[1] end X.takeAway(m) strike(s,e)
end
local function launchTick(s) if CFG.orbital_strike then X.launches(1,function(m) standardMissile(s,m) end) end if CFG.eubm and s.fourth then X.launches(4,function(m) nuke(s,m) end) end end

---------------------------------------------------------------- gun and beam: which enemy they bend to
local function angle(a,b) return math.acos(math.max(-1,math.min(1,dot(unit(a),b)))) end
local function aim(s,from,f,far,cone,at,peek)  -- the one nearest to the nose f within `cone` degrees and `far` metres. at(e): where to point for it; peek: only a look, which leaves the target that is held as it is
 local o=s.od if not CRIMSON.aim then if not peek then o.aim=nil end return end   -- aim assist off: everything goes where the nose points
 local best,bd,d cone=math.rad(cone) local keep=s.now-(o.aimed or -9)<0.3 and o.aim
 local sight,circle=s.pawn.Gunsight if at and valid(sight) and sight:IsVisible() then circle=X.current() end   -- the game's lead circle, which the pilot lays over the selected target, is made for the stock shells, which are half as fast: doing so counts as aiming at that target too
 for _,e in ipairs(s.list) do if alive(e) then local v=sub(where(e),from) if len(v)<far*100 then local a,w=angle(v,f),v
  if at and (a<math.max(cone*4,0.5) or e==circle) then w=sub(at(e),from) a=math.min(a,angle(w,f),e==circle and angle(sub(vec(sight:K2_GetComponentLocation()),from),unit(v)) or 9) end
  if a<cone then if e==keep then a=a-math.rad(CFG.beam_hold) end if not bd or a<bd then best,bd,d=e,a,unit(w) end end end end end
 if not peek then o.aim,o.aimed=best,s.now end return best,d     -- the target it burns already wins by beam_hold degrees
end

---------------------------------------------------------------- gun: without the beam, the game's own shells fly faster and flat, lead the target and come from more barrels
local BARRELS={{260,190,-20},{260,-190,-20},{120,330,-20},{120,-330,-20}}   -- beside the two ports of the nose, in the aircraft's axes
-- With the aim assist off the shells keep the game's own speed and drop, for which its lead circle is made.
local function stockSpeed(s) return 101000+s.pawn['p_Current forward speed'] end
local MIDDLE={260,0,-70}                   -- under the nose: the last barrel of an odd number, so that the burst stays even
function OD.gun(s,a)                      -- a: the shell that the game has just fired from one of the two ports
 s.busy=math.max(s.busy,s.now+1) X.refresh() local o=s.od local p,f=nose(s) local from=vec(a:K2_GetActorLocation()) local free=not CRIMSON.aim local speed=free and stockSpeed(s) or CFG.gun_speed*100
 local e,d=aim(s,from,f,CFG.gun_range,CFG.gun_assist,function(x) return X.meet(x,from,speed) end) d=d or f
 local at=e and along(from,d,len(sub(where(e),from))) or along(p,f,math.max(CFG.gun_range,1000)*100)   -- where the barrels converge
 local pierce=o.over and X.pierces(from,d,speed,nil,free) or false
 local function set(b) b.g_BaseDamage=CFG.gun_damage*(o.over and CFG.overload_power or 1) b.PenetrateImmunity=pierce if free then if b~=a then b.ProjectileSpeed=speed*0.036 end else b.ProjectileSpeed=CFG.gun_speed*3.6 b.Drop=false end end
 set(a) if not free then a.ProjectileSpeed=(speed-s.pawn['p_Current forward speed'])*0.036 end   -- the game adds the aircraft's own speed to its shell, not to those that the script adds
 a:K2_SetActorRotation(rot(unit(sub(at,from))),true) s.count.shells=s.count.shells+1 if #s.spheres>0 then OD.splitSlug(s,a,from,true) end   -- one shell of the burst: they fly together
 local n=now(s,'gun_barrels') if n<2 then return end
 local r=vec(s.pawn.ThirdPersonModel:GetRightVector()) local side=dot(sub(from,p),r)   -- the other port, then the barrels beside them
 for i=1,math.min(n-1,1+#BARRELS) do local m=i==1 and along(from,r,-2*side) or world(s,n%2==1 and i==n-1 and MIDDLE or BARRELS[i-1]) X.shell(m,unit(sub(at,m)),set) s.count.shells=s.count.shells+1 end
end
local function gunTick(s)                 -- an overload uses no ammunition
 local o=s.od if X.has('beam') then return end
 if o.over then o.rounds=o.rounds or s.pawn.GunAmmo s.pawn.GunAmmo=math.max(2,o.rounds) elseif o.rounds then s.pawn.GunAmmo=o.rounds o.rounds=nil end   -- 2: a shot must not take it to 0, which ends the game's burst
end

---------------------------------------------------------------- Cordium beam: replaces the gun
local function perBar(s) return s.full/750 end   -- overload_cost and kill_health are meant for a bar of 750: with a smaller one an overload lasts as long and a kill fills the same share of it
local function floorOf(s) return math.max(math.min(1,0.2*s.full),CFG.overload_floor*s.full) end   -- the health at which an overload ends
local function reach(s) return s.od.over and CFG.overload_range or CFG.beam_range end
local function beamOff(s,at_once)         -- it fades within 0.15 s
 local o=s.od local b=o.beam o.beam=nil if not valid(b) then return end if at_once then b:K2_DestroyActor() return end
 b:SetLifeSpan(0.5) o.pulses[#o.pulses+1]={b=b,stop=s.now+0.15,fade=0.15,far=reach(s),width=b.BeamWidth}
end
function OD.shell(s,a)                    -- the stock gun still fires, which tells when the trigger is held; its shells are removed
 a.g_BaseDamage=0 a:SetActorHiddenInGame(true) a:SetLifeSpan(0.01) s.od.trigger=s.pawn:GetGameTimeSinceCreation()   -- s.now is the last tick's time, too old at a very low frame rate
end
-- A beam, a shell of the gun or a railgun slug of any weapon that crosses an open Cordium sphere splits there: short beams jump from the sphere to the nearest enemies around it. Those inside any open sphere burn already. In an overload twice as many jump, and the beam also jumps on from the enemies it burns.
local function jump(s,lit,far,burning)    -- lit: the spheres or enemies it jumps from, {q=sphere or {kind='enemy',a=actor}, at=place, r=radius, n=0}; far: how far; burning: enemies left out
 local o=s.od far=far or CFG.split_range local most=CFG.split_targets*(o.over and 2 or 1)
 local L,open={},{} for _,q in ipairs(s.spheres) do local r=valid(q.a) and X.sphereRadius(q) or 0 if r>0 then open[#open+1]={at=vec(q.a:K2_GetActorLocation()),r=r} end end
 local function burns(e) for _,o in ipairs(open) do if X.off(e,o.at,o.r)<o.r then return true end end end
 for _,e in ipairs(s.list) do if alive(e) then local best,bd for _,l in ipairs(lit) do local x=len(sub(where(e),l.at)) if x<far*100 and (not bd or x<bd) then best,bd=l,x end end if best and not burns(e) and not (burning and burning[e]) then L[#L+1]={e=e,l=best,d=bd} end end end
 table.sort(L,function(a,b) return a.d<b.d end)
 for _,x in ipairs(L) do local l=x.l if l.n<most then l.n=l.n+1
 local b=pulse(s,l.at,where(x.e),6,0.25,0.3,0.15,{l.q,x.e}) tint(b,hue(s)) if X.hurt(x.e,CFG.split_damage,true) then s.count.splitHits=s.count.splitHits+1 X.burst(where(x.e),1) end end end
end
local beamHit
local function beamWall(s,from,d,old,dt)     -- the beam against missiles: whatever it has swept over or has flown through it since the last tick, when it left from old[1] in the direction old[2]
 local near,far=1500+1500*s.od.width,reach(s)*100 local from0,d0=old and X.place(old[1]) or from,old and old[2] or d
 s.count.burnt=s.count.burnt+destroyMissiles(s,function(p,m)
  local was=old and along(p,vec(m:GetActorForwardVector()),-dt*math.min(m.p_CurrentForwardSpeed,X.missileTop)) or p   -- where the missile was one tick ago
  local v,w=sub(p,from),sub(was,from0) local k,k0=dot(v,d),dot(w,d0) local t0,t1=0,1   -- k, k0: how far along the beam it is, and was. t0 to t1: the part of the tick in which it is between the beam's two ends
  for _,q in ipairs{{k0,k},{far-k0,far-k}} do local x,y=q[1],q[2] if x<=0 and y<=0 then return false elseif x<=0 then t0=math.max(t0,x/(x-y)) elseif y<=0 then t1=math.min(t1,x/(x-y)) end end if t0>t1 then return false end
  local a=along(w,d0,-k0) local step=sub(along(v,d,-k),a) local q=dot(step,step)   -- a: from the beam to the missile one tick ago, a+step: the same now
  return len(along(a,step,q>0 and math.max(t0,math.min(t1,-dot(a,step)/q)) or t1))<near end)
end
local function beamEnd(s)                 -- with the damage that is still due
 local o=s.od if not o.beam then return end if o.burn>0 and o.last then X.refresh() beamHit(s,X.place(o.last[1]),o.last[2],o.burn) end o.burn=0 beamOff(s)
end
function beamHit(s,from,d,seconds)          -- the damage of a time of burning, to every enemy along the line, up to 30 m from it at width 1 and 60 at 3
 local o=s.od local near,show=1500+1500*o.width,s.now>=o.spark if show then o.spark=s.now+0.3 end local lit,burning={},{}
 for _,e in ipairs(s.list) do if alive(e) then if X.pass(e,from,d,reach(s)*100,near)<near then
  burning[e]=true if #lit<2 then lit[#lit+1]={q={kind='enemy',a=e.a},at=where(e),r=0,n=0} end
  if X.hurt(e,now(s,'beam_damage')*seconds) then s.count.beamHits=s.count.beamHits+1 if show then X.burst(where(e),1) end end end end end
 if o.over and #lit>0 and s.now>=o.arc then o.arc=s.due(o.arc,CFG.split_reload) jump(s,lit,CFG.overload_arc,burning) end
end
local function split(s,from,d)            -- the beam: again and again while it is in a sphere
 local o=s.od if not X.has('splitting') or s.now<o.split then return end local lit={}
 for _,q in ipairs(s.spheres) do local r=valid(q.a) and X.sphereRadius(q) or 0 if r>0 then
  local at=vec(q.a:K2_GetActorLocation()) local v=sub(at,from) local k=math.max(0,math.min(reach(s)*100,dot(v,d))) if len(along(v,d,-k))<r then lit[#lit+1]={q=q,at=at,r=r,n=0} end end end
 if #lit>0 then o.split=s.due(o.split,CFG.split_reload) jump(s,lit) end
end
function OD.splitSlug(s,a,from,many,life) if X.has('splitting') then s.od.rails[#s.od.rails+1]={a=a,at=X.fix(from),stop=s.now+math.max(16,life or 0),hit={},many=many} end end   -- many: one of the 45 of a railgun sphere salvo, or a shell of the gun
local function railTick(s)                -- a slug: once per sphere, as it flies in; of the many slugs of a salvo, and of the gun's shells, one every split_reload seconds. g.at: its place at the last tick
 for i=#s.od.rails,1,-1 do local g=s.od.rails[i] if s.now>g.stop or not valid(g.a) then table.remove(s.od.rails,i)
  else local from,to=X.place(g.at),vec(g.a:K2_GetActorLocation()) g.at=X.fix(to) local way=sub(to,from) local w=dot(way,way)
   if w>0 then for _,q in ipairs(s.spheres) do local r=valid(q.a) and not g.hit[q] and X.sphereRadius(q) or 0 if r>0 then
    local at=vec(q.a:K2_GetActorLocation()) local v=sub(at,from) local k=math.max(0,math.min(1,dot(v,way)/w)) if len(along(v,way,-k))<r then g.hit[q]=true if not g.many or s.now>=(q.split or 0) then if g.many then q.split=s.due(q.split or 0,CFG.split_reload) end s.count.splits=s.count.splits+1 jump(s,{{q=q,at=at,r=r,n=0}}) end end end end end   -- w=0: it lies on the ground
  end
 end
end
local function drawn(width) return 0.36+0.16*width end   -- how wide the beam looks from outside: 0.52 in phase 1, 0.84 in phase 4, 1.08 in an overload; at 1.3 it would show on both sides of the nose. It is drawn from inside the nose, which hides the flat end of its strip; from the cockpit, so close to it, it would fill the view and is drawn narrower
local function beamTick(s,dt)
 if not X.has('beam') then return end local o=s.od
 if s.now-o.trigger<0.25 and (o.over or not o.empty and o.charge>0) then
  if o.over then o.burn=o.burn+dt*CFG.overload_power
  else local full=math.max(now(s,'beam_seconds'),0.01) local spent=math.min(dt/full,o.charge) o.charge=o.charge-spent o.burn=o.burn+spent*full end s.busy=math.max(s.busy,s.now+1) X.refresh()
  local p,f=nose(s) local from=along(p,f,1500) local e,d=aim(s,from,f,reach(s),CFG.beam_assist) d=d or f
  local width,colour=now(s,'beam_width')*(o.over and 1.5 or 1),hue(s) if o.beam and (o.width~=width or o.hue~=colour) then beamOff(s) end
  local old=valid(o.beam) and o.last if not valid(o.beam) then o.width,o.hue=width,colour o.beam=pulse(s,from,along(from,d,reach(s)*100),drawn(width)) attach(s,o.beam,e~=nil) o.onto=e~=nil tint(o.beam,colour,0) end   -- without the glow: as a bead it would stand before the nose
  if o.onto~=(e~=nil) then o.onto=e~=nil o.beam.RootComponent:SetAbsolute(false,o.onto,false) end
  beamWall(s,from,d,old,dt) o.last={X.fix(from),d}
  local near=len(sub(eye(s) or p,from))/3740   -- the camera's distance, 1 = the outside view's
  o.beam:K2_SetActorLocationAndRotation(along(from,d,-700),face(s,from,d),false,{},true) o.beam:SetLifeSpan(1)
  o.beam.BeamWidth=drawn(width)*(near<0.6 and near/2 or math.min(1,near))*(o.over and 1 or 0.5+0.5*math.min(1,o.charge/0.2))   -- narrower over the last fifth of the charge: it is about to end
  if o.burn>=0.1 then beamHit(s,from,d,o.burn) o.burn=0 end   -- o.burn: seconds of burning whose damage is still due
  split(s,from,d)
 else
  beamEnd(s)
  if s.now-o.trigger>0.5 then o.charge=math.min(1,o.charge+dt/now(s,'beam_recharge')) end
 end
 -- the gun's ammunition count shows the charge; after a full discharge the gun stays empty until a fifth is back
 if o.charge<=0 then o.empty=true elseif o.charge>=0.2 then if o.empty then X.sound('charge',0.3,1.7) end o.empty=false end
 s.pawn.GunAmmo=o.over and math.max(1,math.ceil(100*(s.hp-floorOf(s))/(s.full-floorOf(s)))) or o.empty and 0 or math.ceil(o.charge*100)   -- in an overload: the health that is left for it
end

---------------------------------------------------------------- the nose symbol of the HUD turns amber while the beam or the gun would hit something: an enemy is within its reach and its few degrees of the nose
local AMBER={R=9,G=0.2,B=1,A=1}   -- the symbol's picture is green, so its red needs far more than 1
local function mark(s,on)
 local o,c=s.od,s.pawn.HorizonWidget if on==(o.mark~=nil) or not valid(c) then return end local ui=c:GetUserWidgetObject() local i=valid(ui) and ui.Image_46 if not i or not valid(i) then return end
 local q=i.ColorAndOpacity local was=o.mark o.mark=on and {R=q.R,G=q.G,B=q.B,A=q.A} or nil i:SetColorAndOpacity(on and AMBER or was)
end
local function markTick(s)
 local o=s.od if s.now<o.look then return end o.look=s.now+0.1 local beam=X.has('beam') if not o.over and (beam and o.empty or not beam and s.pawn.GunAmmo<=0) then return mark(s,false) end   -- it cannot fire now
 X.refresh() local far=beam and reach(s) or CFG.gun_range local near=false
 for _,e in ipairs(s.list) do if e.d<far*130 then near=true break end end if not near then o.look=s.now+0.5 return mark(s,false) end s.busy=math.max(s.busy,s.now+0.6)   -- nobody near: the next look, which scans all units, can wait
 local p,f=nose(s) local from=along(p,f,beam and 1500 or 0) local hit=aim(s,from,f,far,beam and CFG.beam_assist or CFG.gun_assist,not beam and function(x) return X.meet(x,from,CFG.gun_speed*100) end or nil,true)~=nil
 if not hit then local r=beam and 1500+1500*now(s,'beam_width')*(o.over and 1.5 or 1) or 3000 local speed=CRIMSON.aim and CFG.gun_speed*100 or stockSpeed(s) for _,e in ipairs(s.list) do if alive(e) then local d
  if beam or CRIMSON.aim and X.hull(e) then d=X.pass(e,from,f,far*100,r)
  else local v=sub(X.meet(e,from,speed),from) local fall=CRIMSON.aim and 0 or 1800*(len(v)/speed)^2   -- fall: by which a stock shell has dropped when it gets there
   if X.hull(e) then d=X.pass(e,from,unit({X=f.X*len(v),Y=f.Y*len(v),Z=f.Z*len(v)-fall}),far*100,r) else v.Z=v.Z+fall local k=dot(v,f) d=k>0 and k<far*100 and len(along(v,f,-k)) or r end end if d<r then hit=true break end end end end   -- straight ahead, without bending: the width of the beam close by, and the sides of a ship
 mark(s,hit)
end

---------------------------------------------------------------- sentinels: beams from the fin tips and wing tips that shoot down missiles and hit close enemies. Without them, flak does both, more weakly
local THREAT={AAD_C=true,SR_C=true,XMA_C=true,HISM_C=true,QAAM_C=true,SAAM_C=true,HVSM_C=true,MSSL_C=true}
function OD.spawned(s,a,n)                -- called for every actor that appears in the mission
 if n=='BP_Nuke_CR_C' then return OD.explosion(s,a) end
 if (n:find('^MISSILE') or THREAT[n]) then s.od.idle[#s.od.idle+1]=a end
end
-- o.idle: missiles still on their launchers. o.threats: enemy missiles in flight.
function OD.missiles(s)                   -- fills the lists with the missiles that are there already
 s.od.idle,s.od.threats={},{} for _,m in ipairs(FindAllOf('MISSILE_BASE_C') or {}) do if valid(m) then OD.spawned(s,m,m:GetClass():GetFName():ToString()) end end
end
function sortMissiles(s)
 local o=s.od for i=#o.idle,1,-1 do local m=o.idle[i]
  if not valid(m) then table.remove(o.idle,i) elseif m.s_launched then table.remove(o.idle,i) if m.g_Team~=s.pawn.g_Team then o.threats[#o.threats+1]=m end end
 end
end
local function sentinelTick(s)
 local o=s.od
 if s.now<o.watch then return end o.watch=s.now+0.05
 sortMissiles(s)
 local here=vec(s.pawn:K2_GetActorLocation()) local near local n=X.has('sentinels') and math.min(math.floor(now(s,'sentinel_count')),#s.od.guns) or 0 local guns=n>0 local far=(guns and CFG.sentinel_defence or CFG.flak_guard_range)*100
 for i=#o.threats,1,-1 do local m=o.threats[i]
  if not valid(m) then table.remove(o.threats,i) elseif not m.s_launched then table.remove(o.threats,i) o.idle[#o.idle+1]=m
  else local u=m.t_Target if valid(u) and u:GetAddress()==s.unit:GetAddress() then local d=len(sub(vec(m:K2_GetActorLocation()),here)) if d<far and (not near or d<near.d) then near={m=m,d=d} end end end
 end
 if near then o.hunt=math.max(o.hunt,s.now) end   -- an attack that a missile holds up is not made up for afterwards
 if not guns then   -- the flak guard: a burst at the missile, which also stops those close to it
  if near and X.has('flak_guard') and s.now>=o.flakAt then o.flakAt=s.now+now(s,'flak_guard_reload')/(s.haste or 1) local at=vec(near.m:K2_GetActorLocation()) flame(s,at,true)
   s.count.intercepts=s.count.intercepts+destroyMissiles(s,function(p) return len(sub(p,at))<=CFG.flak_radius*100 end)
  elseif not near and X.has('flak_guard') and CFG.flak_guard_damage>0 and s.now>=o.hunt then   -- without a missile to stop: at the nearest enemy, at the same rate
   X.refresh() local e,best local f=select(2,nose(s)) for _,x in ipairs(s.list) do local v=sub(where(x),here) local d=len(v) if d<far and alive(x) then if dot(v,f)<0 then d=d*0.5 end if not best or d<best then e,best=x,d end end end   -- pursuers first, as with the sentinels
   if not e then o.hunt=s.now+(s.now<s.busy and 0.1 or 0.5) return end
   o.hunt=s.due(o.hunt,now(s,'flak_guard_reload')/(s.haste or 1)) s.busy=math.max(s.busy,s.now+1) local at,R=where(e),CFG.flak_radius*100 flame(s,at,true)
   for _,x in ipairs(s.list) do if alive(x) and (x==e or X.off(x,at,R)<R) and X.hurt(x,CFG.flak_guard_damage,true) then s.count.flakHits=s.count.flakHits+1 end end
  end return end
 local far,reload,defence=CFG.sentinel_range,now(s,'sentinel_reload'),now(s,'sentinel_defence_reload') if o.over then far,reload,defence=CFG.overload_sentinel_range,CFG.overload_sentinel_reload,CFG.overload_sentinel_reload end
 local turn=o.turn for j=1,n do local i=(turn+j-1)%n+1 local q=o.guns[i]   -- begins with the gun after the one that fired last, so that none waits longer than the others
  if near and s.now>=q.guard then q.guard=s.now+defence local at=vec(near.m:K2_GetActorLocation())
   sentinelBeam(s,q,nil,at) for k,m in ipairs(o.threats) do if m==near.m then table.remove(o.threats,k) break end end near.m.g_BaseDamage=0 near.m:ForceExplosion() s.count.intercepts=s.count.intercepts+1 near=nil
  elseif s.now>=q.fire and s.now>=o.gap then local wait=reload q.e=nil   -- one after the other, not all at once
   X.refresh() local e local best=2*far*100 local f=select(2,nose(s))
   for _,x in ipairs(s.list) do local v=sub(where(x),here) local d=len(v) if d<far*100 and alive(x) then if dot(v,f)<0 then d=d*0.5 end   -- pursuers count as half as far away: the other weapons cannot reach them
    local k=0 for j=1,n do if o.guns[j].e==x then k=k+1 end end if k>1 then d=d+far*100 end if d<best then e,best=x,d end end end   -- two on the nearest enemy, the next two on another one if there is one
   if not e then o.gap=s.now+(s.now<s.busy and 0.05 or 0.5)   -- nobody in range: the guns stay ready and look again, less often while every look scans all units
    for j=1,n do o.guns[j].fire=math.max(o.guns[j].fire,s.now) end   -- without an extra shot for the time they waited
   else o.turn=i q.e,q.fire=e,s.due(q.fire,wait) o.gap=s.now+wait/n/2 s.busy=math.max(s.busy,s.now+1) sentinelBeam(s,q,e) X.hurt(e,CFG.sentinel_damage,true) s.count.sentinel=s.count.sentinel+1 end
  end
 end
end

---------------------------------------------------------------- phase change: a shock wave destroys the enemy missiles around the aircraft and hurts close enemies
local function shockTick(s)
 local o=s.od if not o.shock then return end local far,damage,strong=CFG.shock_damage_radius,CFG.shock_damage,o.shock=='strong' if strong then far,damage=CFG.trade_shock_radius,CFG.trade_shock_damage end o.shock=nil o.charge=1 o.empty=false if X.has('beam') and not o.over then s.pawn.GunAmmo=100 end if not CFG.shock_wave then return end
 local here=vec(s.pawn:K2_GetActorLocation()) local n,h=clearMissiles(s,here,CFG.shock_radius*100),0
 for _,up in ipairs{8000,-8000} do ring(s,nil,up,(strong and far or CFG.shock_radius)*100,strong and 9 or 6,0.7,0.7,0.3,strong and STRONG or WAVE,up>0 and X.cfg.sound_volume or 0) end   -- one above, one below: a ring at the aircraft's own height would show as a line on the horizon, and nobody would see it grow
 if strong then X.later(0.6,function() local c=vec(s.pawn:K2_GetActorLocation()) for i=1,12 do local a=math.pi*i/6 X.burst({X=c.X+far*100*math.cos(a),Y=c.Y+far*100*math.sin(a),Z=c.Z},3) end end) end   -- explosions where its damage ends
 X.refresh(true) for _,e in ipairs(s.list) do if alive(e) and X.off(e,here,far*100)<far*100 and X.hurt(e,damage) then X.burst(where(e),1) h=h+1 end end
 s.count.shocked=s.count.shocked+n X.log(string.format('shock wave: %d missiles destroyed, %d enemies hit',n,h))
end

---------------------------------------------------------------- overload: in the last phase the next-phase key burns the last health bar for everything the aircraft has
local LEAST=3                             -- seconds that an overload lasts at least, and needs health for
local function enough(s) return s.hp>floorOf(s) and s.hp>=floorOf(s)+LEAST*CFG.overload_cost*perBar(s) end
local function agile(s,on)                 -- an overload's faster turns and stronger engine. The game takes the turn rate from CurrentTurnSpeed, which is three times OriginalTurnSpeed while the AoA limiter is in action and climbs back to that after it
 local o,p=s.od,s.pawn if (o.stock~=nil)==on then return end local q=o.stock or {p.OriginalTurnSpeed,p.l_Acceleration} o.stock=on and q or nil
 local turn=q[1]*(on and math.max(0.1,CFG.overload_turn) or 1) p.CurrentTurnSpeed=p.CurrentTurnSpeed*turn/p.OriginalTurnSpeed p.OriginalTurnSpeed=turn p.l_Acceleration=q[2]*(on and CFG.overload_thrust or 1)
end
local function overload(s,on)
 local o=s.od if on==(o.over or false) or on and not (o.offer and enough(s)) or not on and s.hp>floorOf(s) and s.now-o.since<LEAST then return end
 beamEnd(s) o.over=on if on then o.since,o.rain=s.now,s.now end X.guard('agility',agile,s,on) X.haste(on and math.max(1,CFG.overload_haste) or 1,on,on and math.max(1,CFG.overload_missile_haste) or 1) o.shock=true
 if on then X.show() X.sound('boom',1,0.6) X.sound('charge',1,0.6) else o.canEnd=false o.again=s.now+CFG.overload_reload X.sound('boom',1,1.2) end
 X.log(on and 'overload' or string.format('overload over after %.1f s',s.now-o.since))
end
local function killTick(s)                -- in the last phase the units you destroy give health, by the game's own count and score. Every bar that a boss loses counts as a unit worth 3000 points
 local o=s.od if not valid(o.game) then o.game=FindFirstOf('WingmanInstance_C') if not valid(o.game) then return end end
 local k,p=o.game.STAT_KillsTemp,o.game.AccumulatedScore if s.last and o.kills and k>o.kills and p>o.points and s.hp>0 then local h=math.min(s.full,s.hp+(p-o.points)*CFG.kill_health*perBar(s)) s.count.healed=s.count.healed+h-s.hp s.hp=h end
 o.kills,o.points=k,p
end
local function overloadTick(s,dt)
 local o=s.od local floor=floorOf(s) s.last=s.phase==#X.cfg.phase_health
 local able=not o.over and #X.cfg.next_phase_keys>0 and CFG.overload_power>0 and s.last and enough(s) o.offer=able and s.now>=o.again o.wait=able and not o.offer and o.again-s.now or nil o.canEnd=o.over and s.now-o.since>=LEAST
 local cost=CFG.overload_cost*perBar(s) local need=math.max(math.ceil(100*(floor+LEAST*cost)/s.full),math.floor(100*floor/s.full)+1) o.need=s.last and not o.over and not able and #X.cfg.next_phase_keys>0 and CFG.overload_power>0 and need<=100 and need or nil o.left=o.over and cost>0 and math.min(999,math.max(0,s.hp-floor)/cost) or nil if not o.over then return end   -- for the HUD: the health in percent from which it can start, and the seconds it will go on
 if s.hp>floor then s.hp=math.max(floor,s.hp-CFG.overload_cost*perBar(s)*math.min(dt,s.now-o.since)) end s.count.overload=s.count.overload+dt if s.hp<=floor then return overload(s,false) end
 if CFG.overload_strike>0 and s.now>=o.rain then s.busy=math.max(s.busy,s.now+1) s.far=math.max(s.far,s.now+1) X.refresh(true)   -- slugs from orbit by themselves
  local e=X.current() if not e or e.d>CFG.strike_range*100 then e=X.inFront(1,60,CFG.strike_range*100)[1] end if e then o.rain=s.due(o.rain,CFG.overload_strike) strike(s,e,CFG.overload_strike_slugs) else o.rain=s.now+0.5 end end
end

---------------------------------------------------------------- flak trail: flares leave bursts behind the tail, which hurt pursuers and stop missiles that fly into them
local function flakTick(s)
 local o=s.od
 if o.flares then o.flares=nil
  for i=1,now(s,'flak_bursts') do X.later(i*0.2,function()
   local r=X.randomDir() local at=world(s,{-9000,r.X*2500,r.Y*2500})
   X.spawn('flak',at,{Pitch=0,Yaw=0,Roll=0},1,function(a) a.DamageValue=0 end) o.clouds[#o.clouds+1]={at=X.fix(at),t=s.now+CFG.flak_seconds,hit={},r=CFG.flak_radius*100,damage=CFG.flak_damage} s.busy=math.max(s.busy,s.now+CFG.flak_seconds) s.far=math.max(s.far,s.busy)
  end) end
 end
 if #o.clouds==0 or s.now<(o.flak or 0) then return end o.flak=s.now+0.05
 X.refresh() local L={} for _,e in ipairs(s.list) do if alive(e) then L[#L+1]={e=e,p=where(e),k=e.u:GetAddress(),far=X.hull(e) and e.size or 0} end end
 for i=#o.clouds,1,-1 do local c=o.clouds[i] local R=c.r
  if s.now>c.t then table.remove(o.clouds,i)
  else local at=X.place(c.at)
   for _,q in ipairs(L) do if not c.hit[q.k] then local x,y,z,far=q.p.X-at.X,q.p.Y-at.Y,q.p.Z-at.Z,R+0.0+q.far   -- as a float: the square of a very large integer would overflow
    if x*x+y*y+z*z<far*far and alive(q.e) and (q.far==0 or X.off(q.e,at,R)<R) then c.hit[q.k]=true if X.hurt(q.e,c.damage,c.quiet) then s.count.flakHits=s.count.flakHits+1 if not c.quiet then X.burst(q.p,1) end end end end end
   s.count.intercepts=s.count.intercepts+destroyMissiles(s,function(p) return len(sub(p,at))<R end)
  end
 end
end

function OD.flakBurst(s,e,at)              -- a BML-U missile of Overdrive has gone off at its target e: the burst hurts whoever else is near, or flies into it within the next seconds, and stops missiles
 flame(s,at) if CFG.missile_burst_seconds<=0 or CFG.missile_burst_radius<=0 then return end s.od.clouds[#s.od.clouds+1]={at=X.fix(at),t=s.now+CFG.missile_burst_seconds,hit={[e.u:GetAddress()]=true},r=CFG.missile_burst_radius*100,damage=CFG.missile_burst_damage,quiet=true} s.busy=math.max(s.busy,s.now+CFG.missile_burst_seconds) s.far=math.max(s.far,s.now+CFG.missile_burst_seconds)
end

---------------------------------------------------------------- calls from main.lua
function OD.start(s)
 s.od={haze={},pulses={},flying={},slugs={},trigger=-9,charge=1,burn=0,threats={},idle={},watch=0,guns={{at={-1017,411,280},fin=true,guard=0,fire=0},{at={-1017,-411,280},fin=true,guard=0,fire=1},{at={-568,925,14},guard=0,fire=0},{at={-568,-925,14},guard=0,fire=0}},gap=0,turn=0,wall=0,flakAt=0,hunt=0,split=0,arc=0,look=0,again=0,overload=overload,spark=0,clouds={},rails={},smoke={},puffs=0,puff=0,flakBurst=OD.flakBurst,splitSlug=OD.splitSlug,launch=launchTick}
 for _,k in ipairs{'nukes','nukeHits','strikes','beamHits','intercepts','sentinel','shocked','flakHits','strikeTurns','splitHits','overload','healed','blasted','nukeTurns','splits','shells','burnt','flames'} do s.count[k]=0 end
 X.guard('missile list',OD.missiles,s)
 local name,about=X.text('ORS'),X.about('Orbital strike','轨道打击')   -- first, so that a failure here leaves the stock weapon as it was
 if X.has('beam') or X.has('sentinels') then s.pawn.g_SelectedModule=CFG.beam_module=='aoa' and 1 or 0 end   -- what this module has on the game's own key: the flares or the AoA limiter, also when the AoA limiter was chosen for the Crimson version and the version changed on Conquest's map
 if CFG.eubm then X.guard('EUBM slot',X.fourthWeapon,'EUBM',{ammo=CFG.nuke_count,reload=CFG.nuke_reload,range=CFG.nuke_range}) else X.guard('sphere slot',X.orbs) end   -- before the launcher change: after it, the game puts the missile into slot 3
 if not CFG.orbital_strike then return end X.guard('ORS launcher',X.oneLauncher,'MSSL') local row=s.pawn.w_WeaponInventory[1] row[X.fields.name]=name row[X.fields.about]=about row[X.fields.range]=CFG.strike_range row[X.fields.ammo]=CFG.strike_ammo row[X.fields.reload]=CFG.strike_reload s.armed[1]=true
end
function OD.tick(s,dt) X.guard('launch',launchTick,s) X.guard('EUBM',nukeTick,s) X.guard('blast screen',hazeTick,s) X.guard('ORS',strikeTick,s) X.guard('kills',killTick,s) X.guard('overload',overloadTick,s,dt) X.guard('beam',beamTick,s,dt) X.guard('gun',gunTick,s) X.guard('slugs',railTick,s) X.guard('nose symbol',markTick,s) X.guard('sentinels',sentinelTick,s) X.guard('sphere wall',sphereWall,s) X.guard('shock wave',shockTick,s) X.guard('fading',pulseTick,s) X.guard('flak trail',flakTick,s) X.guard('smoke',smokeTick,s) end
-- The aircraft is gone: without the script an EUBM would explode with the game's lasting orange screen and jammer, and a blast's screen would stay.
function OD.endFlak(s) for _,q in ipairs(s.od.smoke) do if valid(q.c) then q.c:K2_DestroyComponent(q.c) end end s.od.smoke={} s.od.puffs=0 end   -- also when the mission is left: the effects would outlive it
function OD.endBlasts(s)
 for _,h in ipairs(s.od.haze) do if valid(h.a) then h.a.PostProcess.bEnabled=false end end
 for _,m in ipairs(s.od.flying) do if valid(m.a) then m.a:K2_DestroyActor() end end
 if CFG.eubm and s.fourth and valid(s.pawn) then s.pawn.WeaponArray4:ForEach(function(_,x) local w=x:get() if valid(w) and w.WeaponFired and valid(w.MissileRef) then w.MissileRef:K2_DestroyActor() end end) end   -- one that still falls: it is listed when its engine starts
 s.od.haze,s.od.flying={},{}
end
function OD.stop(s) beamOff(s,true) if valid(s.pawn) then mark(s,false) end for _,p in ipairs(s.od.pulses) do if valid(p.b) then p.b:K2_DestroyActor() end end s.od.pulses={} if s.od.over and valid(s.pawn) then agile(s,false) X.haste(1) end end
function OD.report(s) local c=s.count return string.format(', EUBM %d (%d hits, %d missiles), strikes %d, shells %d, beam hits %d, sentinels %d shots, %d missiles stopped, %d by spheres and beam, %d by shock waves, flak hits %d, split beam hits %d, overload %.0f s, %.0f health for kills',c.nukes,c.nukeHits,c.blasted,c.strikes,c.shells,c.beamHits,c.sentinel,c.intercepts,c.burnt,c.shocked,c.flakHits,c.splitHits,c.overload,c.healed) end
return OD
end
