--[[
  Sol UI — themes.lua
  Dynamic theme engine + all theme presets.
  Load via:  local Themes = loadstring(game:HttpGet(URL))()
  
  ctx requires:
    setAccent(Color3)  — from engine.lua / main script
    _dynState          — { mode, h, t, dir, c1, c2, c3, speed }
                         shared mutable table driven by master Heartbeat
--]]

return function(ctx)
    local setAccent = ctx.setAccent
    local dyn       = ctx._dynState  -- shared mutable state table

    -- ── Dynamic engine controls ──────────────────────────────────────
    local function stopDynamic()
        if dyn.mode == "dual" then
            setAccent(dyn.t >= 0.5 and dyn.c2 or dyn.c1)
        elseif dyn.mode == "triple" then
            local seg  = math.floor(dyn.t) % 3
            setAccent((seg==0) and dyn.c1 or (seg==1) and dyn.c2 or dyn.c3)
        end
        dyn.mode = nil
    end

    local function startRainbow()
        dyn.h = 0; dyn.mode = "rainbow"
    end

    local function startDual(c1, c2, speed)
        dyn.c1 = c1; dyn.c2 = c2; dyn.t = 0; dyn.dir = 1
        dyn.speed = speed or 0.60; dyn.mode = "dual"
    end

    local function startTriple(c1, c2, c3, speed)
        dyn.c1 = c1; dyn.c2 = c2; dyn.c3 = c3; dyn.t = 0
        dyn.speed = speed or 0.40; dyn.mode = "triple"
    end

    -- ── Preset helpers ───────────────────────────────────────────────
local function D(n,e,c1,c2)     return { name=n, emoji=e, dynamic="dual",   color1=c1, color2=c2 } end
local function T3(n,e,c1,c2,c3) return { name=n, emoji=e, dynamic="triple", color1=c1, color2=c2, color3=c3 } end
local function R(c) return Color3.fromRGB(c[1],c[2],c[3]) end

-- ═══════════════════════════════════════════════════════════════════
--  SOL THEME SYSTEM — Japanese Mythology & Lunar Aesthetics
--  Categories: Tsuki · Kami · Yokai · Katana · Mugen · Hanabi · Tensei · Taiyo
-- ═══════════════════════════════════════════════════════════════════
local THEME_CATS = {
    -- ══════════════════════════════════════════════════════════════════
    --  TSUKI (月) — THE CONNECTED LUNAR THEMES
    --  Silver Moon  →  the light of the open night sky  (all users)
    --  Blood Moon   →  the eclipse, dark and crimson    (creator only)
    --  Both share the same deep midnight palette and are two phases of
    --  the same moon — eternally linked by 月読命 (Sol).
    --  Eclipse Cycle bridges them: silver → blood → void → silver.
    -- ══════════════════════════════════════════════════════════════════
    {
        name ="Tsuki", emoji ="",
        themes = {
    D("Silver Moon",   "", R{185,205,240},  R{30,28,65}),    -- default user theme
    D("Blood Moon",    "", R{195,25,45},    R{80,5,15}),     -- default creator theme
    D("Crescent",      "", R{160,185,230},  R{8,8,25}),
    D("Full Moon",     "", R{220,228,248},  R{50,55,100}),
    D("New Moon",      "", R{8,8,20},      R{70,80,140}),
    D("Lunar Halo",    "", R{200,215,250},  R{100,115,180}),
    D("Moonrise",      "", R{175,195,235},  R{20,22,55}),
    T3("Eclipse Cycle","", R{185,205,240},  R{195,25,45},  R{8,8,22}),
        },
    },

    -- ── KAMI (神) — Divine Gods ──────────────────────────────────────
    {
        name ="Kami", emoji ="",
        themes = {
    D("Amaterasu",        "", R{255,185,20},  R{255,60,0}),
    D("Susanoo",          "", R{0,120,255},   R{80,0,180}),
    D("Sol",        "", R{200,215,255},  R{20,15,50}),
    D("Izanagi",          "", R{0,190,220},   R{20,0,80}),
    D("Izanami",          "", R{10,5,15},     R{180,0,60}),
    D("Fujin",            "", R{0,230,200},   R{60,80,200}),
    D("Raijin",           "", R{255,240,80},  R{30,80,220}),
    D("Inari",            "", R{255,140,30},  R{220,0,40}),
    D("Benzaiten",        "", R{255,150,200},  R{120,0,220}),
    D("Bishamonten",      "", R{220,0,30},    R{255,180,0}),
    D("Ebisu",            "", R{0,180,140},   R{255,200,0}),
    D("Daikokuten",       "", R{255,195,0},   R{160,80,0}),
    D("Kagutsuchi",       "", R{255,40,0},    R{255,180,0}),
    D("Takemikazuchi",    "", R{240,248,255},  R{60,80,200}),
    D("Okuninushi",       "", R{0,180,80},    R{200,155,0}),
    D("Izumo Dusk",       "", R{220,130,40},  R{80,0,140}),
    D("Shinto Veil",      "", R{255,60,90},   R{8,4,12}),
    D("Divine Gate",      "", R{210,170,120},  R{120,0,30}),
        },
    },

    -- ── YOKAI (妖怪) — Spirits & Demons ─────────────────────────────
    {
        name ="Yokai", emoji ="",
        themes = {
    D("Oni Warlord",      "", R{200,0,30},    R{60,0,0}),
    D("Kitsune",          "", R{255,140,0},   R{255,40,0}),
    D("Tengu",            "", R{0,60,20},     R{255,195,0}),
    D("Kappa",            "", R{0,190,130},   R{0,60,30}),
    D("Yuki-Onna",        "", R{220,240,255},  R{10,15,60}),
    D("Tanuki",           "", R{190,120,40},  R{80,40,10}),
    D("Baku",             "", R{140,0,220},   R{255,200,80}),
    D("Jorogumo",         "", R{200,0,80},    R{10,5,20}),
    D("Raiju",            "", R{80,200,255},  R{200,220,255}),
    D("Yamata-Orochi",    "", R{0,180,80},    R{120,0,20}),
    D("Gashadokuro",      "", R{200,215,230},  R{5,5,10}),
    D("Nurarihyon",       "", R{30,0,60},     R{100,130,180}),
    D("Ittan-momen",      "", R{235,238,245},  R{80,80,110}),
    D("Otengu",           "", R{180,0,0},     R{255,220,80}),
    D("Nekomata",         "", R{255,100,160},  R{80,0,140}),
    D("Shikigami",        "", R{120,0,220},   R{0,220,180}),
    D("Hannya Mask",      "", R{220,0,0},     R{255,220,0}),
    D("Nue",              "", R{15,5,25},     R{160,0,200}),
    D("Shuten-doji",      "", R{200,0,30},    R{160,80,0}),
    D("Enenra",           "", R{50,50,60},    R{0,220,200}),
    D("Yomotsu",          "", R{5,0,10},     R{100,0,60}),
        },
    },

    -- ── KATANA (刀) — Warrior & Blade Themes ────────────────────────
    {
        name ="Katana", emoji ="",
        themes = {
    D("Muramasa",         "", R{220,0,40},    R{10,5,5}),
    D("Masamune",         "", R{200,215,235},  R{30,40,80}),
    D("Kusarigama",       "", R{80,85,95},    R{200,0,30}),
    D("Nodachi",          "", R{15,10,20},    R{180,0,40}),
    D("Tanto",            "", R{230,230,240},  R{180,0,30}),
    D("Tachi Flame",      "", R{255,80,0},    R{200,0,20}),
    D("Naginata",         "", R{255,160,200},  R{180,0,40}),
    D("Shirasaya",        "", R{240,240,245},  R{60,60,80}),
    D("Bloodsteel",       "", R{160,0,30},    R{100,110,120}),
    D("Darksteel",        "", R{20,20,30},    R{80,90,120}),
    D("Crimson Guard",    "", R{200,0,30},    R{80,85,100}),
    D("Void Blade",       "", R{5,0,10},     R{100,0,200}),
    D("Jade Strike",      "", R{0,180,80},    R{0,100,40}),
    D("Gilded Edge",      "", R{220,185,0},   R{140,100,0}),
    D("Ghost Katana",     "", R{220,225,240},  R{10,10,30}),
    D("Ronin Path",       "", R{160,120,60},  R{40,30,20}),
    D("Shogun Decree",    "", R{200,0,30},    R{220,185,0}),
    D("Shadow Dojo",      "", R{10,8,14},    R{140,0,220}),
    D("Steel Sakura",     "", R{255,175,200},  R{120,130,145}),
    D("Iron Oni",         "", R{150,0,20},    R{100,110,120}),
    D("Samurai Dusk",     "", R{200,100,30},  R{60,0,100}),
    D("Kendo Storm",      "", R{0,120,220},   R{200,210,230}),
    D("Demon Slayer",     "", R{255,120,0},   R{0,60,160}),
    D("Last Stand",       "", R{200,0,0},    R{255,185,0}),
        },
    },

    -- ── MUGEN (夢幻) — Dream & Illusion Pastels ───────────────────────
    {
        name ="Mugen", emoji ="",
        themes = {
    D("Cherry Mist",      "", R{255,190,210},  R{200,175,255}),
    D("Wisteria Veil",    "", R{200,170,255},  R{255,185,210}),
    D("Moonbloom",        "", R{220,235,255},  R{180,160,255}),
    D("Sakura Fall",      "", R{255,200,215},  R{255,245,250}),
    D("Tanabata",         "", R{150,170,255},  R{255,200,230}),
    D("Morning Crane",    "", R{200,230,255},  R{240,248,255}),
    D("Yume Kiri",        "", R{200,195,230},  R{230,225,245}),
    D("Obon Night",       "", R{255,180,60},   R{180,0,80}),
    D("Tsuki no Umi",     "", R{170,195,255},  R{120,145,220}),
    D("Hana Ame",         "", R{200,220,255},  R{255,200,220}),
    D("Fuji Haze",        "", R{190,185,215},  R{215,210,235}),
    D("Asagao",           "", R{180,160,255},  R{255,175,220}),
    D("Shiro Kiri",       "", R{240,240,250},  R{200,210,235}),
    D("Yuuyake",          "", R{255,200,170},  R{255,170,200}),
    D("Lotus Pond",       "", R{230,185,220},  R{185,225,230}),
    D("Hanami Eve",       "", R{255,210,225},  R{240,235,255}),
    D("Autumn Lantern",   "", R{230,175,140},  R{200,160,200}),
    D("Koi Dream",        "", R{255,155,130},  R{180,215,255}),
    D("Tea Garden",       "", R{200,210,185},  R{230,225,205}),
    D("Silk Road",        "", R{230,195,220},  R{195,215,240}),
        },
    },

    -- ── HANABI (花火) — Fireworks & Vivid Energy ─────────────────────
    {
        name ="Hanabi", emoji ="",
        themes = {
    D("Grand Finale",     "", R{255,0,120},   R{255,240,0}),
    D("Solar Burst",      "", R{255,200,0},   R{255,80,0}),
    D("Thunder Lotus",    "", R{255,235,0},   R{0,180,255}),
    D("Plasma Shrine",    "", R{0,220,255},   R{180,0,255}),
    D("Lava Shrine",      "", R{255,60,0},    R{255,200,0}),
    D("Acid Rain",        "", R{100,255,0},   R{0,220,255}),
    D("Hyperion",         "", R{255,0,60},    R{0,200,255}),
    D("UV Temple",        "", R{200,0,255},   R{240,248,255}),
    D("Circuit Torii",    "", R{0,220,180},   R{255,100,0}),
    D("Strobe Dojo",      "", R{255,0,200},   R{0,255,240}),
    D("Synthwave Shrine", "", R{255,80,200},  R{80,0,255}),
    D("Gamma Blade",      "", R{0,255,80},    R{200,255,0}),
    D("Vortex Pulse",     "", R{0,100,255},   R{255,0,200}),
    D("Reactor Torii",    "", R{0,220,200},   R{0,255,120}),
    D("Overdrive",        "", R{255,0,30},    R{255,120,0}),
    D("Neon Oni",         "", R{255,0,180},   R{0,255,200}),
    D("Ion Katana",       "", R{0,220,255},   R{240,248,255}),
    D("Glitch Shrine",    "", R{255,0,230},   R{0,240,255}),
    D("Hot Festival",     "", R{255,100,0},   R{255,0,120}),
    D("Power Chime",      "", R{255,240,0},   R{0,200,255}),
    D("Dragon Festival",  "", R{255,30,0},    R{255,210,0}),
    D("Neon Sakura",      "", R{255,0,160},   R{160,0,255}),
    D("Afterburner",      "", R{255,120,0},   R{255,240,80}),
    D("Radiant Shrine",   "", R{255,255,255},  R{255,185,0}),
        },
    },

    -- ── TENSEI (転生) — Triple-Phase Reincarnation ────────────────────
    {
        name ="Tensei", emoji ="",
        themes = {
    T3("Kami Cycle",      "", R{255,185,20},  R{220,35,65},  R{8,4,12}),
    T3("Solar Eclipse",   "", R{255,200,0},   R{10,5,5},    R{200,0,30}),
    T3("Infernal Torii",  "", R{255,40,0},    R{255,160,0},  R{220,0,40}),
    T3("Three Realms",    "", R{0,220,180},   R{120,0,220},  R{220,0,40}),
    T3("Shinto Aurora",   "", R{0,220,160},   R{120,0,220},  R{5,5,25}),
    T3("Susanoo Storm",   "", R{0,80,200},    R{220,230,255}, R{5,5,40}),
    T3("Izanami Descent", "", R{5,0,10},     R{180,0,60},   R{255,170,0}),
    T3("Kitsune Nine",    "", R{255,140,0},   R{220,0,40},   R{5,5,10}),
    T3("Raijin Fury",     "", R{50,120,255},  R{255,240,80},  R{200,0,255}),
    T3("Sakura Storm",    "", R{255,180,210},  R{255,0,60},   R{60,0,120}),
    T3("Tsuki Phases",    "", R{240,245,255},  R{120,135,200}, R{10,10,40}),
    T3("Yokai Hunt",      "", R{200,0,30},    R{255,140,0},   R{10,5,5}),
    T3("Void Trinity",    "", R{5,0,10},     R{80,0,160},   R{180,0,40}),
    T3("Dragon 3 Fires",  "", R{5,5,10},    R{220,0,0},    R{255,195,0}),
    T3("Spirit Drift",    "", R{235,240,255},  R{140,0,220},  R{10,5,25}),
    T3("Oni Cycle",       "", R{200,0,30},    R{10,5,5},    R{255,180,0}),
    T3("Divine Sequence", "", R{255,255,255},  R{220,185,0},  R{200,0,30}),
    T3("Muramasa Arc",    "", R{230,235,245},  R{180,0,40},   R{5,5,5}),
    T3("Mountain Path",   "", R{190,200,230},  R{0,160,140},  R{5,15,50}),
    T3("Obon Spirits",    "", R{255,180,60},  R{180,0,100},  R{15,5,25}),
    T3("Chaos Kanji",     "", R{220,0,30},    R{100,0,220},  R{0,220,200}),
    T3("Celestial Accord","", R{220,185,0},   R{0,160,220},  R{220,0,100}),
    T3("Eternal Shrine",  "", R{255,185,20},  R{255,60,0},   R{120,0,220}),
    T3("Paradox Gate",    "", R{240,245,255},  R{5,5,10},    R{200,0,30}),
        },
    },

    -- ── TAIYO (太陽) — Rainbow Solar Spectrum ─────────────────────────
    {
        name ="Taiyo", emoji ="",
        themes = {
            { name="Spectrum", emoji="", dynamic="rainbow" },
        },
    },

    -- ── KURAI (暗) — Void, Shadow & Abyss ────────────────────────────
    {
        name ="Kurai", emoji ="",
        themes = {
    D("Void Pulse",        "", R{80,0,180},    R{3,2,8}),
    D("Shadow Moon",       "", R{40,0,80},     R{2,2,10}),
    D("Dark Kami",         "", R{60,0,120},    R{5,3,15}),
    D("Abyss Gate",        "", R{5,0,15},     R{100,0,60}),
    D("Null Space",        "", R{8,6,20},     R{120,0,180}),
    D("Obsidian",          "", R{20,15,30},    R{80,70,100}),
    D("Phantom Veil",      "", R{10,8,18},    R{140,0,100}),
    D("Black Torii",       "", R{3,2,8},      R{180,0,40}),
    D("Dark Eclipse",      "", R{5,3,12},     R{160,0,80}),
    D("Silent Void",       "", R{2,2,8},      R{60,0,120}),
    D("Cursed Ink",        "", R{8,4,16},     R{200,0,60}),
    D("Midnight Shrine",   "", R{4,4,14},     R{80,80,180}),
        },
    },

    -- ── NAMI (波) — Ocean, Tide & Depth ──────────────────────────────
    {
        name ="Nami", emoji ="",
        themes = {
    D("Deep Current",      "", R{0,100,200},   R{0,30,80}),
    D("Moonlit Tide",      "", R{120,180,255},  R{0,40,100}),
    D("Coral Drift",       "", R{255,120,100},  R{0,120,180}),
    D("Sea Glass",         "", R{0,200,180},   R{0,80,120}),
    D("Storm Surge",       "", R{40,80,160},   R{180,200,255}),
    D("Abyssal Trench",    "", R{0,40,100},    R{0,180,160}),
    D("Tsunami",           "", R{0,180,220},   R{0,60,120}),
    D("Koi Pond",          "", R{255,140,60},  R{0,140,200}),
    D("Pacific Void",      "", R{0,20,60},    R{0,200,200}),
    D("Umi no Hoshi",      "", R{200,220,255},  R{0,80,200}),
    D("Coral Shrine",      "", R{255,100,120},  R{0,160,200}),
    D("Wave Torii",        "", R{255,180,60},  R{0,120,220}),
        },
    },
}

-- Flatten THEME_CATS → THEMES for backward compat (chat commands, persistence)
local THEMES = {}
for _, cat in ipairs(THEME_CATS) do
    for _, t in ipairs(cat.themes) do
        THEMES[#THEMES + 1] = t
    end
end


    -- ── Public API ───────────────────────────────────────────────────
    return {
        stopDynamic  = stopDynamic,
        startRainbow = startRainbow,
        startDual    = startDual,
        startTriple  = startTriple,
        THEME_CATS   = THEME_CATS,
        THEMES       = THEMES,
    }
end
