-- Overdrive: the fan-made loadout. main.lua loads this file once and calls it only in flights that run in Overdrive.
-- X holds main.lua's helpers. Every function works on the flight state s; Overdrive's own part of it is s.od.
return function(X)
local CFG=X.cfg.overdrive
local vec,sub,along,dot,len,unit,rot=X.vec,X.sub,X.along,X.dot,X.len,X.unit,X.rot
local valid,alive,where=X.valid,X.alive,X.where
local OD={}
local W='/Game/ProjectWingman/Blueprints/Weapons/'
X.path.nuke=W..'WeaponProjectiles/Missile/EUBM.EUBM_C'
X.path.beam=W..'Beam/BP_WeaponBeam.BP_WeaponBeam_C'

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
 b:SetActorEnableCollision(false) b:StartBeam() b.Timeline_1:SetNewTime(2.98) b:K2_SetActorRotation(face(s,from,unit(d)),true) b.DamageValue=0 if life then b:SetLifeSpan(life+0.1) s.od.pulses[#s.od.pulses+1]={b=b,stop=s.now+life,fade=fade,gun=gun,far=len(d)/100,width=width*1.41} end
 if volume then b.S_BeamStart:SetVolumeMultiplier(volume) b.S_BeamNoise_LOOP:SetVolumeMultiplier(volume) end return b
end
local function muzzle(s,q)                -- a sentinel's place on the visible model: the aircraft's root does not follow its attitude
 local m=s.pawn.ThirdPersonModel return along(along(along(vec(m:K2_GetComponentLocation()),vec(m:GetForwardVector()),q.at[1]),vec(m:GetRightVector()),q.at[2]),vec(m:GetUpVector()),q.at[3])
end
local function pulseTick(s)               -- a sentinel's beam stays on its fin tip and its target (gun: {gun, enemy or place}); every pulse fades over its last `fade` seconds
 local L=s.od.pulses for i=#L,1,-1 do local p=L[i]
  if not valid(p.b) then table.remove(L,i) elseif s.now>=p.stop then table.remove(L,i) p.b:K2_DestroyActor()
  else
   if p.gun then local from=muzzle(s,p.gun[1]) local d=sub(p.gun[2] and where(p.gun[2]) or X.place(p.gun[3]),from) p.far=len(d)/100 p.b:K2_SetActorLocationAndRotation(from,face(s,from,unit(d)),false,{},true) end
   local k=math.max(0.02,math.min(1,(p.stop-s.now)/p.fade)) p.b.BeamWidth=p.width*k p.b.BeamIntensity=k p.b.BeamDistance=p.far/k   -- the intensity dims the flare at the beam's start, but shortens the beam as much
  end
 end
end
local function sentinelBeam(s,q,e,at)     -- at: a place, for a target that is gone at once
 local from=muzzle(s,q) local b=pulse(s,from,e and where(e) or at,0.25,0.3,0.4,0.12,{q,e,at and X.fix(at)}) b.RootComponent:K2_AttachToComponent(s.pawn.ThirdPersonModel,FName('None'),1,1,1,false)
end
local function ring(s,at,radius,width,life,fade,bursts)   -- a level circle of light; bursts: size of the explosions along it
 local n=12 local function p(i) local a=2*math.pi*i/n return {X=at.X+radius*math.cos(a),Y=at.Y+radius*math.sin(a),Z=at.Z} end
 for i=1,n do pulse(s,p(i),p(i+1),width,life,i==1 and 1 or 0,fade) if bursts then X.burst(p(i),bursts) end end
end

---------------------------------------------------------------- EUBM: the game's unused nuclear missile. It flies and explodes, but hurts one unit like a normal missile
local function nuke(s,a)                  -- a: the missile the player has just launched from the fourth slot
 local o=s.od o.nukeAt=s.now+CFG.nuke_reload s.busy=math.max(s.busy,s.now+CFG.nuke_flight+4) s.far=math.max(s.far,s.busy)   -- its targets stay listed however far the aircraft flies away
 X.refresh(true) local u=a.t_Target local e=a.t_TargetAvail==true and valid(u) and s.by[u:GetAddress()] or X.current()   -- the player's own choice, at any distance
 if not e then e=X.inFront(1,60,CFG.nuke_range*100)[1] end
 a.g_BaseDamage=0 a.MissileLifetime=CFG.nuke_flight a.l_Acceleration=900 o.flying[#o.flying+1]={a=a,e=e,t=s.now,at=X.fix(vec(a:K2_GetActorLocation()))}
 s.count.nukes=s.count.nukes+1
end
local function blast(s,q)                 -- q: the place, as stored by fix()
 X.refresh(true) local at=X.place(q) local R=CFG.nuke_radius*100 local n=0 ring(s,at,R,25,2.5,1.8,8)
 for _,e in ipairs(s.list) do local d=len(sub(where(e),at)) if d<R and alive(e) and X.hurt(e,CFG.nuke_damage*(1-0.7*d/R)) then n=n+1 end end
 s.count.nukeHits=s.count.nukeHits+n X.log(string.format('EUBM burst %.1f km away, %d units in the blast',len(sub(at,vec(s.pawn:K2_GetActorLocation())))/100000,n))
end
-- The game's explosion also creates a radar jammer that stays for good: leave it out. Its orange screen is on from one frame to the
-- next and stays; here it rises within 0.3 s of the flash and fades out again. The boom follows by itself, 0.44 s per km later.
function OD.explosion(s,a)
 local by=a.Instigator if not valid(by) or by:GetAddress()~=s.key then return end   -- somebody else's
 local o,at=s.od,vec(a:K2_GetActorLocation()) local own,off for i,m in ipairs(o.flying) do local d=len(sub(at,X.place(m.at))) if not own or d<off then own,off=i,d end end
 if not own or off>50000 then return end table.remove(o.flying,own) local q=X.fix(at) X.later(0,function() blast(s,q) end)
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
local function nukeTick(s)
 for i=#s.od.flying,1,-1 do local m=s.od.flying[i]
  if not valid(m.a) or s.now-m.t>CFG.nuke_flight+3 then table.remove(s.od.flying,i)
  else
   local at=vec(m.a:K2_GetActorLocation()) m.at=X.fix(at) if m.e and alive(m.e) and s.now-m.t>0.3 then m.a.t_Target=m.e.u m.a.t_TargetAvail=true end
   if m.e and alive(m.e) then
    local d=len(sub(where(m.e),at)) m.min=math.min(m.min or d,d)
    if s.now-m.t>1 and (d<12000 or m.min<60000 and d>m.min+2000) then m.a:ForceExplosion() end
   end
  end
 end
end

---------------------------------------------------------------- ORS: replaces the STDM. Slugs fall on the target from above
local function strike(s,e)
 local at=e and where(e) or along(vec(s.pawn:K2_GetActorLocation()),vec(s.pawn:GetActorForwardVector()),300000)
 local top=CFG.strike_height*100 s.count.strikes=s.count.strikes+1 s.busy=math.max(s.busy,s.now+2+CFG.strike_slugs*0.15+top/X.slugSpeed) local q=X.fix(at)
 X.flash({X=at.X,Y=at.Y,Z=at.Z+top},4,1.2)
 X.sound('charge',1,1.2)
 for i=1,CFG.strike_slugs do X.later(0.6+i*0.15,function()
  if e and alive(e) then q=X.fix(where(e)) end local at=X.place(q)
  local r=X.randomDir() local from={X=at.X+r.X*4000,Y=at.Y+r.Y*4000,Z=at.Z+top}
  local a=X.slug(from,unit(sub(e and alive(e) and X.lead(from,at,e.v,X.slugSpeed) or at,from)),CFG.strike_damage) X.noTrace(a)
  if e then s.od.slugs[#s.od.slugs+1]={a=a,e=e,t=s.now+top/X.slugSpeed+0.5} end
 end) end
end
local function strikeTick(s)              -- the slugs keep correcting on the way down, or a turning fighter would never be hit
 for i=#s.od.slugs,1,-1 do local g=s.od.slugs[i]
  if s.now>g.t or not valid(g.a) or not alive(g.e) then table.remove(s.od.slugs,i)
  else local p=vec(g.a:K2_GetActorLocation()) local d=sub(where(g.e),p) if len(d)>15000 then g.a:K2_SetActorRotation(rot(unit(sub(X.lead(p,where(g.e),g.e.v,X.slugSpeed),p))),true) end end
 end
end
local function standardMissile(s,m)        -- a launched STDM is taken away and its target gets the strike
 X.refresh(true) local u=m.t_Target local e=m.t_TargetAvail==true and valid(u) and s.by[u:GetAddress()] or X.current()
 if not e or e.d>CFG.strike_range*100 then e=X.inFront(1,30,CFG.strike_range*100)[1] end X.takeAway(m) strike(s,e)
end
local function launchTick(s) X.launches(1,function(m) standardMissile(s,m) end) if s.fourth then X.launches(4,function(m) nuke(s,m) end) end end

---------------------------------------------------------------- Cordium beam: replaces the gun
local function beamOff(s) local b=s.od.beam s.od.beam=nil if valid(b) then b:K2_DestroyActor() end end
function OD.shell(s,a)                    -- the stock gun still fires, which tells when the trigger is held; its shells are removed
 a.g_BaseDamage=0 a:SetActorHiddenInGame(true) a:SetLifeSpan(0.01) s.od.trigger=s.pawn:GetGameTimeSinceCreation()   -- s.now is the last tick's time, too old at a very low frame rate
end
local function beamHit(s,from,d,seconds)  -- the damage of a time of burning, to every enemy along the line
 local o=s.od local reach,show=1500+1500*o.width,s.now>=o.spark if show then o.spark=s.now+0.3 end
 for _,e in ipairs(s.list) do if alive(e) then local v=sub(where(e),from) local k=dot(v,d) if k>0 and k<CFG.beam_range*100 and len(sub(v,{X=d.X*k,Y=d.Y*k,Z=d.Z*k}))<reach and X.hurt(e,now(s,'beam_damage')*seconds) then s.count.beamHits=s.count.beamHits+1 if show then X.burst(where(e),1) end end end end
end
local function beamTick(s,dt)
 local o=s.od local on=s.now-o.trigger<0.25 and o.charge>0
 if on then
  local full=math.max(now(s,'beam_seconds'),0.01) local spent=math.min(dt/full,o.charge) o.charge=o.charge-spent o.burn=o.burn+spent*full s.busy=math.max(s.busy,s.now+1) X.refresh()
  local p,f=nose(s) local from=along(p,f,1500) local best,bd,d
  for _,e in ipairs(s.list) do if alive(e) then local v=sub(where(e),from) local a=len(v)<CFG.beam_range*100 and dot(unit(v),f) or -2 if a>math.cos(math.rad(CFG.beam_assist)) and (not bd or a>bd) then best,bd=e,a end end end
  d=best and unit(sub(where(best),from)) or f
  local width=now(s,'beam_width') if o.beam and o.width~=width then beamOff(s) end
  if not valid(o.beam) then o.width=width o.beam=pulse(s,from,along(from,d,CFG.beam_range*100),width) o.beam.RootComponent:K2_AttachToComponent(s.pawn.RootComponent,FName('None'),1,1,1,false) end
  o.last={X.fix(from),d} o.beam:K2_SetActorLocationAndRotation(from,face(s,from,d),false,{},true) o.beam:SetLifeSpan(1)
  if o.burn>=0.1 then beamHit(s,from,d,o.burn) o.burn=0 end   -- o.burn: seconds of charge spent whose damage is still due
 else
  if o.beam then if o.burn>0 and o.last then beamHit(s,X.place(o.last[1]),o.last[2],o.burn) end o.burn=0 beamOff(s) end
  if s.now-o.trigger>0.5 then o.charge=math.min(1,o.charge+dt/now(s,'beam_recharge')) end
 end
 -- the gun's ammunition count shows the charge; after a full discharge the gun stays empty until a fifth is back
 if o.charge<=0 then o.empty=true elseif o.charge>=0.2 then o.empty=false end
 s.pawn.GunAmmo=o.empty and 0 or math.ceil(o.charge*100)
end

---------------------------------------------------------------- sentinels: two beams from the fin tips that shoot down missiles and hit close enemies
local THREAT={AAD_C=true,SR_C=true,XMA_C=true,HISM_C=true,QAAM_C=true,SAAM_C=true,HVSM_C=true,MSSL_C=true}
function OD.spawned(s,a,n)                -- called for every actor that appears in the mission
 if n=='BP_Nuke_CR_C' then return OD.explosion(s,a) end
 if (n:find('^MISSILE') or THREAT[n]) then s.od.idle[#s.od.idle+1]=a end
end
-- o.idle: missiles still on their launchers. o.threats: enemy missiles in flight.
function OD.missiles(s)                   -- fills the lists with the missiles that are there already
 s.od.idle,s.od.threats={},{} for _,m in ipairs(FindAllOf('MISSILE_BASE_C') or {}) do if valid(m) then OD.spawned(s,m,m:GetClass():GetFName():ToString()) end end
end
local function sortMissiles(s)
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
 for _,q in ipairs(o.guns) do
  if near and s.now>=q.guard then q.guard=s.now+now(s,'sentinel_defence_reload') local at=vec(near.m:K2_GetActorLocation())
   sentinelBeam(s,q,nil,at) for k,m in ipairs(o.threats) do if m==near.m then table.remove(o.threats,k) break end end near.m.g_BaseDamage=0 near.m:ForceExplosion() s.count.intercepts=s.count.intercepts+1 near=nil
  elseif s.now>=q.fire then q.fire=s.due(q.fire,now(s,'sentinel_reload'))
   X.refresh() local e local best=CFG.sentinel_range*100 for _,x in ipairs(s.list) do local d=len(sub(where(x),here)) if d<best and alive(x) then e,best=x,d end end
   if e then s.busy=math.max(s.busy,s.now+1) sentinelBeam(s,q,e) X.hurt(e,CFG.sentinel_damage,true) s.count.sentinel=s.count.sentinel+1 end
  end
 end
end

---------------------------------------------------------------- phase change: a shock wave destroys the enemy missiles around the aircraft and hurts close enemies
local function shockTick(s)
 local o=s.od if not o.shock then return end o.shock=nil sortMissiles(s) o.charge=1 o.empty=false
 local here=vec(s.pawn:K2_GetActorLocation()) local q=X.fix(here) local R=CFG.shock_radius*100 local n,h=0,0
 for i=1,3 do X.later((i-1)*0.12,function() ring(s,X.place(q),R*i/3,6*i,0.6,0.4) end) end
 for i=#o.threats,1,-1 do local m=o.threats[i]
  if valid(m) and m.s_launched and m.g_Team~=s.pawn.g_Team then local p=vec(m:K2_GetActorLocation()) if len(sub(p,here))<R then table.remove(o.threats,i) m.g_BaseDamage=0 m:ForceExplosion() X.burst(p,1) n=n+1 end end
 end
 X.refresh(true) for _,e in ipairs(s.list) do if e.d>=CFG.shock_damage_radius*100 then break end if alive(e) and X.hurt(e,CFG.shock_damage) then X.burst(where(e),1) h=h+1 end end
 s.count.shocked=s.count.shocked+n X.log(string.format('shock wave: %d missiles destroyed, %d enemies hit',n,h))
end

---------------------------------------------------------------- flak trail: flares leave bursts behind the tail, which hurt pursuers and stop missiles that fly into them
local function flakTick(s)
 local o=s.od local ready=s.pawn.ModuleReady
 if o.ready and not ready and s.pawn.g_SelectedModule==0 then o.flares=true end o.ready=ready   -- flares on the stock module key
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
   for _,e in ipairs(s.list) do if alive(e) and len(sub(where(e),at))<R and not c.hit[e.u:GetAddress()] then c.hit[e.u:GetAddress()]=true if X.hurt(e,CFG.flak_damage) then s.count.flakHits=s.count.flakHits+1 X.burst(where(e),1) end end end
   for k=#o.threats,1,-1 do local m=o.threats[k] if valid(m) and m.s_launched and m.g_Team~=s.pawn.g_Team and len(sub(vec(m:K2_GetActorLocation()),at))<R then table.remove(o.threats,k) m.g_BaseDamage=0 m:ForceExplosion() s.count.intercepts=s.count.intercepts+1 end end
  end
 end
end

---------------------------------------------------------------- calls from main.lua
function OD.start(s)
 s.od={haze={},pulses={},nukeAt=0,flying={},slugs={},trigger=-9,charge=1,burn=0,threats={},idle={},watch=0,guns={{at={-1017,411,280},guard=0,fire=0},{at={-1017,-411,280},guard=0,fire=1}},spark=0,clouds={},ready=true}
 local name,about=X.text('ORS'),X.about('Orbital strike','轨道打击')   -- first, so that a failure here leaves the stock weapon as it was
 local row=s.pawn.w_WeaponInventory[1] row[X.fields.name]=name row[X.fields.about]=about row[X.fields.range]=CFG.strike_range row[X.fields.ammo]=CFG.strike_ammo row[X.fields.reload]=CFG.strike_reload s.armed[1]=true
 X.guard('EUBM slot',X.fourthWeapon,'EUBM',{ammo=CFG.nuke_count,reload=CFG.nuke_reload,range=CFG.nuke_range})
 for _,k in ipairs{'nukes','nukeHits','strikes','beamHits','intercepts','sentinel','shocked','flakHits'} do s.count[k]=0 end
 X.guard('missile list',OD.missiles,s)
end
function OD.tick(s,dt) X.guard('launch',launchTick,s) X.guard('EUBM',nukeTick,s) X.guard('blast screen',hazeTick,s) X.guard('ORS',strikeTick,s) X.guard('beam',beamTick,s,dt) X.guard('sentinels',sentinelTick,s) X.guard('shock wave',shockTick,s) X.guard('fading',pulseTick,s) X.guard('flak trail',flakTick,s) end
-- The aircraft is gone: without the script an EUBM would explode with the game's lasting orange screen and jammer, and a blast's screen would stay.
function OD.endBlasts(s)
 for _,h in ipairs(s.od.haze) do if valid(h.a) then h.a.PostProcess.bEnabled=false end end
 for _,m in ipairs(s.od.flying) do if valid(m.a) then m.a:K2_DestroyActor() end end s.od.haze,s.od.flying={},{}
end
function OD.stop(s) beamOff(s) end
function OD.hud(s) local t=s.od.nukeAt-s.now return s.fourth and t>0 and s.pawn.w_WeaponInventory[4][X.fields.ammo]>0 and 'EUBM '..math.ceil(t) or nil end
function OD.report(s) local c=s.count return string.format(', EUBM %d (%d hits), strikes %d, beam hits %d, sentinels %d shots, %d missiles stopped, %d by shock waves, flak hits %d',c.nukes,c.nukeHits,c.strikes,c.beamHits,c.sentinel,c.intercepts,c.shocked,c.flakHits) end
return OD
end
