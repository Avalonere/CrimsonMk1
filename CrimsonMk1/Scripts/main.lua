-- Crimson Mk.I: turns the player's PW-Mk.I into the final boss's aircraft, or into the fan-made Overdrive version of it
-- (overdrive.lua). UE4SS Lua only, no game files changed.
-- Every weapon is spawned from the game's own boss classes. World units are centimetres.
local dir=debug.getinfo(1,'S').source:match('^@?(.*[/\\])') or ''
local CFG=dofile((CRIMSON_DIR or dir)..'config.lua')
do -- a config.lua from an earlier version lacks the newer settings: take those from defaults.lua, the packaged copy of config.lua
 local D=dofile((CRIMSON_DIR or dir)..'defaults.lua') if type(CFG.overdrive)~='table' then CFG.overdrive={} end for _,q in ipairs{{CFG,D},{CFG.overdrive,D.overdrive}} do for k,v in pairs(q[2]) do local x=q[1][k] if x==nil or type(x)=='table' and next(x)==nil and not k:find('_keys$') then q[1][k]=v end end end   -- {} means no keys, but nothing for any other setting
 for _,q in ipairs{{CFG,D},{CFG.overdrive,D.overdrive}} do for k,v in pairs(q[2]) do local x,t=q[1][k],type(v) if (t=='number' or t=='table') and k~='overdrive' and not k:find('_keys$') then   -- a setting made of numbers: false counts as 0, anything else that is no number as if it were missing; the same for each number of a list
  if x==false then q[1][k]=0 elseif type(x)=='table' and #x>0 and (t=='table' or k=='missile_count') then local w=t=='table' and v or {v} for i=1,#x do if x[i]==false then x[i]=0 elseif type(x[i])~='number' then x[i]=w[math.min(i,#w)] end end elseif type(x)~='number' then q[1][k]=v end
  local function sane(n) return type(n)=='number' and (n~=n and 0 or math.max(0,math.min(1e9,n))) or n end x=q[1][k] if type(x)=='table' then for i=1,#x do x[i]=sane(x[i]) end else q[1][k]=sane(x) end elseif t=='boolean' and type(x)~='boolean' then x=({[0]=false,[1]=true,['false']=false,['true']=true})[x] if x==nil then x=v end q[1][k]=x end end end   -- math.huge, say for endless safety, would stop the HUD, which cannot write such a number, and nothing makes sense below 0. A switch is true or false: Lua would take 0 and 'false' for true
 for k,v in pairs(D) do if k:find('_keys$') then local x=CFG[k] if type(x)~='table' then x=type(x)=='string' and {x} or x==false and {} or v end for _,n in ipairs(x) do if type(n)~='string' then x=v break end end CFG[k]=x end end   -- 'K' without braces, or false for none; a number is no key's name
 if type(CFG.phase_health)=='number' then local h=CFG.phase_health CFG.phase_health={h,h,h,h} end for i=1,#CFG.phase_health do CFG.phase_health[i]=math.max(1,CFG.phase_health[i]) end   -- a bar of 0 has no percentage to show
 if not ({boss=true,overdrive=true,stock=true})[CFG.start_mode] then CFG.start_mode=D.start_mode end
end

CRIMSON_GEN=(CRIMSON_GEN or 0)+1          -- a newer copy of this script retires the older one
local GEN=CRIMSON_GEN
if CRIMSON and CRIMSON.stop then pcall(CRIMSON.stop) end
CRIMSON={cfg=CFG,mode=CFG.start_mode,beam=true,aim=CFG.aim_assist~=false}        -- mode: 'boss', 'overdrive' or 'stock'; beam: Overdrive's own module is chosen in the hangar. Used by the next flight. aim: burst, beam and Overdrive's gun find their targets by themselves; at once
-- the module last chosen in the hangar stays chosen after a restart: module.txt holds it
local CHOICE=(CRIMSON_DIR or dir)..'module.txt'
do local f=io.open(CHOICE,'r') if f then local choice=f:read('a') or '' f:close() CRIMSON.beam=not choice:find('^gun') end end
local function choose(beam) CRIMSON.beam=beam local f=io.open(CHOICE,'w') if f then f:write(beam and 'beam' or 'gun') f:close() end end
local function log(s) print('[CrimsonMk1] '..s..'\n') end
local lastErr
local function loop(ms,f) local h h=LoopInGameThreadWithDelay(ms,function() if GEN~=CRIMSON_GEN or f() then CancelDelayedAction(h) end end) end
local function guard(name,f,...) local ok,e=xpcall(f,debug.traceback,...) if not ok and e~=lastErr then lastErr=e log(name..' error: '..tostring(e)) end return ok end
-- IsValid() stays true for a while after the game has deleted an actor, which then reports the place 0,0,0: near the player, because the game keeps its origin there.
local DELETED=EInternalObjectFlags and EInternalObjectFlags.PendingKill
local function valid(o) return o~=nil and type(o)=='userdata' and o:IsValid() and not (DELETED and o:HasAnyInternalFlags(DELETED)) end

local W='/Game/ProjectWingman/Blueprints/Weapons/'
local PATH={
 slug=W..'WeaponProjectiles/Projectile/RAILGUN.RAILGUN_C',
 flash=W..'WeaponProjectiles/Projectile/BP_RailgunAnticipation.BP_RailgunAnticipation_C',
 missile=W..'WeaponProjectiles/Missile/MISSILE_MICRO.MISSILE_MICRO_C',
 sphere=W..'Misc/BP_AreaDenier.BP_AreaDenier_C',
 railsphere=W..'Misc/BP_AreaRailgun.BP_AreaRailgun_C',
 smoke='/Game/Assets/Particles/AirSmoke.AirSmoke',
 light='/Script/Engine.PointLight',
 livery='/Game/Assets/Objects/Aircraft/PW-01/Textures/skins/PWMk1_05.PWMk1_05',             -- the one the boss wears
 burst='/Game/Assets/Particles/AirExplosion_Lite.AirExplosion_Lite',
 boom='/Game/Assets/Audio/WorldSound/Beam/UL_FS_Low_Gun_Boom.UL_FS_Low_Gun_Boom',      -- the airships' Cordium gun
 charge='/Game/Assets/Audio/WorldSound/Cannon/RAILGUNCHARGE.RAILGUNCHARGE',
 shot='/Game/Assets/Audio/WorldSound/Cannon/Wingman_CannonGp_Firesound.Wingman_CannonGp_Firesound',
 bang='/Game/Assets/Audio/WorldSound/Explosion/Explosion_cue.Explosion_cue',            -- the boss's own when his last phase begins
 explosion='/Game/Assets/Particles/AirExplosion.AirExplosion',
 explosionSound='/Game/ProjectWingman/Blueprints/Audio/ExplosionAudioEngine.ExplosionAudioEngine_C',
 flare='/Game/ProjectWingman/Blueprints/Misc/FlareActor.FlareActor_C',
 dimFlare='/Game/ProjectWingman/Blueprints/Misc/FlareActor_NoLight.FlareActor_NoLight_C',
}
local SLUG_SPEED=5500*27.778              -- the boss's slug speed
local SLUG_REACH=800000                   -- the boss fires at targets this near
local BURST_REACH=2291685                 -- how far the slugs of a burst fly: 15 s at the boss's speed; those of the spheres 5 s
local SPHERE_RADIUS=62500                 -- visible radius of a full-size sphere
local SPHERE_ARM=4                        -- seconds a sphere travels before it bursts
local RAIL_ARM=5                        -- the same for a railgun sphere, which then fires within two seconds
local SPHERE_LIFE=10.5                    -- seconds until the game removes a burst sphere; it shrinks during the last four
local RANGE=900000                        -- the BML-U's stock lock-on range
local LISTED do local o=CFG.overdrive LISTED=math.max(RANGE*1.3,(math.max(o.beam_range,o.gun_range,o.overload_range+o.overload_arc,o.sentinel_range,o.overload_sentinel_range,o.strike_range,o.shock_damage_radius,o.trade_shock_radius,o.flak_radius,o.flak_guard_range+o.flak_radius)+100)*100) end   -- enemies farther away than this are left out while no weapon needs them

---------------------------------------------------------------- maths
local function vec(v) return {X=v.X,Y=v.Y,Z=v.Z} end
local function sub(a,b) return {X=a.X-b.X,Y=a.Y-b.Y,Z=a.Z-b.Z} end
local function along(a,d,k) return {X=a.X+d.X*k,Y=a.Y+d.Y*k,Z=a.Z+d.Z*k} end
local function dot(a,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end
local function len(a) return math.sqrt(dot(a,a)) end
local function unit(a) local l=len(a) if l<1e-6 then return {X=1,Y=0,Z=0} end return {X=a.X/l,Y=a.Y/l,Z=a.Z/l} end
local function rot(d) return {Pitch=math.deg(math.atan(d.Z,math.sqrt(d.X*d.X+d.Y*d.Y))),Yaw=math.deg(math.atan(d.Y,d.X)),Roll=0} end
local function quat(r) local p,y=math.rad(r.Pitch)/2,math.rad(r.Yaw)/2 return {X=math.sin(p)*math.sin(y),Y=-math.sin(p)*math.cos(y),Z=math.cos(p)*math.sin(y),W=math.cos(p)*math.cos(y)} end
local function randomDir() local z=2*math.random()-1 local a=2*math.pi*math.random() local q=math.sqrt(1-z*z) return {X=q*math.cos(a),Y=q*math.sin(a),Z=z} end
local function lead(from,pos,vel,speed)
 local d=sub(pos,from) local a=dot(vel,vel)-speed*speed local b=2*dot(d,vel) local c=dot(d,d) local q=b*b-4*a*c
 if q<0 or math.abs(a)<1 then return pos end
 q=math.sqrt(q) local t1,t2=(-b+q)/(2*a),(-b-q)/(2*a) local t=(t1>0 and t2>0) and math.min(t1,t2) or math.max(t1,t2)
 return t>0 and along(pos,vel,t) or pos
end

---------------------------------------------------------------- engine access
-- Object references are never kept across a level change: the engine frees them and a stale one crashes the game.
local function obj(path) local o=StaticFindObject(path) if not valid(o) then LoadAsset(path) o=StaticFindObject(path) end assert(valid(o),'missing '..path) return o end
local function text(s) return obj('/Script/Engine.Default__KismetTextLibrary'):Conv_StringToText(s) end
local pc,pcTime
local function player()
 local t=os.clock() if not pcTime or t-pcTime>1 then pc,pcTime=FindFirstOf('WingmanPlayerController_C'),t end
 if not valid(pc) then return end
 local p=pc:K2_GetPawn() if valid(p) and p:GetClass():GetFName():ToString()=='FlyingPawn_C' then return p end
end
local function isMk1(p) local m=p.ThirdPersonModel return valid(m) and valid(m.SkeletalMesh) and m.SkeletalMesh:GetFullName():find('/Aircraft/PW-01/PWMk1.',1,true)~=nil end

local S                                   -- state of the current flight
local function spawn(kind,loc,r,scale,pre)
 local gs=obj('/Script/Engine.Default__GameplayStatics')
 local t={Rotation=quat(r),Translation=loc,Scale3D={X=scale,Y=scale,Z=scale}}
 local a=gs:BeginDeferredActorSpawnFromClass(S.pawn,obj(PATH[kind]),t,1,S.pawn) assert(valid(a),'spawn '..kind)
 a.Instigator=S.pawn if pre then pre(a) end gs:FinishSpawningActor(a,t) return a
end

---------------------------------------------------------------- enemies: scanned only while a weapon needs them
local MODULE={beam=true,sentinels=true}   -- what Overdrive's own module carries
local function has(name) return S.od and CFG.overdrive[name] and (S.beam or not MODULE[name]) end   -- a feature of Overdrive that is switched on in config.lua and aboard in this flight
local function unlocked(phase) return S.od or CFG.unlock_all_weapons or S.phase>=phase end
local function alive(e)
 if not valid(e.u) or not valid(e.a) then return false end
 local u=e.u if u.g_Targettable~=true or u.PermaDisable or u.g_Team==S.pawn.g_Team then return false end   -- PermaDisable: the hull of a ship or airship as long as its turrets stand. Immunity is no such sign, it stays set on a ship's hull after that
 local h=e.a.g_Health return type(h)=='number' and h>0
end
local HULL={ShipUnit_C='CollisionMesh',AirShip_C='Collision'}
local function hull(e)                   -- the collision mesh of a ship or airship, false for any other unit; e.size: how far it reaches from the unit's position at most; e.staged: an airship with stages
 if e.hull==nil then e.hull=false local c=e.a:GetClass()
  for _=1,6 do if not c:IsValid() then break end local k=c:GetFName():ToString() local n=HULL[k] e.staged=e.staged or k=='AirShip_MultiStage_C'   -- also for the classes made from these two, such as land ships
   if n and valid(e.a[n]) then local o,b={},{} e.a:GetActorBounds(true,o,b,false) e.hull,e.size=e.a[n],len(b)+len(sub(o,vec(e.a:K2_GetActorLocation()))) break end c=c:GetSuperStruct() end end
 return valid(e.hull) and e.hull
end
local function shielded(e)               -- a hull that the game protects because a turret still stands
 return valid(e.u) and valid(e.a) and e.u.g_Targettable==true and e.u.PermaDisable and e.u.g_Team~=S.pawn.g_Team and hull(e) and e.a.CurrentlyImmune==true and e.a.g_Health>0
end
-- The game moves the origin of its coordinates every 10 s or so, by kilometres. A point that is kept for later is stored with fix() and read with place().
local function origin() return vec(obj('/Script/Engine.Default__GameplayStatics'):GetWorldOriginLocation(S.pawn)) end
local function rebase()                   -- the enemies' stored positions follow such a move
 local o=origin() local d=S.o and sub(S.o,o) S.o=o
 if d and dot(d,d)>0 then for _,L in ipairs{S.list,S.hulls} do for _,e in ipairs(L) do e.p=along(e.p,d,1) if e.now then e.now=along(e.now,d,1) end end end end
end
local function refresh(force)
 rebase() local now=S.now if now<S.nextScan and not force then return end S.nextScan=now+0.5
 local list,hulls,by,here={},{},{},vec(S.pawn:K2_GetActorLocation())
 for _,u in ipairs(FindAllOf('GameUnit_C') or {}) do if valid(u) and u.g_Team~=0 and u.g_Team~=S.pawn.g_Team and valid(u.ParentActor) then
  local k=u:GetAddress() local e=S.by[k] or {} e.u,e.a=u,u.ParentActor
  local shut=not alive(e) and shielded(e) if shut or alive(e) then
   local p=vec(e.a:K2_GetActorLocation()) e.d=len(sub(p,here))
   if e.d<LISTED or now<S.far then
    if not e.p then local s=u.OwnerForwardSpeed local f=vec(e.a:GetActorForwardVector()) local k2=(type(s)=='number' and s>0 and s<200000) and s or 0 e.v={X=f.X*k2,Y=f.Y*k2,Z=f.Z*k2} e.p,e.t=p,now end
    if shut then hulls[#hulls+1]=e else list[#list+1]=e end by[k]=e
   end
  end
 end end
 table.sort(list,function(a,b) return a.d<b.d end) S.list,S.hulls,S.by=list,hulls,by
end
local function track()                    -- the game moves units by script, so speed comes from position differences
 local here=vec(S.pawn:K2_GetActorLocation()) for _,L in ipairs{S.list,S.hulls} do for _,e in ipairs(L) do if valid(e.a) then
  local p=vec(e.a:K2_GetActorLocation()) local dt=S.now-e.t e.d=len(sub(p,here))
  if dt>0.09 then local v={X=(p.X-e.p.X)/dt,Y=(p.Y-e.p.Y)/dt,Z=(p.Z-e.p.Z)/dt} if len(v)<150000 then local g=sub(v,e.v) local l=len(g)/dt local o=e.g or {X=0,Y=0,Z=0} e.g=dt<0.3 and l<60000 and {X=(o.X+g.X/dt)/2,Y=(o.Y+g.Y/dt)/2,Z=(o.Z+g.Z/dt)/2} or nil e.v=v else e.g=nil end e.p,e.t=p,S.now end e.now=p
 end end end
end
local function where(e) return e.now or e.p end
-- Where a shot of this speed meets the unit if it keeps its turn for up to TURN seconds and flies straight on after that. A dodging fighter turns with up to 20 g: in the
-- 0.6 s that a slug needs for a kilometre it gets 40 m away from the straight line, and a slug reaches 25 m.
local TURN=1.2
local function meet(e,from,speed)
 speed=math.max(speed,1) local at=where(e) local g,s=e.g,len(e.v) if not g or s<3000 then return lead(from,at,e.v,speed) end
 local u=unit(e.v) g=along(g,u,-dot(g,u)) local w=len(g)/s if w<0.02 then return lead(from,at,e.v,speed) end   -- w: radians per second
 local to=at for _=1,4 do local time=len(sub(to,from))/speed local b=math.min(time,TURN) local x,y=math.sin(w*b),1-math.cos(w*b)
  local rest=time-b to=along(along(at,e.v,x/w+rest*math.cos(w*b)),g,y/w/w+rest*x/w) end
 return to
end
-- The collision meshes of the most common warships (cruiser, frigate) have no shape that GetClosestPointOnCollision can measure to: it returns -1 for them. This gives the distance to the mesh's own box instead.
local function boxGap(e,p)
 local h=e.hull if not e.box then local lo,hi={},{} h:GetLocalBounds(lo,hi) lo,hi=lo.Min or lo,hi.Max or hi e.box={X={lo.X,hi.X},Y={lo.Y,hi.Y},Z={lo.Z,hi.Z}} end
 local v,k=sub(p,vec(h:K2_GetComponentLocation())),vec(h:K2_GetComponentScale()) local s=0
 for i,d in pairs{X=h:GetForwardVector(),Y=h:GetRightVector(),Z=h:GetUpVector()} do local x,b=dot(v,vec(d)),e.box[i] local g=math.max(b[1]*k[i]-x,x-b[2]*k[i],0) s=s+g*g end return math.sqrt(s)
end
local function off(e,p,far)              -- from the point p to a unit: to the surface of a ship or airship, which reaches up to 290 m from its centre, otherwise to the centre. far: beyond this distance (1 km) the surface does not matter
 local d=len(sub(where(e),p)) local h=hull(e) if not h or d>e.size+(far or 100000) then return d end
 local ok,q=pcall(function() local q=not e.box and h:GetClosestPointOnCollision(p,{},FName('None')) or -1 return q<0 and boxGap(e,p) or q end) return ok and q>=0 and math.min(d,q) or d
end
local function pass(e,p,d,l,near)        -- how close the line from p, l long in the direction d, comes to a unit. For a hull it goes along the line in steps that the distance to the surface allows, and stops at the first place nearer than `near`. Second result: how far along the line that is
 local v=sub(where(e),p) local x=dot(v,d) local at=math.max(0,math.min(l,x)) local best=len(along(v,d,-at)) if not hull(e) or best>e.size+near then return best,at end
 local t,stop=math.max(0,x-e.size-near),math.min(l,x+e.size+near) if t>stop then return best,at end
 for _=1,60 do local q=off(e,along(p,d,t)) if q<best or q<near then best,at=q,t end if q<near or t>=stop then break end t=math.min(stop,t+math.max(q-near,near*0.5,200)) end return best,at
end
local function fix(p) return {p=p,o=origin()} end
local function place(q) return along(q.p,sub(q.o,origin()),1) end
local function nose() return vec(S.pawn.ThirdPersonModel:GetForwardVector()) end   -- where the visible aircraft points, as for the stock gun and railgun: in a hard turn 18 degrees ahead of the actor, which keeps to the flight path, and in a stall at any angle to it
local function current()                  -- the unit the player has selected
 local u=S.pawn.t_CurrentTarget if valid(u) then local e=S.by[u:GetAddress()] if e and alive(e) then return e end end
end
local function inFront(n,cone,range,strict)   -- selected target first, wherever it is (strict: only inside the cone), then the enemies nearest the nose
 local o,f=vec(S.pawn:K2_GetActorLocation()),nose() local L={} local c=current()
 for _,e in ipairs(S.list) do if alive(e) and e.d<(range or RANGE) then local x=dot(unit(sub(where(e),o)),f) if x>math.cos(math.rad(cone)) or e==c and not strict then L[#L+1]={e=e,s=(e==c and -1e9 or 0)+e.d*(2-x)} end end end
 table.sort(L,function(a,b) return a.s<b.s end) local R={} for i=1,math.min(n,#L) do R[i]=L[i].e end return R
end
local function hurt(e,d,quiet)            -- quiet: without the HIT message, unless it destroys the target. One odd target must not stop the rest
 return pcall(function() e.a:ApplyHit(d,not (quiet and d<e.a.g_Health) and S.unit or nil) end)
end
local function later(delay,f) S.jobs[#S.jobs+1]={t=S.now+delay,f=f} end

---------------------------------------------------------------- weapons
local function scale() return S.od and CFG.overdrive.damage_scale or CFG.damage_scale end
local function pierces(from,d,speed,life,falls)     -- a slug, or the shell of an overload with its own speed, goes through the protection of a hull, as the stock railgun's does, unless it will meet an airship with stages: that would destroy it before its last stage. In the airship's frame, since both move. falls: the shot drops, so that no straight line tells whom it meets: no such airship may be there at all
 for _,e in ipairs(S.hulls) do if e.staged and shielded(e) then local v=sub(along({X=0,Y=0,Z=0},d,speed or SLUG_SPEED),e.v) if falls or pass(e,from,unit(v),len(v)*(life or 5),11000)<11000 then return false end end end return true
end
local function burstSpeed() local v=S.od and CFG.overdrive.railgun_speed*100 or 0 v=v>0 and v or SLUG_SPEED return v,math.min(15,BURST_REACH/v) end   -- and for how long its slugs fly
local function slug(from,d,damage,life,speed,radius)   -- speed and radius: other than the boss's
 S.mine=true local ok,a=pcall(spawn,'slug',from,rot(d),1,function(p) p.g_Team=S.pawn.g_Team p.g_Owner=S.unit p.g_BaseDamage=damage or CFG.slug_damage*scale() if life then p.LifeSpan=life end if speed then p.ProjectileSpeed=speed*0.036 end if radius then p.TraceRadius=radius end p.PenetrateImmunity=pierces(from,d,speed,life) end) S.mine=false assert(ok,a) return a
end
local function shell(from,d,set)            -- one more shell of the aircraft's gun; set: gives it its values
 S.mine=true local ok,a=pcall(spawn,'shell',from,rot(d),1,function(p) p.g_Team=S.pawn.g_Team p.g_Owner=S.unit set(p) end) S.mine=false assert(ok,a) return a
end
local function noTrace(a) if valid(a.RailgunStartRef) then a.RailgunStartRef:K2_DestroyActor() end end   -- without the red line that marks a slug's path on the radar for 20 s
-- The game lets a slug's trail hurt only the player: 3 damage a second to whoever is on it, for 5.9 s. This does the same to enemies.
local TRAIL_TIME,TRAIL_RADIUS=5.9,1200
local function trail(from,d,a)            -- a: the slug, whose trail ends where it is
 if CFG.trail_damage<=0 then return end
 S.trails[#S.trails+1]={from=fix(from),d=d,a=a,t=S.now,head=0,hit={}} S.busy=math.max(S.busy,S.now+TRAIL_TIME) S.far=math.max(S.far,S.busy)
end
local function trailTick()
 if #S.trails==0 or S.now<S.trailAt then return end S.trailAt=S.due(S.trailAt,0.1)
 for i=#S.trails,1,-1 do local r=S.trails[i] local age=S.now-r.t
  if age>TRAIL_TIME then table.remove(S.trails,i)
  else
   local from=place(r.from) if valid(r.a) then r.head=math.max(r.head,dot(sub(vec(r.a:K2_GetActorLocation()),from),r.d)) end local head=r.head   -- a slug that has struck the ground stays there
   for _,e in ipairs(S.list) do if alive(e) then local v=sub(where(e),from) local k=dot(v,r.d) local key=e.u:GetAddress() local w=r.hit[key] or {due=-9} r.hit[key]=w
    if k<=0 or k>=head then w.side=nil      -- not beside the trail: whatever it does there is no crossing
    else local side=along(v,r.d,-k) local old=w.side and S.now-w.t<0.5 and w.side or side w.side,w.t=side,S.now
     local step=sub(side,old) local q=dot(step,step) q=q>0 and math.max(0,math.min(1,-dot(old,step)/q)) or 1   -- a fast target crosses the trail between two checks
     if S.now>=w.due and len(along(old,step,q))<=TRAIL_RADIUS and hurt(e,CFG.trail_damage*scale(),true) then w.due=(S.now-w.due<0.3 and w.due or S.now)+1 S.count.trailHits=S.count.trailHits+1 end
    end
   end end
  end
 end
end
local function flash(at,scale,life,attachTo)
 local a=spawn('flash',at,{Pitch=0,Yaw=0,Roll=0},scale,function(a) a.TimeRemaining=life end)
 if attachTo then a.RootComponent:K2_AttachToComponent(attachTo,FName('None'),1,1,1,false) end a:SetLifeSpan(life+0.5) return a
end
local function burst(at,scale) obj('/Script/Engine.Default__GameplayStatics'):SpawnEmitterAtLocation(S.pawn,obj(PATH.burst),at,{Pitch=0,Yaw=0,Roll=0},{X=scale,Y=scale,Z=scale},true,0,true) end   -- a small explosion, for show
local function sound(kind,volume,pitch)   -- in the pilot's ears: the weapons themselves sound from where they are, too far away to hear
 if CFG.sound_volume>0 then obj('/Script/Engine.Default__GameplayStatics'):PlaySound2D(S.pawn,obj(PATH[kind]),volume*CFG.sound_volume,pitch,0,nil,nil,false) end
end
-- The slugs start 30 m under the nose: from the nose itself, the outside camera flies through their trails and the screen stays white for two seconds. Near the ground they start higher.
local function below(at)
 local down=along({X=0,Y=0,Z=0},vec(S.pawn.ThirdPersonModel:GetUpVector()),-1) local hit={}
 local found=obj('/Script/Engine.Default__KismetSystemLibrary'):LineTraceSingle(S.pawn,at,along(at,down,4500),0,false,{S.pawn},0,hit,true,{R=0,G=0,B=0,A=0},{R=0,G=0,B=0,A=0},0)
 return along(at,down,found and math.max(0,(hit.OutHit or hit).Distance-1500) or 3000)
end
-- Slugs fly for seconds, so those on their way count as well: an enemy gets as many as should destroy it, then the next one in L gets them.
-- Once every enemy has enough, the rest go to the least covered one; with `most`, none when each has `most` times enough.
-- A fighter turns away from most slugs, so it is worth a whole burst beyond a kilometre or two; other units rarely move out of the way.
local function slugHits(e,d,speed) return e.a:GetClass():GetFName():ToString():find('Fighter',1,true) and math.max(0.12,math.min(0.9,60000/d*((speed or SLUG_SPEED)/SLUG_SPEED)^2)) or 0.9 end
local function slugDamage() return S.od and CFG.overdrive.slug_damage or CFG.slug_damage*scale() end   -- of the burst; a sphere's slug has slug_damage*scale()
local function flies(e) return e.a:GetClass():GetFName():ToString():find('Air',1,true)~=nil end
-- The selected target, when it is first in L and takes several slugs, gets them before anybody else. Otherwise the next slug goes where it adds most to a kill: a second one follows a first only when nobody else
-- is about as easy to hit, and a tougher unit counts by the share of its remaining health that the slug takes, so that one already damaged is finished off.
-- With an aircraft selected, or nothing, a ground unit counts a third. near: further weights, by target; below 1 the selected target has no precedence.
local function share(L,from,damage,most,near,speed)
 local due,miss={},{} for i=#S.shots,1,-1 do local q=S.shots[i] if S.now>q.t then table.remove(S.shots,i) else due[q.e]=(due[q.e] or 0)+q.d*q.p miss[q.e]=(miss[q.e] or 1)*(1-q.p)^(q.d/damage) end end   -- the damage that those on their way should do, each with its own chance to hit, and the chance that all of them miss
 local best,bs,open,bv,bp local c=current() local ground=c and not flies(c)
 for _,e in ipairs(L) do local hp,p,sent=e.a.g_Health,slugHits(e,len(sub(where(e),from)),speed),due[e] or 0 local s=sent/hp
  if s<1 and damage<hp and e==c and L[1]==e and not (near and near[e]<1) then best,open,bp=e,true,p break
  elseif s<1 then local v=(damage<hp and p*math.min(1,damage/(hp-sent)) or p*(miss[e] or 1))*(near and near[e] or 1)*(ground and 1 or flies(e) and 1 or 0.33) if not bv or v>bv then best,open,bv,bp=e,true,v,p end
  elseif not open and (not bs or s<bs) then best,bs,bp=e,s,p end end
 if most and best and not open and bs>=most then return end
 local shot=best and {e=best,d=damage,p=bp,t=S.now+len(sub(where(best),from))/(speed or SLUG_SPEED)+0.2} if shot then S.shots[#S.shots+1]=shot end return best,shot
end
-- Slugs go through the protection of a hull, as the stock railgun's do.
local function strikable(e) return alive(e) or shielded(e) and not e.staged end
local function middle(e)                 -- where to aim at a unit: a hull is hit in its middle, because the nearest part can be a wing tip a few metres thick and its position can lie outside of it
 local h=hull(e) if not h then return where(e) end local p,b,q={},{},{} e.a:GetActorBounds(true,p,b,false) p=vec(p) pcall(function() if h:GetClosestPointOnCollision(p,q,FName('None'))>0 and q.X then p=vec(q) end end) return p
end
-- Whom the burst can aim at: enemies within 8 km that are within 25 degrees of the nose themselves, or whose meeting point with a slug is, so that aiming ahead by hand works as well as aiming at the enemy.
local function inAim(o,f,from)            -- a list of {the enemy, the direction to its meeting point, degrees from the nose to the nearer of the two}
 local speed,life=burstSpeed() local L={} for _,e in ipairs(inFront(300,40,SLUG_REACH,true)) do local to=meet(e,from,speed) local x=math.deg(math.acos(math.min(1,math.max(dot(unit(sub(to,o)),f),dot(unit(sub(where(e),o)),f))))) if x<25 and len(sub(to,from))<speed*life then L[#L+1]={e,unit(sub(to,from)),x} end end return L
end
-- The burst takes the hull that the nose points at, within hull_aim degrees, whether its turrets still stand or not.
local function aimHull(o,f)
 if CFG.hull_aim<=0 then return end refresh() local speed,life=burstSpeed() local best,bd for _,L in ipairs{S.hulls,S.list} do for _,e in ipairs(L) do if strikable(e) and hull(e) then
  local d=len(sub(where(e),o)) local near=1000+d*math.tan(math.rad(CFG.hull_aim)) local gap,x=pass(e,o,f,SLUG_REACH,near) if gap<near and x>0 and (not bd or x<bd) and len(sub(lead(o,where(e),e.v,speed),o))<speed*life then best,bd=e,x end end end end
 return best and {e=best,at=middle(best)}
end
-- Without the aim assist every slug flies to where the nose points: they start 30 m below it and cross the line of the nose at the distance of the enemy that the nose is on, or leads, within 5 degrees, whoever is selected; without one at 10 km, just beyond those it looks at, so that they stay within 40 m of that line all the way.
-- With it, an enemy gets up to twice the slugs it should take, in case some miss. A slug that is left over, or has nobody in reach, joins a cone: the first slug of the burst flies along the nose, the others evenly around it.
local function noseShot(i,turn)
 local speed,life=burstSpeed() local c=current() local o,f=vec(S.pawn:K2_GetActorLocation()),nose() local from=below(along(o,f,1500)) local d
 if not CRIMSON.aim then local far,b=1000000,math.cos(math.rad(5)) for _,e in ipairs(inFront(300,40,nil,true)) do for _,to in ipairs{meet(e,from,speed),where(e)} do local v=sub(to,o) local x=dot(unit(v),f) if x>b then far,b=math.max(30000,len(v)),x end end end d=unit(sub(along(o,f,far),from)) end
 local aim=not d and aimHull(o,f) if aim then local v=sub(lead(from,aim.at,aim.e.v,speed),from) if (alive(aim.e) or pierces(from,unit(v),speed,life)) and share({aim.e},from,slugDamage(),2,nil,speed) then d=unit(v) end end
 if not d then local L,to,near={},{},{} for _,q in ipairs(inAim(o,f,from)) do local e=q[1] L[#L+1]=e to[e]=q[2] near[e]=e==c and 2 or 1+math.max(0,1-q[3]/6) end
  local e=share(L,from,slugDamage(),2,near,speed) d=e and to[e] end
 if not d and i>0 then local r=math.tan(math.rad(CFG.railgun_cone)) local q=turn+i*2*math.pi/(CFG.railgun_slugs-1) d=unit(along(along(f,vec(S.pawn.ThirdPersonModel:GetRightVector()),r*math.cos(q)),vec(S.pawn.ThirdPersonModel:GetUpVector()),r*math.sin(q))) end
 d=d or f local a=slug(from,d,slugDamage(),life,speed,not CRIMSON.aim and CFG.railgun_radius>0 and CFG.railgun_radius*100) trail(from,d,a) if S.od then S.od.splitSlug(S,a,from) end
 if i>0 then sound('shot',1.5,0.8) end   -- every slug has the railgun's sound, but takes it along, and after the first one no other is heard
end
local function railBurst()                -- replaces the stock single shot
 S.count.burst=S.count.burst+1 S.busy=math.max(S.busy,S.now+2+CFG.railgun_slugs*0.21) S.far=math.max(S.far,S.busy) S.nextScan=0 local turn=math.random()*2*math.pi
 for i=0,CFG.railgun_slugs-1 do later(i*0.21,function() noseShot(i,turn) end) end
end

-- The boss's missiles home on the player without a lock, so each one gets a target here. In a turning fight they pass
-- within metres of a fighter without touching it; the fuse explodes them at their closest point.
local function missileDamage() return S.od and CFG.overdrive.missile_damage or CFG.missile_damage*CFG.damage_scale end
local MISSILE_HITS=0.8                    -- share of the missiles that are expected to hit
local MISSILE_LOCK=900000                 -- lock-on range of the slot, as long as the stock BML-U's
local MISSILE_LIFE=14                     -- seconds; the boss's own burn out after 8, which would not reach that far
local MISSILE_TOP=111111                  -- a missile's top speed; the game's own number for it goes on rising
local function missileReach() return math.max(550000,math.min(1400000,606500+460000*math.log(0.0887/(S.step or 0.02)))) end   -- how far one flies in that time. It gains speed with every frame: 6.1 km at 11 frames per second, 10.3 at 24, 13.1 at 50
-- One target takes the full damage from the first missile_full_hits missiles of a volley and extra_hit_share of it from each one after that.
local function worth(n,had) local h=n*MISSILE_HITS local k=math.max(0,CFG.missile_full_hits-had) return missileDamage()*(math.min(h,k)+math.max(0,h-k)*CFG.extra_hit_share),h>=k and CFG.extra_hit_share<1 and CFG.missile_full_hits>0 end   -- the damage that n more missiles of a volley are expected to do to a target that `had` of them have hit, and whether still more would do less
-- A target gets missiles until those expected to hit would destroy it, or until more would do less, then the next target gets them:
-- the locked ones first, then the selected one, then those nearest the nose. Once every target has enough, the rest go to the least covered one.
local function assign(m,L)
 local due={} for _,o in ipairs(S.missiles) do if o~=m and o.e then local q=due[o.e] or {} due[o.e]=q q[o.volley]=(q[o.volley] or 0)+1 end end   -- by target and volley, since each volley has its own full hits
 local best,bs for _,e in ipairs(L) do local k,q=e.u:GetAddress(),due[e] or {} local d,less=worth(q[m.volley] or 0,m.volley[k] or 0) for v,n in pairs(q) do if v~=m.volley then d=d+worth(n,v[k] or 0) end end local s=d/e.a.g_Health if s<1 and not less then best=e break end if not bs or s<bs then best,bs=e,s end end
 m.aim=nil if best and S.od and not hull(best) then local r=randomDir() local k=100*(CFG.overdrive.missile_scatter or 0)*math.random()^0.5 m.aim={X=r.X*k,Y=r.Y*k,Z=r.Z*k*0.5} end
 m.e,m.rel,m.gap,m.f=best,nil,nil,nil if best then m.a.t_Target=best.u m.a.t_TargetAvail=true end return best
end
local function reachable(L)               -- those a missile can catch before it burns out; if there are none, all
 local o,far=vec(S.pawn:K2_GetActorLocation()),missileReach() local R={} for _,e in ipairs(L) do if len(sub(along(where(e),e.v,MISSILE_LIFE),o))<far then R[#R+1]=e end end return #R>0 and R or L
end
local function inSight(e)                 -- no ground or building between the aircraft and the enemy, looked up twice a second. Only fixed scenery counts ({0}: the object type WorldStatic), not an aircraft or a missile that crosses the line
 if S.now>=(e.sightAt or 0) then e.sightAt=S.now+0.5 local o=vec(S.pawn:K2_GetActorLocation()) local v=sub(where(e),o) v.Z=v.Z+300 local none={R=0,G=0,B=0,A=0}
  e.hidden=obj('/Script/Engine.Default__KismetSystemLibrary'):LineTraceSingleForObjects(S.pawn,o,along(o,v,math.max(0,1-1500/math.max(len(v),1))),{0},false,{S.pawn,e.a},0,{},true,none,none,0) end return not e.hidden
end
-- The units with a red box on the HUD get theirs before all others, and those behind a hill or a wall, where most missiles would strike it, after all others, unless the player has selected them. The game empties the list of locks at the first missile, so the salvo keeps it.
local function locked(L,fresh)
 local T=S.pawn.t_CurrentLockedTarget if fresh or #T>0 then S.locks={} for i=1,#T do local u=T[i] local e=valid(u) and S.by[u:GetAddress()] if e then S.locks[#S.locks+1]=e end end end S.launched=S.now
 local A,B,c={},{},current() for _,e in ipairs(L) do local Q=(e==c or inSight(e)) and A or B Q[#Q+1]=e end
 local R,had={},{} for _,Q in ipairs{S.locks,A,B} do for _,e in ipairs(Q) do if alive(e) and not had[e.u:GetAddress()] then had[e.u:GetAddress()]=true R[#R+1]=e end end end return R
end
local function salvoSize()
 local n=S.od and CFG.overdrive.missile_count or CFG.missile_count if type(n)~='table' then return n end return n[not S.od and CFG.unlock_all_weapons and #n or math.min(S.phase,#n)]
end
local function missileStart(a)
 refresh() S.busy=math.max(S.busy,S.now+MISSILE_LIFE+4) S.far=math.max(S.far,S.busy) a.g_BaseDamage=0 a.MissileLifetime=MISSILE_LIFE a:SetLifeSpan(45)   -- its smoke stays in the air for half a minute after the flight. The script deals the damage; with both, a missile that touches its target would hit twice
 local fresh=not S.volley or S.now-S.launched>1.5 or S.volley.n<=0 if fresh then S.volley={n=salvoSize()} end S.volley.n=S.volley.n-1   -- a new volley: the last one is complete, or was broken off. In an overload one can follow the last without a gap, and a stutter of the game can make a gap within one. n: its missiles still to come; by a unit's address: how many have hit it
 local m={a=a,volley=S.volley,t=S.now,stop=S.now+MISSILE_LIFE+2,look=0,weave={4+3*math.random(),6.28*math.random(),4+3*math.random(),6.28*math.random()}} S.missiles[#S.missiles+1]=m
 assign(m,reachable(locked(inFront(300,45),fresh)))
end
local function retarget(m)                -- the target is gone: take another one the missile can still turn to
 if S.now<m.look then return end m.look=S.now+0.3
 local o,f=vec(m.a:K2_GetActorLocation()),vec(m.a:GetActorForwardVector()) local L={}
 for _,e in ipairs(S.list) do if alive(e) then local d=sub(where(e),o) local l=len(d) if l<300000 and dot(d,f)>l*0.5 then L[#L+1]={e=e,l=l} end end end
 table.sort(L,function(a,b) return a.l<b.l end) for i,x in ipairs(L) do L[i]=x.e end
 if assign(m,L) then S.count.retargets=S.count.retargets+1 end
end
-- The game's own guidance weaves by an amount that depends on the frame rate. One second after the launch the script keeps
-- the missile's heading itself and turns it towards the point where missile and target would meet, `rate` degrees per second. A micro-missile
-- turns up to twice as fast when its circle would otherwise lead past the target, and weaves around that heading, as the boss's do, until it is near. rel: from the missile to the target, step: its change since the last tick
local WEAVE=8                             -- degrees
local function steer(m,rel,step,dt,rate)   -- m.speed, m.dir: as the missile flies now
 local v=m.speed if dt<=0 or S.now<m.t+1 or not (v>1000) then return end
 local g=m.dir local f=m.f or g local vt={X=step.X/dt+g.X*v,Y=step.Y/dt+g.Y*v,Z=step.Z/dt+g.Z*v}
 local t=math.min(len(rel)/v,3) local d=unit({X=rel.X+vt.X*t,Y=rel.Y+vt.Y*t,Z=rel.Z+vt.Z*t})
 local c=dot(f,d) if c<0 then return end
 if not m.f then m.a.l_YawSpeed=0 m.a['l_Turn speed']=0 end
 local a=math.acos(math.min(1,c)) if m.weave then rate=math.max(rate,math.min(2*rate,math.deg(2.2*v*math.sin(a)/math.max(len(rel),1)))) end local k=a>0 and math.min(1,math.rad(rate)*dt/a) or 1
 m.f=unit({X=f.X+(d.X-f.X)*k,Y=f.Y+(d.Y-f.Y)*k,Z=f.Z+(d.Z-f.Z)*k}) local r,q=rot(m.f),m.weave
 if q then local w=WEAVE*math.max(0,math.min(1,(len(rel)-20000)/40000)) r={Pitch=r.Pitch+w*math.sin(S.now*q[1]+q[2]),Yaw=r.Yaw+w*math.sin(S.now*q[3]+q[4]),Roll=0} end m.a:K2_SetActorRotation(r,true)
end
local function fuse(dt) local r=(S.od and CFG.overdrive or CFG).missile_fuse return r<=0 and 0 or r*100+100000*math.max(0,math.min(0.06,dt)-0.035) end   -- dt: time since the missile's last step. At a low frame rate it steers in large steps and passes farther off, 40-50 m at 20 frames per second
local function missileHit(m,e,at)
 local k=e.u:GetAddress() local n=(m.volley[k] or 0)+1 m.volley[k]=n
 if hurt(e,missileDamage()*(n>CFG.missile_full_hits and CFG.extra_hit_share or 1)) then S.count.missileHits=S.count.missileHits+1 end if S.od then guard('flak burst',S.od.flakBurst,S,e,at) end end
local function touched(m)                 -- a missile that is gone: has it run into somebody since the last tick?
 if not m.pos then return end refresh() local at,stop=place(m.pos),valid(m.a) and vec(m.a:K2_GetActorLocation()) local way=stop and sub(stop,at) local far,near=way and len(way) or m.speed*math.min(0.1,S.now-m.seen),math.max(1500,fuse(S.now-m.seen)) local dir=way and far>1 and unit(way) or m.dir local best,bd,x=nil,near,0   -- stop: where it lies, so that nobody behind the hill that it struck is hit
 for _,e in ipairs(S.list) do if alive(e) then local d,k=pass(e,at,dir,far,near) if d<bd then best,bd,x=e,d,k end end end
 if best then missileHit(m,best,stop or along(at,dir,x)) end
end
local function missileTick()
 local at={} local function spot(e) local p=at[e] if not p then p=vec(e.a:K2_GetActorLocation()) at[e]=p end return p end   -- a target's place is asked for once per tick, however many missiles it has
 for i=#S.missiles,1,-1 do local m=S.missiles[i]
  if S.now>m.stop then table.remove(S.missiles,i) elseif not valid(m.a) or m.up and not m.a.s_launched then table.remove(S.missiles,i) touched(m)   -- one that has exploded stays for seconds, motionless
  else
   if m.a.s_launched then m.up=true m.here=vec(m.a:K2_GetActorLocation()) m.pos,m.dir,m.speed,m.seen=fix(m.here),vec(m.a:GetActorForwardVector()),math.min(m.a.p_CurrentForwardSpeed,MISSILE_TOP),S.now end   -- from the start and also without a target: it may run into somebody
   local e=m.e
   if not m.up then elseif not (e and alive(e)) then retarget(m)
   else
    local u=S.now<m.t+1.5 and m.a.t_Target if u and not valid(u) or u and u:GetAddress()~=e.u:GetAddress() then m.a.t_Target=e.u m.a.t_TargetAvail=true end   -- the launcher sets its own target after the launch
    local rel=sub(spot(e),m.here) local old=m.rel or rel local dt=m.rel and S.now-m.at or 0 m.rel,m.at=rel,S.now
    local step=sub(rel,old) local k=dot(step,step) k=k>0 and math.max(0,math.min(1,-dot(old,step)/k)) or 1   -- closest point since the last tick
    local gap=hull(e) and off(e,m.here) local leaves=gap and m.gap and gap>m.gap and m.gap<fuse(dt) m.gap=gap or nil local skim=leaves and place(m.skim) m.skim=gap and m.pos   -- it flies past a hull; one that strikes it is a case for touched(). skim: where it was nearest
    if not m.armed then m.armed=S.now+(dot(rel,m.dir)>0 and 0 or 0.3) end   -- the fuse waits 0.3 s if the target is behind at the start: every missile would explode at the aircraft's tail
    if S.now>=m.armed and (leaves or len(along(old,step,k))<fuse(dt) and (k<1 or len(rel)<1500)) then table.remove(S.missiles,i) missileHit(m,e,skim or sub(spot(e),along(old,step,k))) m.a:ForceExplosion()
    elseif CFG.missile_turn>0 then steer(m,m.aim and along(rel,m.aim,1) or rel,step,dt,CFG.missile_turn) end
   end
  end
 end
end

-- Where n Cordium spheres open: one on each target that no earlier sphere covers yet, the rest around those, apart from each
-- other and mostly level, as the boss scatters his. Without this a close formation gets the whole salvo in one place.
local COVERED=35000                       -- a target this near to a sphere's centre needs none of its own
local function pursuers()                 -- the enemy aircraft behind this one, within 4 km, the nearest first
 local o,f=vec(S.pawn:K2_GetActorLocation()),nose() local L={} for _,e in ipairs(S.list) do if alive(e) and e.d<400000 and flies(e) and dot(unit(sub(where(e),o)),f)<-0.5 then L[#L+1]=e end end
 table.sort(L,function(a,b) return a.d<b.d end) return L
end
local function spherePlaces(n,T)          -- T: the targets
 local L={}
 local function gap(p) local g=1e9 for _,q in ipairs(L) do g=math.min(g,len(sub(p,q.at))) end return g end
 for _,e in ipairs(T) do local at=along(where(e),e.v,SPHERE_ARM) if #L<n and gap(at)>COVERED then L[#L+1]={e=e,at=at,off={X=0,Y=0,Z=0}} end end
 local m=#L if m==0 then return L end
 for i=m+1,n do local c,best=L[(i-1)%m+1],nil
  for _=1,30 do local r=randomDir() local k=80000+80000*math.random() local off={X=r.X*k,Y=r.Y*k,Z=math.abs(r.Z)*k*0.4} local at=along(c.at,off,1) local g=gap(at)
   if not best or g>best.g then best={e=c.e,at=at,off=off,g=g} end if g>90000 then break end end
  L[i]=best end
 return L
end
local function sphereSalvo(kind,n,back)   -- back: for the pursuers, as also when there is nobody ahead; if there are none, around the place where the aircraft is now and which it will have left when they open
 refresh() local o,f=vec(S.pawn:K2_GetActorLocation()),nose()
 local T=back and pursuers() or inFront(kind=='sphere' and 60 or n,60) if not back and #T==0 then T=pursuers() back=#T>0 end if kind=='sphere' then T=spherePlaces(n,T) end S.busy=math.max(S.busy,S.now+SPHERE_ARM+SPHERE_LIFE+3) S.far=math.max(S.far,S.busy)
 for i=1,n do
  local r=randomDir() r.Z=math.abs(r.Z) local e,off=T[(i-1)%math.max(#T,1)+1],along({X=0,Y=0,Z=0},r,120000+60000*math.random())
  if kind=='sphere' and e then e,off=e.e,e.off end
  local at=along(o,f,1500)
  local a=spawn(kind,at,rot(f),1,function(a) a.UseLaunch=kind=='railsphere' a.DamageValue=0 end)   -- the launch flag delays a rail sphere's shots until it has arrived
  a.DamageValue=0 a:SetActorEnableCollision(false) if kind=='sphere' then a.DamageCooldown=true end
  S.spheres[#S.spheres+1]={a=a,kind=kind,e=e,off=off,dir=unit({X=f.X+r.X*0.35,Y=f.Y+r.Y*0.35,Z=f.Z+r.Z*0.35}),t=S.now+(kind=='railsphere' and RAIL_ARM or SPHERE_ARM),hit=0}
  if back and not e then local q,k=S.spheres[#S.spheres],6.28*(i+0.6*math.random())/n q.dir={X=math.cos(k),Y=math.sin(k),Z=0.25*math.random()-0.075} q.pace=(60000+90000*math.random())/(q.t-S.now) end
 end
 S.sentBack[kind]=back and S.now+2 or 0 local low=back and 0.75 or 1   -- behind: a lower sound, and BACK on the HUD
 if kind=='sphere' then sound('boom',1,0.85*low) else sound('boom',0.7,1.3*low) sound('charge',1,0.8*low) end
 S.count[kind]=S.count[kind]+n log(kind..' x'..n..(#T==0 and ', no target' or ''))
end
-- A rail sphere fires five slugs by itself, always at the player: turn each one to an enemy as it appears.
-- One enemy gets slug_full_hits slugs of a salvo at full damage, further ones do extra_hit_share of it. A selected target that has got these loses its precedence.
-- In the Crimson version the first two fly wherever they like, as the boss's do. Two of the other three (Overdrive: three of all five) go to the selected target until it has enough; the rest leave it for last, so that a tough target does not cost the salvo its effect on the enemies around it.
local function sphereSlug(a)
 refresh() local from=vec(a:K2_GetActorLocation()) local q=S.firing if not q or q.t~=S.now or q.n>=5 or len(sub(q.at,from))>5000 then q={t=S.now,at=from,n=0} S.firing=q end q.n=q.n+1   -- which of its sphere's five it is
 local run=S.slugRun if not run or S.now-run.t>3 then run={} S.slugRun=run end run.t=S.now local part=1   -- the salvo; by a unit's address: how many of its slugs were aimed at it
 local d if not S.od and q.n<=2 then d=vec(a:GetActorForwardVector()) else
 local c=current() local sky=c and flies(c) local first=q.n<=(S.od and 3 or 4) and c and (CFG.extra_hit_share>=1 or CFG.slug_full_hits<=0 or (run[c.u:GetAddress()] or 0)<CFG.slug_full_hits) local L,near={},{} for _,e in ipairs(S.list) do if alive(e) then local d=len(sub(where(e),from)) if d<500000 and d>2000 then
  table.insert(L,e==c and first and 1 or #L+1,e) near[e]=(0.7+0.6*math.random())*(e==c and (first and 2 or 0.01) or sky and not flies(e) and 0.1 or 1) end end end   -- with an aircraft selected, ground units come after the aircraft near it
 local best,shot=share(L,from,CFG.slug_damage*scale(),nil,near) if best then local k=best.u:GetAddress() run[k]=(run[k] or 0)+1 if run[k]>CFG.slug_full_hits then part=CFG.extra_hit_share shot.d=shot.d*part end end
 d=best and unit(sub(meet(best,from,SLUG_SPEED),from)) or randomDir() a:K2_SetActorRotation(rot(d),true) end
 noTrace(a)
 later(0,function() if valid(a) then a.PenetrateImmunity=pierces(vec(a:K2_GetActorLocation()),d) a.g_BaseDamage=CFG.slug_damage*scale()*part a.g_Team=S.pawn.g_Team a.g_Owner=S.unit end end)   -- a tick later: the sphere writes its own side (the enemy's) and damage after this call
 S.count.sphereSlugs=S.count.sphereSlugs+1 trail(from,d,a) if S.od then S.od.splitSlug(S,a,from,true) end
end
local function sphereRadius(q) return q.kind=='sphere' and S.now>=q.t and SPHERE_RADIUS*math.min(1,q.a.TempBallSize/q.a.BallSize) or 0 end   -- as far as it is seen to reach
local function sphereTick(dt)
 for i=#S.spheres,1,-1 do local s=S.spheres[i]
  if valid(s.a) and s.kind=='sphere' then s.a.DamageValue=0 s.a.DamageCooldown=true end   -- the sphere looks for the player by itself and would report a hit of 0
  if not valid(s.a) or s.kind=='railsphere' and S.now>s.t+3 then table.remove(S.spheres,i)
  elseif S.now<s.t or s.kind=='railsphere' then   -- fly out to the target; a railgun sphere stays with it until it has fired and is gone
   local p=vec(s.a:K2_GetActorLocation()) local left=math.max(0,s.t-S.now)
   if s.e and alive(s.e) then
    local g=along(where(s.e),s.e.v,left) g={X=g.X+s.off.X,Y=g.Y+s.off.Y,Z=g.Z+s.off.Z} local d=sub(g,p) local k=math.min(1,dt/math.max(left,dt)) local step=len(d)*k
    if step>400000*dt then k=k*400000*dt/step end p=along(p,d,k)
   else p=along(p,s.dir,(s.pace or 110000)*dt) end
   s.a:K2_SetActorLocation(p,false,{},true)
  elseif S.now>s.t+SPHERE_LIFE then table.remove(S.spheres,i)
  else
   if S.now>=s.hit then s.hit=S.due(s.hit,S.od and CFG.overdrive.sphere_interval or CFG.sphere_interval) local p=vec(s.a:K2_GetActorLocation()) local r=sphereRadius(s)
    for _,e in ipairs(S.list) do if alive(e) and off(e,p)<r and hurt(e,CFG.sphere_damage*scale()) then S.count.sphereHits=S.count.sphereHits+1 end end
   end
  end
 end
end
local OTHER={sphere='railsphere',railsphere='sphere'}
local COUNT={sphere=CFG.sphere_count,railsphere=CFG.rail_sphere_count}
local function sphereReady(kind) return COUNT[kind]>0 and S.now>=S.ready[kind] end
local function nextKind() local k=S.nextSphere return not sphereReady(k) and (sphereReady(OTHER[k]) or COUNT[k]<=0) and OTHER[k] or k end
local function fireSphere(kind,back)      -- kind nil: the two in turn
 kind=kind or nextKind() if not unlocked(3) or not sphereReady(kind) then return end
 S.ready[kind]=S.now+CFG.sphere_reload/(S.haste or 1) if not S.od and S.phase<#CFG.phase_health then S.ready[OTHER[kind]]=S.ready[kind] end
 S.nextSphere=OTHER[kind] sphereSalvo(kind,COUNT[kind],back)
end
-- Flares and the AoA limiter: the stock module key works the equipped one, the second key the other.
local FLARES=0
local function byPhase(v) return type(v)=='table' and v[math.min(S.phase,#v)] or v end   -- a setting with one value per phase
-- The boss's flares: 30 in ten rows, one along his course and one 45 degrees to each side. The game's own drop, which turns the missiles away, has made the middle ones of the first two rows; these only fly.
local function fan(own)                  -- own: a drop by the mod. The game's own key makes every missile on the aircraft's list of incoming ones lose its target at the press; SpawnFlares() and the flares are only the show
 if own then local p=S.pawn local r=p.ModuleReady p:SpawnFlares() p.ModuleReady=r
  guard('decoy',function() local L=p.MissileRefCollection for i=1,#L do local m=L[i] if valid(m) and m.g_Team~=p.g_Team then m.t_TargetAvail=false end end end) end
 for i=0,9 do later(i*0.1,function() local p=S.pawn local at,f,r=vec(p:K2_GetActorLocation()),nose(),vec(p.ThirdPersonModel:GetRightVector()) at=along(at,f,-1155)
  for _,a in ipairs(i<2 and {-45,45} or {0,-45,45}) do local k=math.rad(a+4*math.random()-2) local d=along(along({X=0,Y=0,Z=0},f,math.cos(k)),r,math.sin(k))
   spawn(i==0 and 'flare' or 'dimFlare',at,rot(d),1):ObtainOwner(S.unit,a==0 and 0.95 or 0.5) end end) end
end
local function dropped(own) guard('flares',fan,own) if S.od then S.od.flares=true end end   -- flares have left the aircraft, on either key
local function stockFlares() local ready=S.pawn.ModuleReady if S.wasReady and not ready and S.pawn.g_SelectedModule==FLARES then dropped() end S.wasReady=ready end
local function secondModule(down,pressed)
 local p=S.pawn
 if p.g_SelectedModule~=FLARES or p.ModuleReady then S.moduleAt=nil else   -- the flares on the game's own key keep up with an overload; those dropped in one are ready at the same time if it ends before
  if S.od and S.od.over then S.moduleAt=S.moduleAt or S.now+CFG.flare_reload/(S.haste or 1) end if S.moduleAt and S.now>=S.moduleAt then p.ModuleReady=true S.wasReady=true S.moduleAt=nil end end
 if p.g_SelectedModule==FLARES then if down then p.HighGArm=true elseif S.armed2 then p.HighGArm=false end S.armed2=down
 elseif pressed and S.now>=S.flareAt then S.flareAt=S.now+CFG.flare_reload/(S.haste or 1) dropped(true) end
end

---------------------------------------------------------------- loadout: the stock BML-U and railgun slots carry the boss's versions
local DB='/Game/ProjectWingman/Blueprints/Data/Weapons/DWeaponDB.DWeaponDB'
local F={name='WeaponUIName_59_4D453EE94982AD0B4558838AA40B3F8C',about='WeaponDescription_61_6A4ADC544C3B00474002A69AFD2D7E57',range='LockonRange_38_7A3B2ED340660E1F3D42ABA8CA136486',reload='ReloadTime_23_EB555F2E40050CF5931AFC832699E576',ammo='WeaponAmmo_13_5462C65D40E2CA635C8CC18ACF26D88E',reloading='CurrentlyReloading_14_28C2B48C49CDA328C0677B8FA8EEA247',loaded='LoadedUp_17_157CD6464CFABED580725F85D58FDD95',launchers='WeaponArrayLength_53_F663C89E48771F2308AF1F83BF263B68'}
local function load(w)                    -- ends a weapon's reload. Without the rest a press would use a shot and launch nothing: the micro-missiles' pod has a flag of its own, and a pylon stays empty until Reload() hangs a new missile there
 local fired=w.WeaponFired w.WeaponFired=false local n=w:GetClass():GetFName():ToString() if n=='WeaponBase_BMLAA_C' then if valid(w.SalvoRef) then w.SalvoRef.w_Loaded=true end elseif n=='WeaponBase_RailgunPod_C' then S.pod,S.podUntil=w,S.now+1.5 elseif fired then w:Reload() S.hung[w:GetAddress()]={w=w,m=w.MissileRef} end
end
local function slots()
 local r={} for k=1,4 do S.pawn['WeaponArray'..k]:ForEach(function(_,x) local w=x:get() if valid(w) then local n=w:GetClass():GetFName():ToString() if n=='WeaponBase_BMLAA_C' then r[#r+1]={k,'missile',w} elseif n=='WeaponBase_RailgunPod_C' then r[#r+1]={k,'rail',w} end end end) end return r
end
-- The stock railgun's 30 s reload keeps running when phase 2 shortens it, and a launcher that has fired its last shot of phase 1 does not load the new ones by itself: both weapons are ready at once.
local function bothReady()
 for _,s in ipairs(slots()) do local row=S.pawn.w_WeaponInventory[s[1]] if row[F.ammo]>0 and (row[F.reloading]>0 or row[F.loaded]<1) then S.hurried=true row[F.reloading]=0 row[F.loaded]=1 load(s[3]) end end
end
-- Weapon descriptions follow the language of the game's own ones: a translation pak leaves the language setting on English.
local function about(en,zh)
 local s=obj(DB):FindRow('MSSL')[F.about]:ToString() return text(s:find('[\228-\233][\128-\191][\128-\191]') and not s:find('\227[\129-\131]') and zh or en)   -- Chinese characters and no Japanese kana
end
-- Puts a weapon of the game's own table into the empty fourth slot. v: values that replace the table's; index 4 is the slot.
-- S.fourth: the weapon in the slot is ours. If another mod has filled the slot, its weapon stays.
local function fourthWeapon(row,v)
 local p=S.pawn if #p.w_WeaponInventory>3 then log('fourth slot taken, no '..row) return end
 p:Weapon_AddWeapon(obj(DB):FindRow(row),1,3,0) for k,x in pairs(v) do p.w_WeaponInventory[4][F[k]]=x end S.fourth,S.armed[4]=true,true   -- armed: the HUD shows its ammunition before it is first selected
end
-- Leaves slot 1 with one launcher instead of two. The game fires them in turn, so the counter goes back to the first.
local function oneLauncher(row)
 local p=S.pawn local L={} p.WeaponArray1:ForEach(function(_,x) L[#L+1]=x:get() end) if #L<2 then return end
 for _,w in ipairs(L) do if not valid(w) or w:GetClass():GetFName():ToString()~='WeaponBase_MSSL_C' then log('slot 1 holds another weapon, launchers unchanged') return end end
 local new=obj(DB):FindRow(row) p.WeaponArray1:Empty() for _,w in ipairs(L) do if valid(w.MissileRef) then w.MissileRef:K2_DestroyActor() end w:K2_DestroyActor() end
 p:Weapon_AddWeapon(new,1,0,0) local r=p.w_WeaponInventory[1] r[F.launchers],r[F.loaded],r[F.reloading]=1,1,0 p.LastWeaponFired[1]=0
end
-- Calls f(missile) once for every missile that leaves the launchers of slot k.
local function launches(k,f)
 S.pawn['WeaponArray'..k]:ForEach(function(i,x) local w,n=x:get(),k*10+i if valid(w) then local m=w.MissileRef
  if not (valid(m) and m.s_launched) then S.taken[n]=nil elseif S.taken[n]~=m:GetAddress() then S.taken[n]=m:GetAddress() f(m) end
 end end)
end
local function takeAway(m) m.g_BaseDamage=0 m:SetActorHiddenInGame(true) m:SetActorEnableCollision(false) m:DestroyMissile() end
-- Without the EUBM the fourth slot fires the spheres, the two types in turn: in the Crimson version from phase 3. It is loaded when one of them is ready.
local function orbs()
 S.orb=true local kinds={} S.pawn.w_WeaponInventory:ForEach(function(_,x) kinds[x:get()[F.name]:ToString()]=true end)   -- a second weapon of a kind the aircraft has would join the first one's slot
  fourthWeapon(kinds.HVSM and 'HISM' or 'HVSM',{name=text('ORB'),about=about('Cordium and railgun spheres','碳铀球与轨道炮球'),range=9000,ammo=1,reload=1})
end
local function sphereSlot()
 if has('eubm') or not unlocked(3) then return end if not S.orb then orbs() end if not S.fourth then return end
 launches(4,function(m) takeAway(m) fireSphere() end)
 local row=S.pawn.w_WeaponInventory[4] local n=(sphereReady('sphere') and 1 or 0)+(sphereReady('railsphere') and 1 or 0) local ready=n>0 if not S.od and S.phase<#CFG.phase_health then n=math.min(n,1) end
 S.pawn.WeaponArray4:ForEach(function(_,x) local w=x:get() if valid(w) then
  row[F.ammo]=n row[F.reloading]=ready and 0 or 1 row[F.loaded]=ready and 1 or 0 w.WeaponFired=not ready if valid(w.MissileRef) and not w.MissileRef.s_launched then w.MissileRef:SetActorHiddenInGame(true) end
 end end)
end
local function rearm()
 for _,s in ipairs(slots()) do local k,kind,w=s[1],s[2],s[3]
  if not S.armed[k] and (kind=='missile' or unlocked(2)) then S.armed[k]=true
   local row=S.pawn.w_WeaponInventory[k] local am=CFG.missile_ammo if type(am)=='table' then am=am[unlocked(2) and #am or 1] end row[F.ammo]=kind=='missile' and am or CFG.railgun_ammo row[F.reload]=kind~='missile' and CFG.railgun_reload or CFG.missile_reload if kind=='missile' then row[F.range]=MISSILE_LOCK/100 end
  end
  if kind=='missile' then local n=salvoSize() local v=w.SalvoRef if valid(v) and not v.w_Firing and (v.w_SalvoProjectileCount~=n or v.w_ProjectileClass:GetAddress()~=obj(PATH.missile):GetAddress()) then v.w_SalvoProjectileCount=n v.w_FireDelay=n>36 and 0.025 or n>24 and 0.035 or 0.07 v.w_ProjectileClass=obj(PATH.missile) end end
 end
end

---------------------------------------------------------------- phases
-- The game ends the flight as soon as the real health reaches zero, so the aircraft carries a large reserve instead. Each
-- tick takes the damage out of the current phase's bar (S.hp of S.full, shown on the HUD as 0-100%) and refills the reserve.
local RESERVE=100000
local function beginPhase(n)
 S.phase=n S.full=CFG.phase_health[n] S.hp=S.full S.holdAt=nil S.guard=S.now+byPhase(CFG.guard_time) S.pawn.g_Health=RESERVE
 log('phase '..n)
end
local function smoke()                    -- the boss's two smoke trails of phase 4, moved from the wing to the tail to keep the view clear
 if not CFG.phase_look then return end
 local gs,fx,m=obj('/Script/Engine.Default__GameplayStatics'),obj(PATH.smoke),S.pawn.ThirdPersonModel
 for _,v in ipairs{{-900,-180,0.4},{-900,180,0.6}} do gs:SpawnEmitterAttached(fx,m,FName('None'),{X=v[1],Y=v[2],Z=-250},{Pitch=0,Yaw=0,Roll=0},{X=v[3],Y=v[3],Z=v[3]},0,false,0,true) end
 if valid(S.pawn.Contrail) then S.pawn.Contrail:SetVisibility(false,false) end   -- like him it draws no white contrails any more, high up
end
-- Visible phases: the colour and length of the afterburner flame, a glow on the tail and one in the cockpit.
local TIPS={{-1017,411,280},{-1017,-411,280}}          -- the fin tips, where a phase change bursts into light
local FLAME={{R=1,G=0.4,B=0.03,A=1},{R=0.9,G=0.12,B=0,A=1},{R=1,G=0.03,B=0.02,A=1},{R=1,G=0,B=0.05,A=1}}
local LONG={{1,1},{1.25,1},{1.6,1.05},{2,1.15}}          -- length and width of the flame against the game's own
local LAMP={{R=6,G=6,B=6,A=1},{R=6,G=6,B=6,A=1},{R=25,G=3,B=1,A=1},{R=60,G=1,B=1,A=1}}   -- the small lamps beside the engines
local SHINE={{R=1,G=0.35,B=0.03,A=1},{R=1,G=0.35,B=0.03,A=1},{R=1,G=0.1,B=0.01,A=1},{R=1,G=0.01,B=0.02,A=1}}
local LIGHTS={{-900,0,500,2000,{0,120000,260000,450000}},{700,0,60,300,{0,700,1300,2000}}}   -- place, reach, brightness by phase
local function look()
 if not CFG.phase_look then return end
 local new=S.lookPhase~=S.phase S.lookPhase=S.phase
 for i,v in ipairs(TIPS) do local a=S.tips[i]
  if not valid(a) then a=flash(vec(S.pawn:K2_GetActorLocation()),0.1,1e6,S.pawn.ThirdPersonModel) a:K2_SetActorRelativeLocation({X=v[1],Y=v[2],Z=v[3]},false,{},true) S.tips[i]=a   -- it begins with the burst: hidden here, shown by show()
   a.ParticleSystem:SetHiddenInGame(true,false) local f=a.ChildActor.ChildActor if valid(f) then f.LensFlare:SetHiddenInGame(true,false) end end a:SetLifeSpan(3)
 end
 for i,v in ipairs(LIGHTS) do local n=math.min(S.phase,4) local bright=v[5][n]
  if bright>0 then local a,made=S.lights[i]
   if not valid(a) then made=true a=spawn('light',vec(S.pawn:K2_GetActorLocation()),{Pitch=0,Yaw=0,Roll=0},1,function(p) p.PointLightComponent:SetMobility(2) end) S.lights[i]=a
    local l=a.PointLightComponent l:SetIntensityUnits(0) l:SetAttenuationRadius(v[4]) l:SetCastShadows(false)
    a:K2_AttachToComponent(S.pawn.ThirdPersonModel,FName('None'),0,0,0,false) a:K2_SetActorRelativeLocation({X=v[1],Y=v[2],Z=v[3]},false,{},true)
   end
   if new or made then a.PointLightComponent:SetIntensity(bright) a.PointLightComponent:SetLightColor(SHINE[n],true) end a:SetLifeSpan(3)
  end
 end
 if new then local n=math.min(S.phase,4) local k=LONG[n]
  S.pawn.a_AfterburnersMesh:ForEach(function(i,x) local m=x:get() if valid(m) then local q=S.flame[i] if not q then q=vec(m.RelativeScale3D) S.flame[i]=q end m:SetRelativeScale3D({X=q.X*k[1],Y=q.Y*k[2],Z=q.Z*k[2]}) end end)
  local h=S.pawn.ThirdPersonModel:GetMaterial(0) if valid(h) then h:SetVectorParameterValue(FName('EmissiveColor'),LAMP[n]) end
 end
 local c=new and FLAME[math.min(S.phase,4)]
 if c then
  S.pawn.a_AfterburnersMesh:ForEach(function(_,x) local m=x:get():GetMaterial(0) if valid(m) then m:SetVectorParameterValue(FName('BaseColor'),c) m:SetScalarParameterValue(FName('Multiplier'),750*S.phase) end end)
  S.pawn.a_AfterburnerEmissive:ForEach(function(_,x) local m=x:get():GetMaterial(0) if valid(m) then m:SetVectorParameterValue(FName('InnerColor'),c) end end)
 end
end
-- The standard livery gives way to the boss's; one that the player chose in the hangar stays.
local function livery()
 if not CFG.boss_livery then return end
 for _,k in ipairs{'ThirdPersonModel','CockpitThirdPersonSkeletal'} do local c=S.pawn[k] local m=valid(c) and c:GetMaterial(0)
  if m and valid(m) and m:GetClass():GetFName():ToString()=='MaterialInstanceDynamic' then local t=m:K2_GetTextureParameterValue(FName('Aircraft_BaseColor'))
   if valid(t) and t:GetFName():ToString()=='PWMk1_01' then for _,q in ipairs{'Aircraft_BaseColor','Aircraft_AdvancedColor'} do m:SetTextureParameterValue(FName(q),obj(PATH.livery)) end end
  end
 end
end
-- A phase change widens the view for a moment. The game moves the same value: whatever it sets in the meantime is the value to go back to.
local function kick()
 if CFG.phase_kick<=0 then return end
 local s,cam,base,set=S local on=s.kick s.kick=S.pawn:GetGameTimeSinceCreation() if on then return end   -- one is under way: it starts again. Two at once would take each other's values for the game's
 local function back() if cam and valid(cam) then cam:SetFieldOfView(base) end cam=nil end s.unkick=function() back() s.kick=nil end
 loop(10,function()
  if S~=s or not s.kick then return true end if not valid(s.pawn) then back() s.kick=nil return true end   -- finish() has called back() then: the camera may be gone with its level
  local t=s.pawn:GetGameTimeSinceCreation()-s.kick local c=s.pawn.c_ActiveCamera if t>0.9 or not valid(c) then back() s.kick=nil return true end
  if cam and c:GetAddress()~=cam:GetAddress() then back() end
  if not cam then cam,base=c,c.FieldOfView elseif math.abs(c.FieldOfView-set)>0.01 then base=c.FieldOfView end
  local k=t<0.12 and t/0.12 or math.max(0,1-(t-0.12)/0.75) set=base+CFG.phase_kick*k*k*(3-2*k) c:SetFieldOfView(set)
 end)
end
local function readySlot(k)                -- ends the running reloads of one slot, no more than there are shots left
 local row=S.pawn.w_WeaponInventory[k] local n=math.min(row[F.reloading],row[F.ammo]-row[F.loaded]) S.hurried=true S.late[k]=nil if n<=0 or k==4 and S.orb and S.fourth then return end
 S.pawn['WeaponArray'..k]:ForEach(function(_,x) local w=x:get() if n<=0 or not valid(w) or not w.WeaponFired then return end
  local c=w:GetClass():GetFName():ToString() local m=c~='WeaponBase_BMLAA_C' and c~='WeaponBase_RailgunPod_C' and w.MissileRef
  if m and valid(m) and not m.s_launched and len(sub(vec(m:K2_GetActorLocation()),vec(S.pawn:K2_GetActorLocation())))<10000 then S.late[k]=true   -- an EUBM falls for 0.8 s before it flies, and a new missile on its pylon would take its place: settle() tries again
  else n=n-1 row[F.loaded]=row[F.loaded]+1 row[F.reloading]=row[F.reloading]-1 load(w) end end)
end
local function allReady()                  -- every weapon, both sphere types, the sentinels and the flares: the reloads that are running end at once
 if S.od then guard('launch',S.od.launch,S) S.od.gap,S.od.flakAt,S.od.hunt=S.now,S.now,S.now for _,q in ipairs(S.od.guns) do q.guard,q.fire=S.now,math.min(q.fire,S.now) end end   -- a missile that has left in this tick is taken over before its pylon gets a new one
 for k=1,math.min(4,S.pawn.w_WeaponInventory:GetArrayNum()) do readySlot(k) end
 S.ready={sphere=S.now,railsphere=S.now} S.flareAt=S.now S.moduleAt=nil if S.pawn.g_SelectedModule==FLARES then S.pawn.ModuleReady=true S.wasReady=true end
end
-- An overload: all reloads run `n` times as fast, the BML-U's `missiles` times, and with `begins` those that are running end at once. Without `begins` and with n=1: the usual times again.
local function haste(n,begins,missiles)
 local own={} for _,s in ipairs(slots()) do if s[2]=='missile' then own[s[1]]=missiles end end
 S.haste=n S.usual=S.usual or {} for k=1,S.pawn.w_WeaponInventory:GetArrayNum() do local row=S.pawn.w_WeaponInventory[k] S.usual[k]=S.usual[k] or row[F.reload] row[F.reload]=S.usual[k]/(own[k] or n) end
 if begins then allReady() end if not begins then S.usual=nil end
end
local function settle()                    -- a reload that allReady() or bothReady() has ended still runs out in the weapon and is then counted a second time. Only existing rows: reading one past the end adds an empty weapon
 if S.pod then   -- a railgun charges for 0.9 s before its shot and marks itself as fired once more then: it would wait for its whole old reload, 30 s in Crimson's phase 1, although the HUD says that it is ready
  if S.now>S.podUntil or not valid(S.pod) then S.pod=nil elseif S.pod.WeaponFired then for _,s in ipairs(slots()) do if s[2]=='rail' and S.pawn.w_WeaponInventory[s[1]][F.loaded]>0 then S.pod.WeaponFired=false end end end end
 if next(S.late) then if S.od then guard('launch',S.od.launch,S) end for k=1,4 do if S.late[k] then readySlot(k) end end end
 for _,q in pairs(S.hung) do if valid(q.w) then local m=q.w.MissileRef if not valid(q.m) or q.m.s_launched then q.m=nil end   -- every reload that load() has cut short still hangs another missile on the same pylon, also after further shots
  if valid(m) and not m.s_launched then if q.m and q.m:GetAddress()~=m:GetAddress() then q.m:K2_DestroyActor() end q.m=m end end end
 for k=1,math.min(4,S.pawn.w_WeaponInventory:GetArrayNum()) do local row=S.pawn.w_WeaponInventory[k] local r=row[F.reloading] if r<0 then row[F.loaded]=math.max(0,row[F.loaded]+r) row[F.reloading]=0 end
  if row[F.ammo]>0 then S.final[k]=nil end
  if row[F.ammo]<2 and not (k==4 and S.orb and S.fourth) then local keep=math.max(0,row[F.ammo]) row[F.loaded]=math.min(row[F.loaded],keep)   -- such a reload also makes a launcher ready, and hangs a missile on it, for which there is no shot left
   local T=S.final[k] local first=keep==0 and not T if first then T={} S.final[k]=T end   -- by launcher: the missile of its last shot, which falls for 0.8 s before it flies
   S.pawn['WeaponArray'..k]:ForEach(function(_,x) local w=x:get() if not valid(w) then return end local ready=not w.WeaponFired if ready and keep>0 then keep=keep-1 return end
    local c=w:GetClass():GetFName():ToString() if ready then w.WeaponFired=true end if c=='WeaponBase_BMLAA_C' then if ready and valid(w.SalvoRef) then w.SalvoRef.w_Loaded=false end return elseif c=='WeaponBase_RailgunPod_C' then return end
    local m,a=w.MissileRef,w:GetAddress() if not valid(m) then return end if first and not ready then T[a]=m:GetAddress() elseif not m.s_launched and (ready or T and T[a]~=m:GetAddress()) then m:K2_DestroyActor() end end) end
  if r==0 and row[F.loaded]<1 and row[F.ammo]>0 then for _,q in ipairs(slots()) do if q[1]==k and not q[3].WeaponFired then row[F.loaded]=1 end end end end   -- a reload that began with no shots left ends without counting
end
local function show()                     -- vapour, a wider view and a burst of light at the fin tips
 if not CFG.phase_look then return end for _,a in pairs(S.tips) do if valid(a) then a.ParticleSystem:SetHiddenInGame(false,false) a.ParticleSystem:Activate(true) end end
 local at=S.now S.burst=at later(0.6,function() if S.burst==at then for _,a in pairs(S.tips) do if valid(a) then a.ParticleSystem:Deactivate() end end end end)   -- by itself it would cover both sides of the view for over 2 s. Only the newest burst is ended
 guard('phase show',function() if valid(S.pawn.Sonicboom) then S.pawn.Sonicboom:Activate(true) end kick() end)
end
local function explode()                   -- on the airframe, as on the boss's: below and behind the pilot, so that the view stays clear
 local p=S.pawn local at=along(along(vec(p:K2_GetActorLocation()),nose(),-900+600*math.random()),vec(p.ThirdPersonModel:GetRightVector()),1000*math.random()-500)
 if CFG.phase_look then obj('/Script/Engine.Default__GameplayStatics'):SpawnEmitterAtLocation(p,obj(PATH.explosion),at,{Pitch=0,Yaw=0,Roll=0},{X=1,Y=1,Z=1},true,0,true) end
 if CFG.sound_volume>0 then local a=spawn('explosionSound',at,{Pitch=0,Yaw=0,Roll=0},1) for _,c in ipairs{'DeepExplosion','Audio'} do a[c]:SetVolumeMultiplier(a[c].VolumeMultiplier*CFG.sound_volume) end end
end
local function nextPhase(given)            -- given: by the key, not by losing the bar. In Overdrive a bar that is given up early buys more
 local bonus=given and S.od and S.hp>S.full*CFG.overdrive.trade_bar
 beginPhase(S.phase+1) if S.phase==2 and not S.od then if type(CFG.missile_ammo)=='table' and not CFG.unlock_all_weapons then S.armed={} end rearm() bothReady() end S.nextArm=0 show()
 if S.od then S.ready={sphere=S.now,railsphere=S.now} guard('flares',fan,true) end
 if S.phase==#CFG.phase_health then later(0.4,smoke) sound('bang',2,1) for _,t in ipairs{0.2,0.4,0.5} do later(t,explode) end else later(0,explode) end
 if S.od then S.od.shock=bonus and 'strong' or true end if bonus then allReady() sound('charge',1,1) end
end

---------------------------------------------------------------- flight set-up and tear-down
local function lineUp() rearm() look() livery() end   -- twice a second
local OD=dofile((CRIMSON_DIR or dir)..'overdrive.lua'){cfg=CFG,path=PATH,slugSpeed=SLUG_SPEED,missileTop=MISSILE_TOP,log=log,guard=guard,valid=valid,vec=vec,sub=sub,along=along,dot=dot,len=len,unit=unit,rot=rot,randomDir=randomDir,lead=lead,meet=meet,
 obj=obj,spawn=spawn,refresh=refresh,alive=alive,where=where,off=off,hull=hull,pass=pass,pierces=pierces,fix=fix,place=place,current=current,inFront=inFront,hurt=hurt,later=later,slug=slug,shell=shell,noTrace=noTrace,flash=flash,sound=sound,burst=burst,steer=steer,haste=haste,show=show,text=text,about=about,fields=F,has=has,fourthWeapon=fourthWeapon,orbs=orbs,oneLauncher=oneLauncher,launches=launches,takeAway=takeAway,sphereRadius=sphereRadius}
local function setup(p,u,me)
 S={beam=CRIMSON.beam,pawn=p,unit=u,seen=0,seenAt=0,key=p:GetAddress(),name=me,now=p:GetGameTimeSinceCreation(),nextScan=0,list={},hulls={},by={},jobs={},shots={},taken={},tips={},lights={},flame={},spheres={},pressed={},missiles={},hung={},late={},final={},armed={},trails={},trailAt=0,wasReady=false,busy=0,far=0,guard=0,nextArm=0,flareAt=0,nextSphere='sphere',ready={sphere=0,railsphere=0},sentBack={sphere=0,railsphere=0},
  due=function(t,period) return (S.now-t<period and t or S.now)+period end,   -- when a repeated action is due again: counted from the last due time, so that its rate does not depend on the frame rate
  count={burst=0,sphere=0,railsphere=0,sphereHits=0,sphereSlugs=0,missileHits=0,retargets=0,trailHits=0}}
 if CRIMSON.mode=='overdrive' then OD.start(S) end local first=math.max(1,math.min(#CFG.phase_health,math.floor(CFG.start_phase))) beginPhase(first)
 local g=CFG.guard_time S.guard=S.now+(type(g)=='table' and g[1] or g) if first>1 and first==#CFG.phase_health then later(0.4,smoke) end   -- a flight that starts in a later phase has no phase change: it is as safe as one that starts in phase 1, and the smoke of the last phase is there from the beginning
 log(CRIMSON.mode..' armed')
end
local function finish(why,clear)
 local s=S if not s then return end if s.unkick then guard('camera',s.unkick) end
 if clear then for _,x in ipairs(s.spheres) do if valid(x.a) then x.a:K2_DestroyActor() end end end
 if clear then for _,l in ipairs{s.tips,s.lights} do for _,a in pairs(l) do if valid(a) then a:K2_DestroyActor() end end end end
 if s.od then guard('blast end',OD.endBlasts,s) guard('flak end',OD.endFlak,s) if clear then guard('overdrive end',OD.stop,s) end end
 S=nil local c=s.count log(string.format('ended (%s): phase %d, missile hits %d, railgun bursts %d, spheres %d (%d hits), rail spheres %d (%d slugs), trail hits %d',why,s.phase,c.missileHits,c.burst,c.sphere,c.sphereHits,c.railsphere,c.sphereSlugs,c.trailHits)..(s.od and OD.report(s) or ''))
end
CRIMSON.toggle=function(mode) CRIMSON.mode=CRIMSON.mode==mode and 'stock' or mode CRIMSON.said,CRIMSON.notice=nil,os.clock()+4 log(CRIMSON.mode..' from the next flight') end

local held={}                             -- keys are read from the game, so mouse buttons and gamepads work and other windows do not
local function key(name) local d=false for _,k in ipairs(CFG[name]) do if pc:IsInputKeyDown({KeyName=FName(k)}) then d=true end end local first=d and not held[name] held[name]=d return d,first end
local function flightKeys()
 for kind,name in pairs{sphere='sphere_keys',railsphere='rail_sphere_keys'} do local d,p=key(name)
  if p then S.pressed[kind]=S.now elseif S.pressed[kind] then local back=S.now-S.pressed[kind]>=0.35 if back or not d then S.pressed[kind]=nil fireSphere(kind,back) end end end   -- pressed briefly: ahead, when it is let go; held: behind
 secondModule(key('second_module_keys'))
 local _,x=key('aim_assist_keys') if x then CRIMSON.aim=not CRIMSON.aim S.reach=nil CRIMSON.said,CRIMSON.notice='ASSIST '..(CRIMSON.aim and 'ON' or 'OFF'),os.clock()+4 log('aim assist '..(CRIMSON.aim and 'on' or 'off')) end
 local d,q=key('next_phase_keys') if q then S.holdAt=S.now elseif not d then S.holdAt=nil end local od,last=S.od,S.phase>=#CFG.phase_health
 if od and od.over then S.hold=nil if q then S.holdAt=nil od.overload(S,false) end return end
 local can=not last or od and od.offer S.hold=can and S.holdAt and (S.now-S.holdAt)/0.5 or nil   -- the part of the half second that the key has been held, for the HUD; nil when it would do nothing now
 if q and can then sound('charge',0.25,2) end if S.hold and S.hold>=1 then S.holdAt,S.hold=nil,nil if last then od.overload(S,true) else nextPhase(true) end end
end

-- The game's own target switch never returns when its list holds the same unit twice and nothing else, which happened once
-- in the boss fight: keep the entries unique. The game switches a moment after a new list arrives, so once per tick is enough.
local function uniqueTargets()
 local L=S.pawn.t_TargetList local n=#L if n<2 then return end
 local seen,R={},{} for i=1,n do local u=L[i] local k=valid(u) and u:GetAddress() if k and not seen[k] then seen[k]=true R[#R+1]=u end end
 if #R<n then L:Empty() for i,u in ipairs(R) do L[i]=u end
  S.pawn.t_TargetIndex=math.max(0,math.min(S.pawn.t_TargetIndex,#R-1)) log('removed '..(n-#R)..' repeated targets') end
end

local parked                              -- the flight whose aircraft the player has lost; it goes on if the same aircraft comes back
local flown                               -- the aircraft whose flight has begun; a new mode applies from the next one
local function name(p) return p:GetAddress()..' '..p:GetFName():ToString() end   -- a new aircraft can get the old one's address, but its name has a number of its own
local function tick()
 local p=player() local me=p and name(p)
 if S and me~=S.name then local s=S finish('aircraft gone') if not p then parked=s end end
 if p then
  if me~=flown then flown=nil end
  if parked then if flown then S=parked log('flight goes on in phase '..S.phase) if S.od then guard('missile list',OD.missiles,S) end end parked=nil end
 end
 if valid(pc) then                        -- in the menus and the hangar too
  local _,b=key('boss_mode_keys') if b then CRIMSON.toggle('boss') end
  local _,o=key('overdrive_mode_keys') if o then CRIMSON.toggle('overdrive') end
 end
 if not p then return end
 if not S then
  if flown or p.g_IsDestroyed or not p:IsPlayerControlled() or not (p.g_Health>0) then return end
  local u=p.t_PlayerGameUnitRef if not valid(u) then return end
  flown=me if CRIMSON.mode~='stock' and isMk1(p) then local h=p.g_Health if not guard('set-up',setup,p,u,me) then S=nil p.g_Health=h log('set-up failed: this flight stays stock') end end return
 end
 if p.g_IsDestroyed then finish('crashed',true) return end
 local now=p:GetGameTimeSinceCreation() local dt=now-S.now if dt<=0 then return end S.now=now local step=obj('/Script/Engine.Default__GameplayStatics'):GetWorldDeltaSeconds(p) if step>0 then S.step=(S.step or step)*0.95+math.min(step,0.1)*0.05 end   -- the length of a frame: dt is never shorter than this loop's 20 ms
 local d=RESERVE-p.g_Health if d~=0 then p.g_Health=RESERVE end
 if d>0 and d<RESERVE/2 and now>=S.guard then   -- more than that is the game resetting the health, not a hit
  S.hp=S.hp-d
  if S.hp<0.1 then                         -- the game's health is a 32-bit number, so the sum of many hits can miss 0 by a little
   if S.phase<#CFG.phase_health then guard('phase',nextPhase)
   else p.g_Health=1 finish('destroyed',true) p:ApplyHit(10000,p,0) return end
  end
 end
 guard('targets',uniqueTargets) guard('flares',stockFlares)
 guard('keys',flightKeys)
 if now>=S.nextArm then S.nextArm=now+0.5 guard('loadout',lineUp) end guard('sphere slot',sphereSlot)
 if now<S.busy then refresh() track() elseif #S.list+#S.hulls>0 then S.list,S.hulls,S.by,S.nextScan={},{},{},0 end   -- the next weapon must scan at once
 for i=#S.jobs,1,-1 do local j=S.jobs[i] if now>=j.t then table.remove(S.jobs,i) guard('weapon',j.f) end end
 guard('missiles',missileTick) guard('spheres',sphereTick,math.min(dt,0.2)) guard('trails',trailTick)
 if S.hurried then guard('reloads',settle) end if S.od then OD.tick(S,math.min(dt,0.2)) end
end
loop(20,function() guard('tick',tick) CRIMSON.S=S end)

-- The stock railgun charges for about a second and then fires one slug; from phase 2 that slug becomes the boss's burst.
RegisterBeginPlayPostHook(function(ctx)
 if GEN~=CRIMSON_GEN or not S or S.mine then return end
 local a=ctx:get() if not valid(a) then return end local n=a:GetClass():GetFName():ToString()
 if S.od then guard('overdrive spawn',OD.spawned,S,a,n) end
 if n~='MISSILE_MICRO_C' and n~='RAILGUN_PLAYER_C' and n~='RAILGUN_C' and not (S.od and n:find('^C[Aa][Nn][Nn][Oo][Nn]')) then return end
 local i=a.Instigator if not valid(i) or i:GetAddress()~=S.key then return end
 if n=='MISSILE_MICRO_C' then guard('missile',missileStart,a)
 elseif n=='RAILGUN_C' then guard('sphere slug',sphereSlug,a)
 elseif n:find('^C') then guard('gun',has('beam') and OD.shell or OD.gun,S,a)
 elseif unlocked(2) then a.g_BaseDamage=0 a:SetActorHiddenInGame(true) noTrace(a) a:SetLifeSpan(0.01) guard('burst',railBurst)
 else guard('stock slug',function() S.far=math.max(S.far,S.now+1) refresh(true) a.PenetrateImmunity=pierces(vec(a:K2_GetActorLocation()),vec(a:GetActorForwardVector()),a.ProjectileSpeed*27.778) end) end   -- phase 1 keeps the stock slug, under the same rule for airships with stages
end)

-- The hangar lists an aircraft that has a row in the campaign's aircraft table and counts as owned in the save's list. While a hangar is
-- open the PW-Mk.I has both; when it closes, the list gets its own values back, so a save made after that keeps what the player really bought.
local OWN={'Available_13_151B4E874870581E1847F2A7CB292434','Unlocked_8_9F7AE5304E6EAA8ED32E01894A5FF6DA','Purchased_9_A1BC0C5C432BC6913F497CAAFD11D2ED','Sellable_7_42BA48434BE0B11F3C3F58AB7A6766CD'}
local ROW,ID='PW-001','ID_11_774E60644124D70E564C2B81BD8A3830'
-- Conquest has a list of its own, where the aircraft costs 120,000 points and is hidden until the campaign is finished.
local CQ_OWN={'CQ_Available_15_151B4E874870581E1847F2A7CB292434','CQ_Unlocked_16_9F7AE5304E6EAA8ED32E01894A5FF6DA','CQ_Purchased_17_A1BC0C5C432BC6913F497CAAFD11D2ED','RequiresCampaignFinish_29_27DFB2D647F09BB3A1C7BF8C48391E14'}
local CQ_ROW,CQ_ID='pw_1','CQ_id_25_09478268441F52B2D438EE84F82D4C4A'
local hangar
local function owned(gi,add)
 local L=gi.CD_AircraftUnlock for i=1,#L do if L[i][ID]:ToString()==ROW then return L[i] end end
 if add then local e=L[#L+1] e[ID]=ROW for _,k in ipairs(OWN) do e[k]=false end return e end
end
local LATE={cf_105_1=true,cf_105_2=true,aceg_1=true,spear_1=true}   -- the other aircraft that Conquest hides until the campaign is finished
-- The hangar lists none of them while the game's flag for the finished campaign is off. The flag is on only while the page is being built, and the other four carry an unknown id for that time.
local function campaignDone(gi,on)
 gi.CQ_HistoricalCampaignFinish=on local L=gi.CQ_SavedPlayerAircraft
 for i=1,#L do local e=L[i] local id=e[CQ_ID]:ToString() if on and LATE[id] then e[CQ_ID]=id..'_later' elseif not on and id:find('_later$') then e[CQ_ID]=(id:gsub('_later$','')) end end
end
local function ownedCQ(gi) local L=gi.CQ_SavedPlayerAircraft for i=1,#L do if L[i][CQ_ID]:ToString()==CQ_ROW then return L[i] end end end
local building                            -- the game instance while Conquest's page is being built
local function hangarBuilt() if building and valid(building) then campaignDone(building,false) end building=nil end
local function closeHangar() hangarBuilt() local h=hangar local e=h and valid(h.gi) and h.find(h.gi) if e then for i,k in ipairs(h.keys) do e[k]=h.was[i] end end hangar=nil end
CRIMSON.stop=function() finish('reload',true) closeHangar() end
local function openHangar(a)
 closeHangar() local gi=FindFirstOf('WingmanInstance_C') local T=gi.CM_ActiveAircraftDataTable
 local r=T:FindRow(ROW) if not r then T:AddRow(ROW,obj('/Game/ProjectWingman/Blueprints/Data/AircraftData/DB_Aircraft.DB_Aircraft'):FindRow(ROW)) end
 local find,keys=owned,OWN if a.ConquestOverride then find,keys=ownedCQ,CQ_OWN end
 if a.ConquestOverride and not gi.CQ_HistoricalCampaignFinish then building=gi campaignDone(gi,true) end
 local e=find(gi,true) if not e or e[keys[3]] then return end            -- bought in the game: nothing to do
 hangar={a=a,gi=gi,find=find,keys=keys,was={}} for i,k in ipairs(keys) do hangar.was[i]=e[k] e[k]=i<4 end   -- not for sale: it cost nothing
end
if CFG.unlock_aircraft then
 RegisterBeginPlayPreHook(function(ctx)
  if GEN~=CRIMSON_GEN then return end
  local a=ctx:get() if valid(a) and a:GetClass():GetFName():ToString()=='HangarActor_C' then guard('hangar',openHangar,a) end
 end)
 RegisterBeginPlayPostHook(function(ctx)
  if GEN~=CRIMSON_GEN or not building then return end
  local a=ctx:get() if valid(a) and a:GetClass():GetFName():ToString()=='HangarActor_C' then guard('hangar',hangarBuilt) end
 end)
 loop(200,function() if hangar and not valid(hangar.a) then guard('hangar',closeHangar) end end)
end

---------------------------------------------------------------- HUD: the fourth slot, the phase above the health bar and a line with the extra weapons
local function put(t,s) if valid(t) and t:GetText():ToString()~=s then t:SetText(text(s)) end end
local LABEL={boss='CRMSN',overdrive='OVDRV',stock='STOCK'}
do                                        -- a block of its own: Lua allows 200 local names at a time
local function wait(kind) if COUNT[kind]==0 then return '-' end if S.now<S.sentBack[kind] then return 'BACK' end local t=S.ready[kind]-S.now return t>0 and tostring(math.ceil(t)) or 'OK' end
local function line(ui,name,size,x,y,s,c,left)  -- a text of our own in the weapon panel: its right end, or with left=0 its left end, is at x,y from the lower right corner
 local pan=ui.WeaponName4:GetParent() local n=pan:GetChildrenCount() local t for i=n-1,0,-1 do local o=pan:GetChildAt(i) if o:GetFName():ToString()==name then t=o break end end
 if not t then t=StaticConstructObject(StaticFindObject('/Script/UMG.TextBlock'),ui.WidgetTree,FName(name)) t.Font=ui.WeaponName4.Font t.Font.Size=size
  local at,slot=ui.WeaponName4.Slot:GetAnchors(),pan:AddChildToCanvas(t) slot:SetAnchors(at) slot:SetAlignment({X=left or 1,Y=1}) slot:SetAutoSize(true) slot:SetPosition({X=x,Y=y})
 end
 if t.Slot:GetPosition().X~=x then t.Slot:SetPosition({X=x,Y=y}) end
 put(t,s) t:SetColorAndOpacity({SpecifiedColor=c,ColorUseRule=0}) return t
end
-- The first-person HUD writes the real health into its own text every frame: hide that text and show the bar's percentage in its place.
local function percent() return string.format('%d',math.max(S.hp>0 and 1 or 0,math.floor(100*S.hp/S.full))) end   -- rounded down, so that the number reaches what an overload needs when the health does
local function cockpit(ui)
 local h=ui.HealthVar if not valid(h) then return end local pan=h:GetParent() local t for i=pan:GetChildrenCount()-1,0,-1 do local o=pan:GetChildAt(i) if o:GetFName():ToString()=='CrimsonMk1Health' then t=o break end end
 if not S then if t then t:SetVisibility(1) h:SetVisibility(0) end return end
 if not t then t=StaticConstructObject(StaticFindObject('/Script/UMG.TextBlock'),ui.WidgetTree,FName('CrimsonMk1Health')) t.Font=h.Font
  local a,b=h.Slot,pan:AddChildToCanvas(t) b:SetAnchors(a:GetAnchors()) b:SetAlignment(a:GetAlignment()) b:SetSize(a:GetSize()) b:SetPosition(a:GetPosition())
 end
 h:SetVisibility(1) t:SetVisibility(0) put(t,percent()) t:SetColorAndOpacity(h.ColorAndOpacity)
end
-- Which weapons without a lock-on have an enemy in reach: the spheres and the railgun burst. Their entries on the HUD are dim when there is none. rail: the slot of the burst
local function reaches()
 if S.reach and S.now<S.reachAt then return S.reach end S.reachAt=S.now+0.5 local r={} S.reach=r if not unlocked(2) then return r end
 refresh() for _,q in ipairs(slots()) do if q[2]=='rail' then r.rail=q[1] end end
 r.orb=#inFront(1,60)>0 or #pursuers()>0 local o,f=vec(S.pawn:K2_GetActorLocation()),nose() r.slug=not CRIMSON.aim or #inAim(o,f,o)>0 or aimHull(o,f)~=nil return r
end
local function faint(ui,k,on)              -- the entry of slot k, and the large one of the selected weapon when that is the same
 local name=k and ui['WeaponName'..k]:GetText():ToString() local main=on and ui.MainWeaponIndicator:GetText():ToString()==name
 for i=1,4 do local a=on and i==k and 0.35 or 1 ui['WeaponName'..i]:SetRenderOpacity(a) ui['Ammo'..i]:SetRenderOpacity(a) end for _,n in ipairs{'MainWeaponIndicator','MainAmmoIndicator'} do ui[n]:SetRenderOpacity(main and 0.35 or 1) end
end
local cockpits=false                      -- true while first-person HUDs show the mod's text
local WHITE,DIM={R=1,G=0.9,B=0.78,A=1},{R=1,G=0.9,B=0.78,A=0.35}
local COLOR={WHITE,{R=1,G=0.6,B=0.05,A=1},{R=1,G=0.2,B=0.01,A=1},{R=1,G=0.01,B=0.04,A=1}}
local function hint(name) for _,k in ipairs(CFG[name]) do if #k<=2 then return '['..k..'] ' end end return '' end   -- the first of an action's keys that is short enough to show
local function gauge() return 'HOLD '..('>'):rep(math.min(5,1+math.floor(S.hold*5))) end   -- in place of the key's entry while it is held. The half second is too short for the loop below, so this has one of its own
loop(50,function() guard('hold',function()
 if not S or not S.keyLine or not (S.hold or S.gauged) then return end S.gauged=S.hold~=nil
 for _,t in ipairs(S.keyLine) do put(t,S.hold and gauge() or S.keyText) end
end) end)
local borrowed={}                         -- widget name -> the game's own text of the module label while the mod uses that label
loop(250,function() guard('hud',function()
 local on=CRIMSON.notice and os.clock()<CRIMSON.notice
 local flares=S and S.flareAt-S.now or 0
 if S and not valid(S.pawn) or not S and not on and not next(borrowed) and not cockpits then return end
 local own={} if S then S.keyLine={} end
 for _,ui in ipairs(FindAllOf('UI_Status_C') or {}) do if valid(ui) and valid(ui.TextBlock_157) and ui:GetFullName():find('UI_MAIN_C_',1,true) then
  if S then
   -- the extra line: every entry begins at a place of its own, so that none moves when another one's number changes
   local od,orbs=S.od,unlocked(3) local nextOne=not has('eubm') and S.fourth and nextKind()   -- marked with >: the one that slot 4 fires next
   local r=reaches()
   local function entry(name,x,s,mark,dim,c) if mark~=nil then line(ui,'CrimsonMk1'..name..'Next',15,x-2,34,mark and '>' or '',dim and DIM or WHITE) end return line(ui,'CrimsonMk1'..name,15,x,34,s,c or dim and DIM or WHITE,0) end
   local k=hint('next_phase_keys') local change=#CFG.next_phase_keys>0 and S.phase<#CFG.phase_health and k..'PHASE '..S.phase+1 ..(S.od and S.hp>S.full*CFG.overdrive.trade_bar and '+' or '') or ''   -- +: so much health is left that Overdrive gives its bonus for it
   local last=S.phase==#CFG.phase_health and has('overload') and #CFG.next_phase_keys>0 local safe=S.guard-S.now local free=change=='' and not last and not has('beam') and 175 or 0   -- the other entries move to the right end in a phase that has nothing for the key
   if S.seen<15 then if not S.pawn.NoHudMode then S.seen=S.seen+math.min(0.5,S.now-S.seenAt) end S.seenAt=S.now end   -- for how long the HUD has been on screen: it is hidden while a mission's opening runs
   local new=change~='' and S.seen<15 if new and k~='' and math.floor(S.seen/1.5)%2==0 then change='HOLD '..k end   -- its first seconds: the key's entry in the next phase's colour, and in turn with it that the key is to be held
   S.keyText=od and od.empty and string.format('BEAM %d/20',math.floor(od.charge*100)) or od and (od.offer and (k~='' and k..'OVERLOAD' or 'OVERLOAD OK') or od.wait and string.format('OVERLOAD %d',math.ceil(od.wait)) or od.need and string.format('HP %s/%d',percent(),od.need) or od.canEnd and (k~='' and k..'END' or 'END')) or change
   S.keyLine[#S.keyLine+1]=entry('Key',-128,S.hold and gauge() or S.keyText,nil,false,new and S.keyText==change and COLOR[math.min(S.phase+1,4)])
   for i,q in ipairs{{'sphere','sphere_keys','C-ORB '},{'railsphere','rail_sphere_keys','R-ORB '}} do local on=orbs and (nextOne or #CFG[q[2]]>0) entry(q[1],(i==1 and -602 or -437)+free,on and hint(q[2])..q[3]..wait(q[1]) or '',on and nextOne==q[1] and COUNT[q[1]]>0,not r.orb) end
   line(ui,'CrimsonMk1Assist',15,(orbs and ((nextOne or #CFG.sphere_keys>0) and -630 or #CFG.rail_sphere_keys>0 and -465) or -300)+free,34,CRIMSON.aim and '' or 'ASSIST OFF',WHITE)   -- left of the first entry
   faint(ui,r.rail,not r.slug)
   entry('Module',-272+free,#CFG.second_module_keys>0 and hint('second_module_keys')..(S.pawn.g_SelectedModule==FLARES and (S.armed2 and 'AOA ON' or 'AOA') or 'FLR '..(flares>0 and math.ceil(flares) or 'OK')) or '')   -- the module on the second key
   line(ui,'CrimsonMk1Phase',16,-236,-47,(safe>0 and string.format('SAFE %d  ',math.ceil(safe)) or '')..(S.od and S.od.over and 'OVERLOAD'..(S.od.left and string.format(' %d',math.ceil(S.od.left)) or '') or 'PHASE '..S.phase),COLOR[math.min(S.phase,4)])
   if has('orbital_strike') then put(ui.WeaponName1,'ORS') end if S.fourth then put(ui.WeaponName4,has('eubm') and 'EUBM' or 'ORB') end
   put(ui.HealthPercentage,percent()) local low=S.hp<=0.3*S.full
   ui.HealthBarIndicator:SetPercent(S.hp/S.full) ui.HealthBarIndicator:SetFillColorAndOpacity({R=1,G=low and 0.11 or 1,B=low and 0.1 or 1,A=1})
   for i in pairs(S.armed) do put(ui['Ammo'..i],string.format('%d',S.pawn.w_WeaponInventory[i][F.ammo])) end
  elseif cockpits then faint(ui) end
  local k=ui:GetFullName() local was=borrowed[k]
  if on then own[k]=was or ui.TextBlock_157:GetText():ToString()
   put(ui.TextBlock_157,CRIMSON.said or 'NEXT: '..LABEL[CRIMSON.mode]) ui.CooldownIndicator:SetVisibility(2)
  elseif was then put(ui.TextBlock_157,was) ui.CooldownIndicator:SetVisibility(0) end
 end end
 if S or cockpits then cockpits=S~=nil for _,ui in ipairs(FindAllOf('UI_HUDOverall_C') or {}) do if valid(ui) then cockpit(ui) end end end
 borrowed=own
end) end)
end
-- The hangar shows the mode in the line under the aircraft's name, and for Overdrive a third module: beam and sentinels, with the flares on the module key.
-- The game knows two modules, 0 and 1. The third button carries number 2. The page keeps the number of the button pressed last: after a 2 the game is given the flares, and the 2 is put back, so that it stands there until another button is pressed.
local HANGAR={boss='CRIMSON',overdrive='OVERDRIVE',stock='Prototype'}
local THIRD=2
local function thirdName() return (CFG.overdrive.beam and about('Cordium beam','碳铀光束') or about('Sentinels','哨兵光束')):ToString() end   -- a Lua string
local function offered() return CRIMSON.mode=='overdrive' and (CFG.overdrive.beam or CFG.overdrive.sentinels) end
-- The hangar shows the name and the line under it from these two fields, which it fills anew for every aircraft. Text written onto the page itself would stay for all of them.
local TITLE,ROLE='AircraftName_2_5CB9A37949A9BDF064727BADBD2474F7','Role_4_DA9BF3724F3BEBE56920B1865FE67EDF'
local function fill(ui,name,role) local d=ui.DataStructure if d[TITLE]:ToString()~=name then d[TITLE]=FText(name) end if d[ROLE]:ToString()~=role then d[ROLE]=FText(role) end end
local flaresText                          -- the game's word for the flares on Conquest's map, while the third module's name stands there
local NAME='PW-Mk.I'
local entered=false                       -- the aircraft's own page is open and has the player's module
local function moduleButton(ui,want)
 local L=ui.ModuleList if not valid(L) or not valid(ui.FlareButton) or not valid(ui.AoAButton) then return end
 local b for i=0,L:GetChildrenCount()-1 do local x=L:GetChildAt(i) if x.AssignedEnum==THIRD then b=x break end end
 local name=text(thirdName()) local label=ui.WeaponSelectionList_63
 local function pick() if not CRIMSON.beam then choose(true) end ui:UpdateModuleList(0) ui.K2Node_CustomEvent_InModule=THIRD b:SetVisibility(3) ui.FlareButton:Unhighlight() ui.AoAButton:Unhighlight() b:Highlight() if valid(label) and valid(label.Module) then label.Module:SetText(name) end end
 if not want then if b then b:RemoveFromParent() if ui.K2Node_CustomEvent_InModule==THIRD then ui:UpdateModuleList(0) ui.FlareButton:Highlight() end end return end
 if not b then
  local was=valid(label) and valid(label.Module) and label.Module:GetText()
  b=obj('/Script/UMG.Default__WidgetBlueprintLibrary'):Create(pc,ui.FlareButton:GetClass(),pc) if not valid(b) then return end
  b:BindButton(THIRD,name,ui) L:AddChildToVerticalBox(b)
  if CRIMSON.beam then pick() else b:Unhighlight() if was then label.Module:SetText(was) end end
 elseif not entered then if CRIMSON.beam then pick() end
 else local on=ui.K2Node_CustomEvent_InModule==THIRD if on and not CRIMSON.beam then pick() elseif CRIMSON.beam and not on then choose(false) b:SetVisibility(4) b:Unhighlight() end end   -- 3: not to be pressed again
end
loop(100,function() guard('hangar',function()
 local a=valid(pc) and pc:K2_GetPawn() if not a or not valid(a) then return end local kind=a:GetClass():GetFName():ToString()
 if kind=='Conquest_Pawn_C' then            -- the map between Conquest's missions, where the keys work too: the version stands behind the aircraft's name
  for _,ui in ipairs(FindAllOf('CQ_BottomBar_C') or {}) do if valid(ui) and valid(ui.AircraftName) and ui.AircraftName:GetText():ToString():find(NAME,1,true)==1 then
   put(ui.AircraftName,NAME..' '..(CRIMSON.mode=='stock' and 'Mk.1' or LABEL[CRIMSON.mode])) local m,third=ui.ModuleText,thirdName() local is=valid(m) and m:GetText():ToString()   -- the short names: the long ones run into the module's
   if offered() and CRIMSON.beam then if is and is~=third then flaresText=is put(m,third) end elseif is==third and flaresText then put(m,flaresText) end
  end end
 end
 if kind~='HangarActor_C' then return end
 local mine=a.CurrentAircraftName:ToString()==ROW
 for _,ui in ipairs(FindAllOf('HangarStat_C') or {}) do if valid(ui) and ui:IsVisible() then local shown=ui.DataStructure[TITLE]:ToString()
  if mine and (a.ConquestOverride or shown==NAME) then fill(ui,NAME,HANGAR[CRIMSON.mode])
  elseif a.ConquestOverride and shown==NAME then fill(ui,'','') end   -- Conquest leaves the name of every aircraft empty
 end end
 for _,ui in ipairs(FindAllOf('HangarStatic_C') or {}) do if valid(ui) and ui:IsVisible() then if a.HangarState~=0 then moduleButton(ui,mine and offered()) entered=true else entered=false end end end   -- 0: the list of aircraft, where the mouse already shows one; the click on it sets the page's number anew
end) end)
-- The menu's page of difficulties greys Mercenary out until the campaign is finished; the boss's numbers are those of that difficulty.
-- Only its button is switched on: the flag for a finished campaign stays as it is, and the save with it.
if CFG.unlock_mercenary then
 loop(100,function() guard('mercenary',function()
  local a=valid(pc) and pc:K2_GetPawn() if not a or not valid(a) or a:GetClass():GetFName():ToString()~='MenuActor_V2_C' then return end
  for _,ui in ipairs(FindAllOf('DifficultyUI_UI_C') or {}) do if valid(ui) and valid(ui.MercenaryButton) and ui:IsVisible() then local b=ui.MercenaryButton.Button_96 if valid(b) and not b:GetIsEnabled() then b:SetIsEnabled(true) end end end
 end) end)
end
-- Going to Frontline 59 or back replaces the whole world, the player controller included: let go of everything while it still exists.
RegisterLoadMapPreHook(function()
 if GEN~=CRIMSON_GEN then return end
 guard('level left',finish,'level left',true) guard('hangar',closeHangar) pc,pcTime,parked,flown=nil,nil,nil,nil CRIMSON.S=nil
end)
CRIMSON.fire=function(kind,back) if S then fireSphere(kind,back) end end
CRIMSON.nextPhase=function(given) if S and S.phase<#CFG.phase_health then nextPhase(given) end end
log('loaded')
