-- Crimson Mk.I settings. Edit, save, restart the game.
-- 修改并保存后要重启游戏。主要设置和各个开关的中文说明见 README_CN.txt 的【设置】。
-- Key names are Unreal's: letters A-Z, One Two Three, F1, ThumbMouseButton, ThumbMouseButton2, MiddleMouseButton, Gamepad_DPad_Down ...
-- Each action takes a list of keys; {} switches the action off.
return {
 start_mode='boss',                               -- 'boss' (the Crimson version), 'overdrive' or 'stock'
                                                  -- 启动时的版本：'boss'（Crimson）、'overdrive' 或 'stock'（原版）
 unlock_aircraft=true,                            -- the PW-Mk.I is in the hangar of the campaign, Frontline 59 and Conquest from the start, free; false: as in the stock game
                                                  -- 从一开始就能在机库里免费使用 PW-Mk.I；false：和原版一样
 unlock_mercenary=true,                           -- the Mercenary difficulty can be chosen before the campaign is finished; false: as in the stock game
                                                  -- 不用通关就能选佣兵难度；false：和原版一样
 boss_mode_keys={'F7'},                           -- Crimson version on or off, from the next flight on　开关 Crimson，下次出击生效
 overdrive_mode_keys={'F6'},                      -- Overdrive on or off, from the next flight on　开关 Overdrive，下次出击生效

 sphere_keys={'G'},                               -- Cordium spheres (Crimson from phase 3 on): press for ahead, hold for 0.35 s for behind you. {} leaves them on slot 4, where that is ORB; sphere_count=0 removes them
                                                  -- 碳铀球：短按飞向前方，按住 0.35 秒飞向身后
 rail_sphere_keys={'B'},                          -- railgun spheres, the same way　轨道炮球，用法相同
 second_module_keys={'N','ThumbMouseButton'},     -- the module you did not equip: flares, or the AoA limiter (hold)
                                                  -- 没有装备的那个模块：热诱弹，或攻角限制器（按住）
 next_phase_keys={'K'},                           -- hold for half a second: give up the current health bar and start the next phase; in Overdrive's last phase: overload. {'K','ThumbMouseButton2'} adds the second side button of the mouse
                                                  -- 按住半秒：放弃当前血条，进入下一阶段；Overdrive 第 4 阶段：过载。写成 {'K','ThumbMouseButton2'} 就能同时用鼠标的第二个侧键

 -- Aim assist: the railgun burst, the Cordium beam and Overdrive's gun find their targets by themselves. Off: they go where the nose points, all six slugs of the burst too, and Overdrive's gun fires at the stock speed and drop,
 -- which the game's lead circle is made for. Homing missiles, the orbital strike, the spheres and everything that fires by itself stay as they are.
 -- 瞄准辅助：关闭后，轨道炮、碳铀光束和 Overdrive 的机炮只打机头所指的方向，机炮恢复原版弹速和下坠。
 aim_assist=true,                                 -- on when the game starts; false: off　启动游戏时开启；false：关闭
 aim_assist_keys={'F5'},                          -- on or off in flight, at once　飞行中开关，立即生效

 -- The boss has four health bars; losing one starts the next phase and unlocks more weapons.
 -- 750 is the boss's own value on Mercenary difficulty; on Hard he has {500,500,500,375}, on Normal {400,400,400,200}, on Easy {250,250,250,125}. The stock aircraft has 100.
 -- Overdrive's overload and the health for kills adapt to the last bar.　过载的消耗和击坠回血会按最后一管血量自动调整。
 phase_health={750,750,750,750},
 start_phase=1,                                   -- 1 to 4, both versions: the phase in which a flight begins, with its weapons and only the bars that are left. 4: everything at once, on the last bar　从第几阶段起飞；4：直接以第 4 阶段的全部武器和最后一管血起飞
 unlock_all_weapons=false,                        -- true: every weapon works from phase 1, with the last phase's missile count　第 1 阶段起就能用全部武器
 phase_look=true,                                 -- glow and engine flame show the phase, and a phase change brings a burst of light, an explosion, vapour and a wider view; the last phase trails smoke
 phase_kick=10,                                   -- degrees by which the view widens for a moment at a phase change; 0 = none
 boss_livery=true,                                -- the boss's dark red livery in place of the standard one; another livery chosen in the hangar stays
 guard_time={0,6,6,10},                           -- seconds without damage at the start of phases 1 to 4; in the last three as long as the boss cannot be fought. A single number applies to all four

 -- Damage per hit. Most fighters have 35 health: one slug destroys them, or three missiles, or 1.8 s in a Cordium sphere.
 -- The boss fights a single opponent and does far less: 2.5, 10, 2 and 3 on Mercenary difficulty.
 missile_damage=12, slug_damage=35, sphere_damage=7,
 trail_damage=6,                                  -- per second, to an enemy on the trail of a railgun slug; 0 = none
 damage_scale=1,                                  -- all four values times this; not for the gun and the STDM
 missile_fuse=30,                                 -- metres from the target at which a micro-missile explodes; up to 25 more at a low frame rate
 missile_turn=45,                                 -- degrees per second a micro-missile turns towards its target from 1 s after the launch, up to twice as fast when it would miss otherwise, in place of the game's own guidance; 0 = leave it to the game

 missile_full_hits=10, slug_full_hits=6, extra_hit_share=0.25,   -- one target takes full damage from this many missiles of a BML-U shot, and from this many slugs of a salvo of railgun spheres, and this share of it from each further one; 1 = always full. Fighters and bombers need fewer, so only a boss notices
                                                  -- 同一目标只承受 BML-U 一次发射的前 10 枚导弹、轨道炮球一轮的前 6 发弹丸的全额伤害，之后每发只有四分之一；1 = 始终全额
 missile_count={15,30,30,30},                     -- per shot, by phase: the boss has a second launcher from phase 2 on; a single number applies to all phases
 missile_reload=5, missile_ammo={50,200},         -- the boss pauses 4 to 9 s. Shots in phase 1, and the new stock that comes with the second launcher in phase 2; a single number is one stock for all phases
 railgun_slugs=6,  railgun_reload=5.3, railgun_ammo=120,     -- the burst replaces the stock railgun from phase 2
 railgun_radius=100,                              -- with the aim assist off: how near a slug of the burst must pass to hit, in metres; the stock railgun's 100. With it on, or with 0, the boss's 20
                                                  -- 关闭瞄准辅助时，轨道炮弹丸的命中半径（米），与原版轨道炮相同；开启时为 BOSS 的 20 米
 railgun_cone=8,                                  -- degrees around the nose at which slugs fan out that no enemy needs; 0 = straight ahead
 hull_aim=1.5,                                    -- the burst strikes the hull of a ship or airship, through its protection, if the nose points at it within this many degrees, whatever is selected; 0 = the hull gets no preference
 sphere_count=7, rail_sphere_count=9,
 sphere_interval=0.35,                            -- seconds between two hits of a Cordium sphere on the same enemy; the boss's 0.75
 sphere_reload=18.5,                              -- Crimson: shared by both sphere types until phase 4, separate then. Overdrive: always separate
 sound_volume=1,                                  -- the sounds of launching spheres and orbital strikes, of the burst's slugs after the first, of phase changes, and of Overdrive's shock waves, overload and recharged beam; 0 = none
 flare_reload=7,                                  -- for flares on the second-module key; as long as the game's own. In an overload also for those on the module key

 -- Overdrive only. The damage_scale above does not apply to Overdrive. What is not listed here is taken from above for both versions: the numbers, reloads and ammunition of the BML-U, the RG and the spheres, health, keys and so on. Distances are metres, times are seconds.
 -- {a,b,c,d} = the value in phases 1 to 4; a single number in its place applies to all phases. missile_count may be a list as well;
 -- the other values written as one number take only one.
 overdrive={
  -- The parts that Overdrive adds: false switches one off. The values further below set how strong each part is.
  -- Overdrive 新增功能的开关：改成 false 就关闭。下面的数值决定每项功能的强度。
  beam=true,             -- the Cordium beam, with the hangar's third module; false: every module has Overdrive's gun, the third is called Sentinels and adds only those
                         -- 碳铀光束（机库第三个模块）；false：都用强化机炮，第三个模块（改名为哨兵光束）只带哨兵光束
  orbital_strike=true,   -- the ORS and the slugs from orbit in an overload; false: the stock STDM
                         -- 轨道打击，以及过载时从轨道落下的弹丸；false：原版 STDM
  eubm=true,             -- the nuclear missile; false: slot 4 fires the two sphere types in turn, as in the Crimson version
                         -- 核导弹；false：4 号武器槽轮流发射两种球，和 Crimson 一样
  splitting=true,        -- beam, slugs and the gun's shells split at Cordium spheres
                         -- 光束、弹丸和机炮炮弹穿过碳铀球时分裂
  sentinels=true,        -- beams from the fin tips and wing tips that fire by themselves at missiles and close enemies; come with the third module
                         -- 哨兵光束：自动拦截导弹、攻击近处的敌人；由第三个模块带来
  flak_guard=true,       -- flak bursts that stop missiles and hurt close enemies by themselves, whenever you have no sentinels aboard
                         -- 自动高炮：没有哨兵光束时，自动用高炮弹幕拦截来袭导弹、攻击近处的敌人
  flak_trail=true,       -- flares leave flak bursts behind the tail
                         -- 高炮尾迹：热诱弹会在机尾后方留下弹幕
  shock_wave=true,       -- destroys missiles and hurts enemies around you at a phase change and at the start and end of an overload
                         -- 冲击波：换阶段以及过载开始和结束时，摧毁周围的导弹并伤害敌人
  overload=true,         -- the next-phase key in the last phase: burn health for everything at once
                         -- 过载：第 4 阶段按换阶段键，燃烧血量，让所有火力全开

  damage_scale=1.3,                                              -- only for trails and both sphere types: times the sphere_damage, slug_damage and trail_damage above. Overdrive's own weapons have their damage in the lines below
  slug_damage=50,                                                -- of each of the burst's six slugs
  railgun_speed=4167,                                            -- of these slugs, in metres per second: as fast as the stock railgun's. The boss's, which Crimson has, fly at 1528
  nuke_count=4, nuke_reload=30, nuke_damage=600, nuke_radius=2500, nuke_range=12000, nuke_flight=20,
  -- ^ the EUBM: missiles, reload, damage at the centre (30% of it at the edge), radius of the blast, how far away it finds targets, and how long it flies. For more range raise the last two
  nuke_haze=6, nuke_fade=4,                                      -- how long the blast colours the screen, and fades out; both 0 = the screen keeps its colours　两个都设为 0：核爆后屏幕不变橙
  strike_slugs=5, strike_damage=35, strike_height=3000,          -- the orbital strike that replaces the STDM
  strike_range=10000,                                            -- lock-on range
  strike_spread=1500,                                            -- slugs that the target does not need go to enemies this near to it; 0 = all to the target
  strike_ammo=60, strike_reload=6,                               -- strikes, and seconds until the next one is ready
  missile_count=45, missile_damage=12, missile_fuse=60,          -- BML-U missiles per shot, damage of each, fuse
  missile_scatter=60,                                            -- metres by which they aim beside a target, so that the bursts spread around it
  missile_burst_radius=250, missile_burst_damage=6, missile_burst_seconds=3,   -- each missile bursts like flak: it hurts everybody else within the radius once, also who flies into it, and stops enemy missiles; 0 seconds = only the look
  sphere_interval=0.25,                                          -- seconds between two hits of a Cordium sphere on the same enemy
  gun_damage=10, gun_speed=2000, gun_barrels={2,3,4,4},          -- of each shell; metres per second; shells per shot, 1 to 6. The game fires 5 shots a second
  gun_assist=3, gun_range=3000,                                  -- the gun leads a target within this many degrees of the nose and this near
  beam_module='aoa',                                             -- what the third module has on the game's own module key: 'aoa', the AoA limiter, or 'flares'; the other one is on second_module_keys　选碳铀光束时，游戏原本的模块键是攻角限制器（'aoa'）还是热诱弹（'flares'），另一个用 second_module_keys
  beam_damage={80,100,120,140}, beam_range=4000, beam_width={1,1.5,2,3},       -- damage per second, reach in metres; the width sets how far from its line it hits: 1 = 30 m, 3 = 60 m
  beam_assist=5, beam_hold=0.5,                                  -- degrees within which the beam bends to a target, and by which another one must be nearer to the nose before the beam, or the gun, lets go
  beam_seconds={4,5,6,8}, beam_recharge={8,7,6,4},               -- full charge lasts / returns in
  -- Overload: in the last phase, holding the next-phase key burns the health bar for the values below; pressing it again after 3 s ends that.
  overload_power=2, overload_range=6000,                         -- the damage of beam and gun times this, and the beam's range; the beam needs no charge, the gun no ammunition, and its shells go through the protection of hulls
  overload_cost=30, overload_floor=0.5,                          -- health per second of a bar of 750, more or less in proportion if phase_health gives the last bar another size; and the share of the bar at which it ends
  overload_reload=10,                                            -- seconds from its end until the next one
  kill_health=0.1,                                               -- in the last phase, likewise for a bar of 750: health for every point of score that a unit you destroy is worth. Fighter 250 points, turret 150, vehicle 100, each health bar of the final boss 3000; 0 = none
  overload_haste=3,                                              -- every weapon and the flares are ready at once and reload this many times as fast
  overload_missile_haste=2,                                      -- the same for the BML-U, whose missiles cost frame time while they are in the air
  overload_turn=1.25, overload_thrust=2.5,                       -- turn rate and acceleration of the aircraft times this; 1 = as usual
  overload_arc=1000,                                             -- the beam jumps on to enemies this near to the first two that it burns; 0 = it does not
  overload_sentinel_range=3000, overload_sentinel_reload=0.4,    -- range for enemies; reload for enemies and missiles
  overload_strike=1.5, overload_strike_slugs=2,                  -- slugs from orbit fall by themselves this often, within strike_range; 0 = never
  split_range=1800, split_damage=8, split_targets=3, split_reload=0.3,   -- a beam, a shell of the gun, or a slug of the RG, the ORS or a railgun sphere, through an open Cordium sphere jumps to this many enemies around it that are in no sphere; beam, shells and the slugs of the railgun spheres every split_reload seconds
  sentinel_count={2,2,2,4},                                      -- beams, 0 to 4
  sentinel_range=2000, sentinel_damage=12, sentinel_reload={2,1.6,1.2,1.2},   -- each beam
  sentinel_defence=1200, sentinel_defence_reload={5,4,3,2},      -- missiles aimed at you, shot down inside this distance
  flak_guard_range=1200, flak_guard_reload={3,2.4,1.8,1.2},         -- the same with the flak guard. Each burst also stops the missiles within flak_radius of it
  flak_guard_damage=10,                                          -- while there is no missile to stop, it fires at the nearest enemy inside this range instead, pursuers first: damage to everybody within flak_radius; 0 = never
  shock_radius=1500,                                             -- a phase change destroys the enemy missiles inside this distance
  shock_damage=35, shock_damage_radius=1000,                     -- and hurts the enemies inside this one
  -- Holding the next-phase key with more than this share of the health bar left also makes every weapon and the flares ready at once, and the shock wave stronger; 1 = never
  trade_bar=0.5, trade_shock_damage=60, trade_shock_radius=1500,
  flak_bursts={0,6,8,10}, flak_damage=10, flak_radius=120, flak_seconds=3,   -- flares leave bursts behind the tail
 },
}
