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
local EMBER={R=2.5,G=0.7,B=0.1,A=1}       -- the circle around the EUBM's blast: close to the blast's own colour
local RED={R=14,G=0,B=0.5,A=1}           -- every beam of an overload, and the stronger shock wave
local W='/Game/ProjectWingman/Blueprints/Weapons/'
X.path.nuke=W..'WeaponProjectiles/Missile/EUBM.EUBM_C'
X.path.beam=W..'Beam/BP_WeaponBeam.BP_WeaponBeam_C'

X.path.shell=W..'WeaponProjectiles/Projectile/Cannon_GP.Cannon_GP_C'
X.path.flak=W..'WeaponProjectiles/Flak/BP_FlakSmall.BP_FlakSmall_C'

local function now(s,name) local v=CFG[name] return type(v)=='table' and v[math.min(s.phase,#v)] or v end   -- a setting with one value per phase
local function nose(s) return vec(s.pawn:K2_GetActorLocation()),vec(s.pawn:GetActorForwardVector()) end
local function world(s,v)                 -- a point given in the aircraft's own axes
 local o,f=nose(s) return along(along(along(o,f,v[1]),vec(s.pawn:GetActorRightVector()),v[2]),vec(s.pawn:GetActorUpVector()),v[3])
end

-- The game draws a beam as two flat strips that cross at a right angle, which shows as a sheet with a fin when the camera sees them unevenly.
-- Rolled until both lie at 45 degrees to the camera, they cover each other and look like one round beam.
local function face(s,from,d)
 local r,c=rot(d),StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerCameraManager(s.pawn,0) if not valid(c) then return r end
 local v,y=sub(vec(c:GetCameraLocation()),from),math.rad(r.Yaw) local right={X=-math.sin(y),Y=math.cos(y),Z=0}
 local up={X=-d.Z*right.Y,Y=d.Z*right.X,Z=d.X*right.Y-d.Y*right.X} r.Roll=math.deg(math.atan(dot(v,right),dot(v,up)))%90+45 return r
end
local function pulse(s,from,to,width,life,volume,fade,gun)   -- a beam between two points. The stock beam takes 3 s to reach its full length: start at the end of that
 local d=sub(to,from) local b=X.spawn('beam',from,rot(d),1,function(a) a.BeamDistance=len(d)/100 a.BeamWidth=width*1.41 a.DamageValue=0 end)   -- 1.41: at 45 degrees a strip looks that much narrower
 b:SetActorEnableCollision(false) b:StartBeam() b.Timeline_1:SetNewTime(2.98) b:K2_SetActorRotation(face(s,from,unit(d)),true) b.DamageValue=0 if gun then gun[3]=X.fix(to) end if life then b:SetLifeSpan(life+0.1) s.od.pulses[#s.od.pulses+1]={b=b,stop=s.now+life,fade=fade,gun=gun,far=len(d)/100,width=width*1.41} end
 if volume then b.S_BeamStart:SetVolumeMultiplier(volume) b.S_BeamNoise_LOOP:SetVolumeMultiplier(volume) end return b
end
local function muzzle(s,q)                -- a sentinel's place on the visible model: the aircraft's root does not follow its attitude
 local m=s.pawn.ThirdPersonModel return along(along(along(vec(m:K2_GetComponentLocation()),vec(m:GetForwardVector()),q.at[1]),vec(m:GetRightVector()),q.at[2]),vec(m:GetUpVector()),q.at[3])
end
local function pulseTick(s)               -- a sentinel's beam stays on its muzzle and its target, one from a sphere on the sphere (gun: {gun or sphere, enemy or nil, its last place}); every pulse fades over its last `fade` seconds
 local L=s.od.pulses for i=#L,1,-1 do local p=L[i] local q=p.gun and p.gun[1]
  if not valid(p.b) then table.remove(L,i) elseif s.now>=p.stop then table.remove(L,i) p.b:K2_DestroyActor()
  else
   if q and (not q.kind or valid(q.a)) then local from=q.kind and vec(q.a:K2_GetActorLocation()) or muzzle(s,q) if p.gun[2] and alive(p.gun[2]) then p.gun[3]=X.fix(where(p.gun[2])) end local d=sub(X.place(p.gun[3]),from) p.far=len(d)/100 p.b:K2_SetActorLocationAndRotation(from,face(s,from,unit(d)),false,{},true) end
   local k=math.max(0.02,math.min(1,(p.stop-s.now)/p.fade)) p.b.BeamWidth=p.width*k p.b.BeamIntensity=k p.b.BeamDistance=p.far/k   -- the intensity dims the flare at the beam's start, but shortens the beam as much
  end
 end
end
local function sentinelBeam(s,q,e,at)     -- at: a place, for a target that is gone at once
 local from=muzzle(s,q) local b=pulse(s,from,e and where(e) or at,0.25,0.3,0.4,0.12,{q,e}) b.RootComponent:K2_AttachToComponent(s.pawn.ThirdPersonModel,FName('None'),1,1,1,false) if at then b:ChangeBeamColor(COLD) elseif s.od.over then b:ChangeBeamColor(RED) end
end
local function ring(s,at,radius,width,life,fade,bursts,color,plain)   -- a level circle of light; bursts: size of the explosions along it; plain: only the line, without the flare at the start of each beam
 local n=12 local function p(i) local a=2*math.pi*i/n return {X=at.X+radius*math.cos(a),Y=at.Y+radius*math.sin(a),Z=at.Z} end
 for i=1,n do local b=pulse(s,p(i),p(i+1),width,life,i==1 and 1 or 0,fade) if color then b:ChangeBeamColor(color) end if plain then local f=b.ChildActor.ChildActor if valid(f) then f:SetActorHiddenInGame(true) end end if bursts then X.burst(p(i),bursts) end end
end

---------------------------------------------------------------- blasts and shock waves destroy the enemy missiles in them
local sortMissiles
local function clearMissiles(s,at,R)      -- returns how many
 sortMissiles(s) local o,n=s.od,0 for i=#o.threats,1,-1 do local m=o.threats[i]
  if valid(m) and m.s_launched and m.g_Team~=s.pawn.g_Team then local p=vec(m:K2_GetActorLocation()) if len(sub(p,at))<R then table.remove(o.threats,i) m.g_BaseDamage=0 m:ForceExplosion() X.burst(p,1) n=n+1 end end
 end return n
end

---------------------------------------------------------------- EUBM: the game's unused nuclear missile. It flies and explodes, but hurts one unit like a normal missile
local function nuke(s,a)                  -- a: the missile the player has just launched from the fourth slot
 local o=s.od s.busy=math.max(s.busy,s.now+CFG.nuke_flight+4) s.far=math.max(s.far,s.busy)   -- its targets stay listed however far the aircraft flies away
 X.refresh(true) local u=a.t_Target local e=a.t_TargetAvail==true and valid(u) and s.by[u:GetAddress()] or X.current()   -- the player's own choice, at any distance
 if not e then e=X.inFront(1,60,CFG.nuke_range*100)[1] end
 a.g_BaseDamage=0 a.MissileLifetime=CFG.nuke_flight a.l_Acceleration=900 o.flying[#o.flying+1]={a=a,e=e,t=s.now,at=X.fix(vec(a:K2_GetActorLocation()))}
 s.count.nukes=s.count.nukes+1
end
local function blast(s,q)                 -- q: the place, as stored by fix()
 X.refresh(true) local at=X.place(q) local R=CFG.nuke_radius*100 local n=0 ring(s,at,R,8,1.6,1.3,nil,EMBER,true)
 local done={} for round=1,2 do        -- the second round is for hulls whose last turret the first one destroyed
  if round==2 then X.refresh(true) end
  for _,e in ipairs(s.list) do local d,k=X.off(e,at,R),e.u:GetAddress() if d<R and not done[k] and alive(e) and X.hurt(e,CFG.nuke_damage*(1-0.7*d/R)) then done[k]=true n=n+1 end end end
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
    m.q=X.fix(where(m.e)) local rel=sub(where(m.e),at) local d=len(rel) if m.rel then X.steer(m,rel,sub(rel,m.rel),s.now-m.steered,NUKE_TURN) m.rel,m.steered=rel,s.now end m.min=math.min(m.min or d,d)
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
 local at=e and where(e) or along(vec(s.pawn:K2_GetActorLocation()),vec(s.pawn:GetActorForwardVector()),300000)
 local top=CFG.strike_height*100 s.count.strikes=s.count.strikes+1 s.busy=math.max(s.busy,s.now+2+CFG.strike_slugs*0.15+top/X.slugSpeed) s.far=math.max(s.far,s.busy) local q={e=e,at=X.fix(at)}   -- shared by the strike's slugs: the target and its last place
 if not n then X.flash({X=at.X,Y=at.Y,Z=at.Z+top},4,1.2) X.sound('charge',1,1.2) end
 for i=1,n or CFG.strike_slugs do X.later(0.6+i*0.15,function()
  if e and alive(e) then q.at=X.fix(where(e)) end local e=e and strikeTarget(s,e,q.at) local at=e and where(e) or X.place(q.at)
  local r=X.randomDir() local from={X=at.X+r.X*4000,Y=at.Y+r.Y*4000,Z=at.Z+top}
  local a=X.slug(from,unit(sub(e and X.lead(from,at,e.v,X.slugSpeed) or at,from)),CFG.strike_damage) X.noTrace(a) OD.splitSlug(s,a,from)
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
  else local p=vec(g.a:K2_GetActorLocation()) local d=sub(where(g.e),p) if len(d)>15000 then d=unit(sub(X.lead(p,where(g.e),g.e.v,X.slugSpeed),p)) g.a:K2_SetActorRotation(rot(d),true) g.a.PenetrateImmunity=X.pierces(p,d) end end
 end
end
local function standardMissile(s,m)        -- a launched STDM is taken away and its target gets the strike
 s.far=math.max(s.far,s.now+1) X.refresh(true) local u=m.t_Target local e=m.t_TargetAvail==true and valid(u) and s.by[u:GetAddress()] or X.current()
 if not e or e.d>CFG.strike_range*100 then e=X.inFront(1,30,CFG.strike_range*100)[1] end X.takeAway(m) strike(s,e)
end
local function launchTick(s) if CFG.orbital_strike then X.launches(1,function(m) standardMissile(s,m) end) end if CFG.eubm and s.fourth then X.launches(4,function(m) nuke(s,m) end) end end

---------------------------------------------------------------- gun and beam: which enemy they bend to
local function aim(s,from,f,far,cone,at)  -- the one nearest to the nose f within `cone` degrees and `far` metres. at(e): where to point for it
 local o=s.od local best,bd,d cone=math.rad(cone) local keep=s.now-(o.aimed or -9)<0.3 and o.aim
 for _,e in ipairs(s.list) do if alive(e) then local v=sub(where(e),from) local a=len(v)<far*100 and math.acos(math.max(-1,math.min(1,dot(unit(v),f)))) or 9
  local w=v if at and a<cone*4 then w=sub(at(e),from) a=math.min(a,math.acos(math.max(-1,math.min(1,dot(unit(w),f))))) end
  if a<cone then if e==keep then a=a-math.rad(CFG.beam_hold) end if not bd or a<bd then best,bd,d=e,a,unit(w) end end end end
 o.aim,o.aimed=best,s.now return best,d     -- the target it burns already wins by beam_hold degrees
end

---------------------------------------------------------------- gun: without the beam, the game's own shells fly faster and flat, lead the target and come from more barrels
local BARRELS={{260,190,-20},{260,-190,-20},{120,330,-20},{120,-330,-20}}   -- beside the two ports of the nose, in the aircraft's axes
local MIDDLE={260,0,-70}                   -- under the nose: the last barrel of an odd number, so that the burst stays even
function OD.gun(s,a)                      -- a: the shell that the game has just fired from one of the two ports
 s.busy=math.max(s.busy,s.now+1) X.refresh() local o=s.od local p,f=nose(s) local from=vec(a:K2_GetActorLocation()) local speed=CFG.gun_speed*100
 local e,d=aim(s,from,f,CFG.gun_range,CFG.gun_assist,function(x) return X.lead(from,where(x),x.v,speed) end) d=d or f
 local at=e and along(from,d,len(sub(where(e),from))) or along(p,f,CFG.gun_range*100)   -- where the barrels converge
 local pierce=o.over and X.pierces(from,d,speed) or false
 local function set(b) b.g_BaseDamage=CFG.gun_damage*(o.over and CFG.overload_power or 1) b.ProjectileSpeed=CFG.gun_speed*3.6 b.Drop=false b.PenetrateImmunity=pierce end
 set(a) a.ProjectileSpeed=(speed-s.pawn['p_Current forward speed'])*0.036   -- the game adds the aircraft's own speed to its shell, not to those that the script adds
 a:K2_SetActorRotation(rot(unit(sub(at,from))),true) s.count.shells=s.count.shells+1
 local n=now(s,'gun_barrels') if n<2 then return end
 local r=vec(s.pawn:GetActorRightVector()) local side=dot(sub(from,p),r)   -- the other port, then the barrels beside them
 for i=1,math.min(n-1,1+#BARRELS) do local m=i==1 and along(from,r,-2*side) or world(s,n%2==1 and i==n-1 and MIDDLE or BARRELS[i-1]) X.shell(m,unit(sub(at,m)),set) s.count.shells=s.count.shells+1 end
end
local function gunTick(s)                 -- an overload uses no ammunition
 local o=s.od if X.has('beam') then return end
 if o.over then o.rounds=o.rounds or s.pawn.GunAmmo s.pawn.GunAmmo=math.max(2,o.rounds) elseif o.rounds then s.pawn.GunAmmo=o.rounds o.rounds=nil end   -- 2: a shot must not take it to 0, which ends the game's burst
end

---------------------------------------------------------------- Cordium beam: replaces the gun
local function floorOf(s) return math.max(1,CFG.overload_floor*s.full) end   -- the health at which an overload ends
local function reach(s) return s.od.over and CFG.overload_range or CFG.beam_range end
local function beamOff(s,at_once)         -- it fades within 0.15 s
 local o=s.od local b=o.beam o.beam=nil if not valid(b) then return end if at_once then b:K2_DestroyActor() return end
 b:SetLifeSpan(0.5) o.pulses[#o.pulses+1]={b=b,stop=s.now+0.15,fade=0.15,far=reach(s),width=b.BeamWidth}
end
function OD.shell(s,a)                    -- the stock gun still fires, which tells when the trigger is held; its shells are removed
 a.g_BaseDamage=0 a:SetActorHiddenInGame(true) a:SetLifeSpan(0.01) s.od.trigger=s.pawn:GetGameTimeSinceCreation()   -- s.now is the last tick's time, too old at a very low frame rate
end
-- A beam, or a railgun slug of any weapon, that crosses an open Cordium sphere splits there: short beams jump from the sphere to the nearest enemies around it. Those inside any open sphere burn already. In an overload twice as many jump, and the beam also jumps on from the enemies it burns.
local function jump(s,lit,far,burning)    -- lit: the spheres or enemies it jumps from, {q=sphere or {kind='enemy',a=actor}, at=place, r=radius, n=0}; far: how far; burning: enemies left out
 local o=s.od far=far or CFG.split_range local most=CFG.split_targets*(o.over and 2 or 1)
 local L,open={},{} for _,q in ipairs(s.spheres) do local r=valid(q.a) and X.sphereRadius(q) or 0 if r>0 then open[#open+1]={at=vec(q.a:K2_GetActorLocation()),r=r} end end
 local function burns(e) for _,o in ipairs(open) do if len(sub(where(e),o.at))<o.r then return true end end end
 for _,e in ipairs(s.list) do if alive(e) then local best,bd for _,l in ipairs(lit) do local x=len(sub(where(e),l.at)) if x<far*100 and (not bd or x<bd) then best,bd=l,x end end if best and not burns(e) and not (burning and burning[e]) then L[#L+1]={e=e,l=best,d=bd} end end end
 table.sort(L,function(a,b) return a.d<b.d end)
 for _,x in ipairs(L) do local l=x.l if l.n<most then l.n=l.n+1
 local b=pulse(s,l.at,where(x.e),6,0.25,0.3,0.15,{l.q,x.e}) if o.over then b:ChangeBeamColor(RED) end if X.hurt(x.e,CFG.split_damage,true) then s.count.splitHits=s.count.splitHits+1 X.burst(where(x.e),1) end end end
end
local beamHit
local function beamEnd(s)                 -- with the damage that is still due
 local o=s.od if not o.beam then return end if o.burn>0 and o.last then beamHit(s,X.place(o.last[1]),o.last[2],o.burn) end o.burn=0 beamOff(s)
end
function beamHit(s,from,d,seconds)          -- the damage of a time of burning, to every enemy along the line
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
function OD.splitSlug(s,a,from,many) if X.has('splitting') then s.od.rails[#s.od.rails+1]={a=a,at=X.fix(from),t=s.now,hit={},many=many} end end   -- many: one of the 45 of a railgun sphere salvo
local function railTick(s)                -- a slug: once per sphere, as it flies in; of the many slugs of a salvo one every split_reload seconds. g.at: its place at the last tick
 for i=#s.od.rails,1,-1 do local g=s.od.rails[i] if s.now-g.t>16 or not valid(g.a) then table.remove(s.od.rails,i)
  else local from,to=X.place(g.at),vec(g.a:K2_GetActorLocation()) g.at=X.fix(to) local way=sub(to,from) local w=dot(way,way)
   if w>0 then for _,q in ipairs(s.spheres) do local r=valid(q.a) and not g.hit[q] and X.sphereRadius(q) or 0 if r>0 then
    local at=vec(q.a:K2_GetActorLocation()) local v=sub(at,from) local k=math.max(0,math.min(1,dot(v,way)/w)) if len(along(v,way,-k))<r then g.hit[q]=true if not g.many or s.now>=(q.split or 0) then if g.many then q.split=s.due(q.split or 0,CFG.split_reload) end s.count.splits=s.count.splits+1 jump(s,{{q=q,at=at,r=r,n=0}}) end end end end end   -- w=0: it lies on the ground
  end
 end
end
local function beamTick(s,dt)
 if not X.has('beam') then return end local o=s.od
 if s.now-o.trigger<0.25 and (o.over or not o.empty and o.charge>0) then
  if o.over then o.burn=o.burn+dt*CFG.overload_power
  else local full=math.max(now(s,'beam_seconds'),0.01) local spent=math.min(dt/full,o.charge) o.charge=o.charge-spent o.burn=o.burn+spent*full end s.busy=math.max(s.busy,s.now+1) X.refresh()
  local p,f=nose(s) local from=along(p,f,1500) local _,d=aim(s,from,f,reach(s),CFG.beam_assist) d=d or f
  local width=now(s,'beam_width')*(o.over and 1.5 or 1) if o.beam and o.width~=width then beamOff(s) end
  if not valid(o.beam) then o.width=width o.beam=pulse(s,from,along(from,d,reach(s)*100),width) o.beam.RootComponent:K2_AttachToComponent(s.pawn.RootComponent,FName('None'),1,1,1,false) if o.over then o.beam:ChangeBeamColor(RED) end end
  o.last={X.fix(from),d} o.beam:K2_SetActorLocationAndRotation(from,face(s,from,d),false,{},true) o.beam:SetLifeSpan(1)
  o.beam.BeamWidth=width*1.41*(o.over and 1 or 0.5+0.5*math.min(1,o.charge/0.2))   -- narrower over the last fifth of the charge: it is about to end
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

---------------------------------------------------------------- sentinels: beams from the fin tips, in phase 4 also from the wing tips, that shoot down missiles and hit close enemies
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
 local here=vec(s.pawn:K2_GetActorLocation()) local near
 for i=#o.threats,1,-1 do local m=o.threats[i]
  if not valid(m) then table.remove(o.threats,i) elseif not m.s_launched then table.remove(o.threats,i) o.idle[#o.idle+1]=m
  else local u=m.t_Target if valid(u) and u:GetAddress()==s.unit:GetAddress() then local d=len(sub(vec(m:K2_GetActorLocation()),here)) if d<CFG.sentinel_defence*100 and (not near or d<near.d) then near={m=m,d=d} end end end
 end
 local n,far,reload,defence=X.has('sentinels') and now(s,'sentinel_count') or 0,CFG.sentinel_range,now(s,'sentinel_reload'),now(s,'sentinel_defence_reload') if o.over then far,reload,defence=CFG.overload_sentinel_range,CFG.overload_sentinel_reload,CFG.overload_sentinel_reload end
 n=math.min(n,#o.guns) local turn=o.turn for j=1,n do local i=(turn+j-1)%n+1 local q=o.guns[i]   -- begins with the gun after the one that fired last, so that none waits longer than the others
  if near and s.now>=q.guard then q.guard=s.now+defence local at=vec(near.m:K2_GetActorLocation())
   sentinelBeam(s,q,nil,at) for k,m in ipairs(o.threats) do if m==near.m then table.remove(o.threats,k) break end end near.m.g_BaseDamage=0 near.m:ForceExplosion() s.count.intercepts=s.count.intercepts+1 near=nil
  elseif s.now>=q.fire and s.now>=o.gap then local wait=reload q.e=nil   -- one after the other, not all at once
   X.refresh() local e local best=2*far*100 local f=vec(s.pawn:GetActorForwardVector())
   for _,x in ipairs(s.list) do local v=sub(where(x),here) local d=len(v) if d<far*100 and alive(x) then if dot(v,f)<0 then d=d*0.5 end   -- pursuers count as half as far away: the other weapons cannot reach them
    local k=0 for j=1,n do if o.guns[j].e==x then k=k+1 end end if k>1 then d=d+far*100 end if d<best then e,best=x,d end end end   -- two on the nearest enemy, the next two on another one if there is one
   if not e then o.gap=s.now+(s.now<s.busy and 0.05 or 0.5)   -- nobody in range: the guns stay ready and look again, less often while every look scans all units
   else o.turn=i q.e,q.fire=e,s.due(q.fire,wait) o.gap=s.now+wait/n/2 s.busy=math.max(s.busy,s.now+1) sentinelBeam(s,q,e) X.hurt(e,CFG.sentinel_damage,true) s.count.sentinel=s.count.sentinel+1 end
  end
 end
end

---------------------------------------------------------------- phase change: a shock wave destroys the enemy missiles around the aircraft and hurts close enemies
local function shockTick(s)
 local o=s.od if not o.shock then return end local far,damage,strong=CFG.shock_damage_radius,CFG.shock_damage,o.shock=='strong' if strong then far,damage=CFG.trade_shock_radius,CFG.trade_shock_damage end o.shock=nil o.charge=1 o.empty=false if X.has('beam') and not o.over then s.pawn.GunAmmo=100 end if not CFG.shock_wave then return end
 local here=vec(s.pawn:K2_GetActorLocation()) local q=X.fix(here) local R=CFG.shock_radius*100 local n,h=clearMissiles(s,here,R),0
 for i=1,3 do local edge=strong and i==2 X.later((i-1)*0.12,function() ring(s,X.place(q),edge and far*100 or R*i/3,6*i,edge and 1 or 0.6,0.4,edge and 3 or nil,strong and RED or nil) end) end   -- the stronger one is red, with explosions where its damage ends
 X.refresh(true) for _,e in ipairs(s.list) do if alive(e) and X.off(e,here,far*100)<far*100 and X.hurt(e,damage) then X.burst(where(e),1) h=h+1 end end
 s.count.shocked=s.count.shocked+n X.log(string.format('shock wave: %d missiles destroyed, %d enemies hit',n,h))
end

---------------------------------------------------------------- overload: in the last phase the next-phase key burns the last health bar for everything the aircraft has
local LEAST=3                             -- seconds that an overload lasts at least, and needs health for
local function overload(s,on)
 local o=s.od if on==(o.over or false) or on and not o.offer or not on and s.hp>floorOf(s) and s.now-o.since<LEAST then return end
 if not on then beamEnd(s) end o.over=on X.haste(on and math.max(1,CFG.overload_haste) or 1) o.shock=true
 if on then o.since,o.rain=s.now,s.now X.show(3) X.sound('boom',1,0.6) X.sound('charge',1,0.6) else o.canEnd=false o.again=s.now+CFG.overload_reload X.sound('boom',1,1.2) end
 X.log(on and 'overload' or string.format('overload over after %.1f s',s.now-o.since))
end
local function killTick(s)                -- in the last phase the units you destroy give health, by the game's own count and score
 local o=s.od if not valid(o.game) then o.game=FindFirstOf('WingmanInstance_C') if not valid(o.game) then return end end
 local k,p=o.game.STAT_KillsTemp,o.game.AccumulatedScore if s.last and o.kills and k>o.kills and p>o.points and s.hp>0 then local h=math.min(s.full,s.hp+(p-o.points)*CFG.kill_health) s.count.healed=s.count.healed+h-s.hp s.hp=h end
 o.kills,o.points=k,p
end
local function overloadTick(s,dt)
 local o=s.od local floor=floorOf(s) s.last=s.phase==#X.cfg.phase_health
 local able=not o.over and #X.cfg.next_phase_keys>0 and CFG.overload_power>0 and s.last and s.hp>floor and s.hp>=floor+LEAST*CFG.overload_cost o.offer=able and s.now>=o.again o.wait=able and not o.offer and o.again-s.now or nil o.canEnd=o.over and s.now-o.since>=LEAST if not o.over then return end
 if s.hp>floor then s.hp=math.max(floor,s.hp-CFG.overload_cost*dt) end s.count.overload=s.count.overload+dt if s.hp<=floor then return overload(s,false) end
 if CFG.overload_strike>0 and s.now>=o.rain then s.busy=math.max(s.busy,s.now+1) s.far=math.max(s.far,s.now+1) X.refresh()   -- slugs from orbit by themselves
  local e=X.current() if not e or e.d>CFG.strike_range*100 then e=X.inFront(1,60,CFG.strike_range*100)[1] end if e then o.rain=s.due(o.rain,CFG.overload_strike) strike(s,e,CFG.overload_strike_slugs) else o.rain=s.now+0.5 end end
end

---------------------------------------------------------------- flak trail: flares leave bursts behind the tail, which hurt pursuers and stop missiles that fly into them
local function flakTick(s)
 local o=s.od
 if o.flares then o.flares=nil
  for i=1,now(s,'flak_bursts') do X.later(i*0.2,function()
   local r=X.randomDir() local at=world(s,{-9000,r.X*2500,r.Y*2500})
   X.spawn('flak',at,{Pitch=0,Yaw=0,Roll=0},1,function(a) a.DamageValue=0 end) o.clouds[#o.clouds+1]={at=X.fix(at),t=s.now+CFG.flak_seconds,hit={}} s.busy=math.max(s.busy,s.now+CFG.flak_seconds)
  end) end
 end
 if #o.clouds==0 or s.now<(o.flak or 0) then return end o.flak=s.now+0.05
 X.refresh() local R=CFG.flak_radius*100
 for i=#o.clouds,1,-1 do local c=o.clouds[i]
  if s.now>c.t then table.remove(o.clouds,i)
  else local at=X.place(c.at)
   for _,e in ipairs(s.list) do if alive(e) and not c.hit[e.u:GetAddress()] and X.off(e,at)<R then c.hit[e.u:GetAddress()]=true if X.hurt(e,CFG.flak_damage) then s.count.flakHits=s.count.flakHits+1 X.burst(where(e),1) end end end
   for k=#o.threats,1,-1 do local m=o.threats[k] if valid(m) and m.s_launched and m.g_Team~=s.pawn.g_Team and len(sub(vec(m:K2_GetActorLocation()),at))<R then table.remove(o.threats,k) m.g_BaseDamage=0 m:ForceExplosion() s.count.intercepts=s.count.intercepts+1 end end
  end
 end
end

---------------------------------------------------------------- calls from main.lua
function OD.start(s)
 s.od={haze={},pulses={},flying={},slugs={},trigger=-9,charge=1,burn=0,threats={},idle={},watch=0,guns={{at={-1017,411,280},guard=0,fire=0},{at={-1017,-411,280},guard=0,fire=1},{at={-568,925,14},guard=0,fire=0},{at={-568,-925,14},guard=0,fire=0}},gap=0,turn=0,split=0,arc=0,again=0,overload=overload,spark=0,clouds={},rails={},splitSlug=OD.splitSlug,launch=launchTick}
 for _,k in ipairs{'nukes','nukeHits','strikes','beamHits','intercepts','sentinel','shocked','flakHits','strikeTurns','splitHits','overload','healed','blasted','nukeTurns','splits','shells'} do s.count[k]=0 end
 X.guard('missile list',OD.missiles,s)
 local name,about=X.text('ORS'),X.about('Orbital strike','轨道打击')   -- first, so that a failure here leaves the stock weapon as it was
 if CFG.eubm then X.guard('EUBM slot',X.fourthWeapon,'EUBM',{ammo=CFG.nuke_count,reload=CFG.nuke_reload,range=CFG.nuke_range}) else X.guard('sphere slot',X.orbs) end   -- before the launcher change: after it, the game puts the missile into slot 3
 if not CFG.orbital_strike then return end X.guard('ORS launcher',X.oneLauncher,'MSSL') local row=s.pawn.w_WeaponInventory[1] row[X.fields.name]=name row[X.fields.about]=about row[X.fields.range]=CFG.strike_range row[X.fields.ammo]=CFG.strike_ammo row[X.fields.reload]=CFG.strike_reload s.armed[1]=true
end
function OD.tick(s,dt) X.guard('launch',launchTick,s) X.guard('EUBM',nukeTick,s) X.guard('blast screen',hazeTick,s) X.guard('ORS',strikeTick,s) X.guard('kills',killTick,s) X.guard('overload',overloadTick,s,dt) X.guard('beam',beamTick,s,dt) X.guard('gun',gunTick,s) X.guard('slugs',railTick,s) X.guard('sentinels',sentinelTick,s) X.guard('shock wave',shockTick,s) X.guard('fading',pulseTick,s) X.guard('flak trail',flakTick,s) end
-- The aircraft is gone: without the script an EUBM would explode with the game's lasting orange screen and jammer, and a blast's screen would stay.
function OD.endBlasts(s)
 for _,h in ipairs(s.od.haze) do if valid(h.a) then h.a.PostProcess.bEnabled=false end end
 for _,m in ipairs(s.od.flying) do if valid(m.a) then m.a:K2_DestroyActor() end end s.od.haze,s.od.flying={},{}
end
function OD.stop(s) beamOff(s,true) if s.od.over and valid(s.pawn) then X.haste(1) end end
function OD.report(s) local c=s.count return string.format(', EUBM %d (%d hits, %d missiles), strikes %d, shells %d, beam hits %d, sentinels %d shots, %d missiles stopped, %d by shock waves, flak hits %d, split beam hits %d, overload %.0f s, %.0f health for kills',c.nukes,c.nukeHits,c.blasted,c.strikes,c.shells,c.beamHits,c.sentinel,c.intercepts,c.shocked,c.flakHits,c.splitHits,c.overload,c.healed) end
return OD
end
