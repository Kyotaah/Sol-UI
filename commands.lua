--[[
  Sol UI — commands.lua
  All command helpers + executeCommand dispatcher.
  Load via:  local Cmds = loadstring(game:HttpGet(URL))()

  ctx requires:
    Players, RunService, UIS, RepStore, Player, IS_CREATOR
    alive, Notify, getPrefix, setPrefix
    state      = { coinActive, tracerActive, spamElectroActive, antiFallEnabled,
                   infLifeAuto, knockbackActive, hoverActive, auraActive,
                   trailActive, musicEnabled }
    toggles    = { togCoin, togTracer, togSpamE, togFall, togInfLife,
                   togKnock, togHover, togAura, togTrail, togMusic }
    performHeal, setMusicEnabled, nextTrack, setMusicVolume
    setOutline, openCmdBarWindow, parseSummon, formatNum
    aliasRead, aliasWrite
    THEMES, stopDynamic, startRainbow, startDual, setAccent
    Camera, Lighting, CoreGui, genv, _sharedFPS (table {v})
--]]

return function(ctx)
    local Players          = ctx.Players
    local RunService       = ctx.RunService
    local UIS              = ctx.UIS
    local RepStore         = ctx.RepStore
    local Player           = ctx.Player
    local IS_CREATOR       = ctx.IS_CREATOR
    local alive            = ctx.alive
    local Notify           = ctx.Notify
    local getPrefix        = ctx.getPrefix
    local setPrefix        = ctx.setPrefix
    local state            = ctx.state
    local toggles          = ctx.toggles
    local performHeal      = ctx.performHeal
    local setMusicEnabled  = ctx.setMusicEnabled
    local nextTrack        = ctx.nextTrack
    local setMusicVolume   = ctx.setMusicVolume
    local setOutline       = ctx.setOutline
    local openCmdBarWindow = ctx.openCmdBarWindow
    local parseSummon      = ctx.parseSummon
    local formatNum        = ctx.formatNum
    local aliasRead        = ctx.aliasRead
    local aliasWrite       = ctx.aliasWrite
    local THEMES           = ctx.THEMES
    local stopDynamic      = ctx.stopDynamic
    local startRainbow     = ctx.startRainbow
    local startDual        = ctx.startDual
    local setAccent        = ctx.setAccent
    local Camera           = ctx.Camera
    local Lighting         = ctx.Lighting
    local CoreGui          = ctx.CoreGui
    local genv             = ctx.genv
    local _sharedFPSRef    = ctx._sharedFPS  -- table {v} so value stays live

    -- ── Helpers ──────────────────────────────────────────────────────
    local function findPlayer(name)
        local low = name:lower()
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Name:lower():sub(1,#low)==low or
               p.DisplayName:lower():sub(1,#low)==low then return p end
        end
        return nil
    end

    local function parseToggle(str, current)
        local s = (str or ""):lower()
        if s=="on"  or s=="1" or s=="true"  then return true  end
        if s=="off" or s=="0" or s=="false" then return false end
        return not current
    end

    local UN_MAP = {
        unfly="fly",unflight="fly",unfl="fly",
        unnoclip="noclip",unnc="noclip",unghost="noclip",
        uncm="coinmagnet",unmagnet="coinmagnet",uncoins="coinmagnet",uncoinmagnet="coinmagnet",
        untr="tracers",untracers="tracers",untracer="tracers",
        unspam="spam",unspame="spam",unelectro="spam",
        unaf="antifall",unantifall="antifall",unnofall="antifall",
        unil="inflife",uninf="inflife",uninfinf="inflife",uninflife="inflife",
        unknock="knock",unknockback="knock",unkb="knock",
        unhover="hover",unfloat="hover",
        unaura="aura",unau="aura",
        untrail="trail",untr2="trail",
        unmusic="music",unm="music",
    }

    -- State accessors (bridge upvalue refs via state table)
    local function getState(k)    return state[k] end
    local function setState(k, v) state[k] = v    end

local function _cmdFly(args)
    local enabled = parseToggle(args, _G._SolFly or false)
    _G._SolFly = enabled
    if not enabled then Notify("Fly OFF", 2); return end
    task.spawn(function()
        local char = Player.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        local hum  = char and char:FindFirstChildWhichIsA("Humanoid")
        if not hrp or not hum then
            Notify("No character found", 2); _G._SolFly = false; return
        end
        local origWS = hum.WalkSpeed
        local _, origJH = pcall(function() return hum.JumpHeight end)
        origJH = type(origJH)=="number" and origJH or 7.2
        local origJP = hum.JumpPower
        hum.WalkSpeed = 0
        pcall(function() hum.JumpHeight = 0 end)
        pcall(function() hum.JumpPower  = 0 end)
        local bv, bg, useModern = nil, nil, false
        pcall(function()
            local att = Instance.new("Attachment")
            att.Name = "SolFlyAtt"; att.Parent = hrp
            local lv = Instance.new("LinearVelocity")
            lv.Name = "SolFlyBV"; lv.Attachment0 = att
            lv.MaxForce = 1e5
            lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
            lv.VectorVelocity = Vector3.zero; lv.Parent = hrp; bv = lv
            local av = Instance.new("AngularVelocity")
            av.Name = "SolFlyBG"; av.Attachment0 = att
            av.MaxTorque = 1e5; av.AngularVelocity = Vector3.zero
            av.Parent = hrp; bg = av; useModern = true
        end)
        if not useModern then
            local _bv = Instance.new("BodyVelocity")
            _bv.Name = "SolFlyBV"; _bv.MaxForce = Vector3.new(1e5,1e5,1e5)
            _bv.Velocity = Vector3.zero; _bv.Parent = hrp; bv = _bv
            local _bg = Instance.new("BodyGyro")
            _bg.Name = "SolFlyBG"; _bg.MaxTorque = Vector3.new(0,1e5,0)
            _bg.D = 200; _bg.P = 3000; _bg.CFrame = hrp.CFrame
            _bg.Parent = hrp; bg = _bg
        end
        local function setVel(v3)
            pcall(function()
                if useModern then bv.VectorVelocity = v3 else bv.Velocity = v3 end
            end)
        end
        local function setRot(cf)
            pcall(function()
                if useModern then bg.AngularVelocity = Vector3.zero
                else bg.CFrame = cf end
            end)
        end
        local floatY = hrp.Position.Y + 3.2
        local t0f = os.clock()
        while os.clock()-t0f < 0.65 and _G._SolFly and alive() do
            if not hrp.Parent then break end
            local prog = math.min((os.clock()-t0f)/0.65, 1)
            local ease = 1-(1-prog)^3
            local curY = hrp.Position.Y
            local liftV = ((curY+(floatY-curY)*ease)-curY)/0.016
            setVel(Vector3.new(0, math.clamp(liftV*2,0,28), 0))
            task.wait()
        end
        if hrp.Parent then setVel(Vector3.zero) end
        task.wait(0.18)
        local FLY_SPEED, ACCEL = 60, 12
        local vel = Vector3.new(0,0,0)
        local isMob = UIS.TouchEnabled and not UIS.KeyboardEnabled
        local flyConn = RunService.RenderStepped:Connect(function(dt)
            if not _G._SolFly or not alive() then return end
            if not hrp or not hrp.Parent then return end
            local cf = workspace.CurrentCamera.CFrame
            local cL, cR = cf.LookVector, cf.RightVector
            local fF = Vector3.new(cL.X,0,cL.Z)
            local fR = Vector3.new(cR.X,0,cR.Z)
            if fF.Magnitude>0.001 then fF=fF.Unit end
            if fR.Magnitude>0.001 then fR=fR.Unit end
            local inp = Vector3.new(0,0,0)
            if isMob then
                pcall(function()
                    local md = hum.MoveDirection
                    if md.Magnitude>0.01 then
                        inp = inp + cL*md:Dot(fF) + cR*md:Dot(fR)
                    end
                end)
            else
                pcall(function()
                    if UIS:IsKeyDown(Enum.KeyCode.W) then inp=inp+cL end
                    if UIS:IsKeyDown(Enum.KeyCode.S) then inp=inp-cL end
                    if UIS:IsKeyDown(Enum.KeyCode.A) then inp=inp-cR end
                    if UIS:IsKeyDown(Enum.KeyCode.D) then inp=inp+cR end
                    if UIS:IsKeyDown(Enum.KeyCode.Space) then inp=inp+Vector3.new(0,1,0) end
                    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or
                       UIS:IsKeyDown(Enum.KeyCode.LeftShift) then
                        inp=inp-Vector3.new(0,1,0) end
                end)
            end
            local tgt = inp.Magnitude>0.001 and inp.Unit*FLY_SPEED or Vector3.zero
            vel = vel:Lerp(tgt, math.min(dt*ACCEL,1))
            setVel(vel)
            if vel.Magnitude>1 then
                local dir = Vector3.new(vel.X,0,vel.Z)
                if dir.Magnitude>0.01 then
                    setRot(CFrame.new(hrp.Position, hrp.Position+dir))
                end
            end
        end)
        while _G._SolFly and alive() do task.wait(0.1) end
        flyConn:Disconnect()
        pcall(function() bv:Destroy() end)
        pcall(function() bg:Destroy() end)
        pcall(function()
            local att=hrp:FindFirstChild("SolFlyAtt"); if att then att:Destroy() end
        end)
        local ch2 = Player.Character
        local hm2 = ch2 and ch2:FindFirstChildWhichIsA("Humanoid")
        if hm2 then
            hm2.WalkSpeed = origWS
            pcall(function() hm2.JumpHeight = origJH end)
            pcall(function() hm2.JumpPower  = origJP  end)
        end
    end)
    local isMob = UIS.TouchEnabled and not UIS.KeyboardEnabled
    if isMob then Notify("Fly ON  ·  Tilt joystick to fly", 3)
    else Notify("Fly ON  ·  WASD + look  ·  Space/Ctrl = vertical", 3) end
end

local function _cmdBuy(args)
    if args=="" then Notify("Usage: buy <item1, item2>", 2); return end
    local list = {}
    for item in args:gmatch("[^,]+") do
        item = item:match("^%s*(.-)%s*$")
        if item~="" then list[#list+1]=item end
    end
    if #list==0 then for w in args:gmatch("%S+") do list[#list+1]=w end end
    local pr = RepStore:FindFirstChild("PurchaseItem")
    if not pr then Notify("PurchaseItem remote not found", 2); return end
    for _, token in ipairs(list) do
        local real = aliasMap[token:lower()]
        if real then
            task.spawn(function()
                local ok = pcall(function() pr:FireServer(real, 0) end)
                Notify((ok and "Bought: " or "Failed: ")..real, 1)
            end)
            task.wait(0.12)
        else Notify("Unknown item: "..token, 1.5) end
    end
end

local function _cmdTheme(args)
    if not IS_CREATOR then Notify("Creator only", 2); return end
    if args=="" then
        local parts={}
        for i,p in ipairs(THEMES) do parts[#parts+1]=i..". "..p.name end
        Notify(table.concat(parts,"  |  "),8); return
    end
    if args:lower()=="rainbow" then
        stopDynamic(); startRainbow(); Notify("Rainbow mode",2.5); return
    end
    local idx=tonumber(args)
    if idx then
        local p=THEMES[math.floor(idx)]
        if p then
            if     p.dynamic=="rainbow" then stopDynamic();startRainbow();Notify("Rainbow",2.5)
            elseif p.dynamic=="dual"    then stopDynamic();startDual(p.color1,p.color2);Notify(p.name,2.5)
            else stopDynamic();setAccent(p.color);Notify(p.name,2) end
        else Notify("Index 1-"..#THEMES,2) end
        return
    end
    for _,p in ipairs(THEMES) do
        if p.name:lower():find(args:lower(),1,true) then
            if     p.dynamic=="rainbow" then stopDynamic();startRainbow();Notify("Rainbow",2.5)
            elseif p.dynamic=="dual"    then stopDynamic();startDual(p.color1,p.color2);Notify(p.name,2.5)
            else stopDynamic();setAccent(p.color);Notify(p.name,2) end
            return
        end
    end
    Notify("Theme not found: "..args,2)
end

local function _cmdAddAlias(args)
    if args=="" then Notify("Usage: addalias <command> <alias>",3); return end
    local tokens={}
    for w in args:gmatch("%S+") do tokens[#tokens+1]=w end
    if #tokens<2 then Notify("Usage: addalias <command> <alias>",3); return end
    local aName=tokens[#tokens]:lower()
    table.remove(tokens,#tokens)
    local aCmd=table.concat(tokens," ")
    local BUILTIN={help=1,heal=1,speed=1,jump=1,fly=1,noclip=1,tp=1,bring=1,
        reset=1,buy=1,money=1,music=1,skip=1,vol=1,coinmagnet=1,
        tracers=1,spam=1,antifall=1,inflife=1,knock=1,hover=1,aura=1,
        trail=1,outline=1,theme=1,prefix=1,summon=1,fps=1,ping=1,
        cmdbar=1,addalias=1,removealias=1,aliases=1,terminate=1}
    if BUILTIN[aName] then
        Notify('"'..aName..'" is built-in — pick another alias name',3); return
    end
    local tbl=aliasRead(); tbl[aName]=aCmd; aliasWrite(tbl)
    Notify(string.format("Alias saved:  /%s  →  %s",aName,aCmd),3)
end

local function _cmdNametag(args)
    if not IS_CREATOR then Notify("Creator only",2); return end
    local char=Player.Character
    local hrpN=char and char:FindFirstChild("HumanoidRootPart")
    if not hrpN then Notify("No character",2); return end
    if args=="" or args:lower()=="off" then
        local old=hrpN:FindFirstChild("SolNameTag")
        if old then old:Destroy();Notify("Nametag removed",2)
        else Notify("No custom nametag active",2) end
    else
        local old2=hrpN:FindFirstChild("SolNameTag")
        if old2 then old2:Destroy() end
        local bb=Instance.new("BillboardGui",hrpN)
        bb.Name="SolNameTag";bb.StudsOffset=Vector3.new(0,3,0)
        bb.Size=UDim2.new(0,200,0,30);bb.AlwaysOnTop=true
        local lbl=Instance.new("TextLabel",bb)
        lbl.Size=UDim2.new(1,0,1,0);lbl.BackgroundTransparency=1
        lbl.Text=args;lbl.TextColor3=ACCENT
        lbl.Font=Enum.Font.GothamBold;lbl.TextSize=10
        lbl.TextStrokeTransparency=0.5
        onAccent(function(c) if lbl.Parent then lbl.TextColor3=c end end)
        Notify("Nametag: "..args,2)
    end
end

local function _cmdTerminate()
    Notify("Sol terminated.",2)
    task.spawn(function()
        task.wait(0.3)
        _G._SolFly=false; _G._SolNoclip=false
        state.coinActive=false;        pcall(function() toggles.togCoin:Set(false,true) end)
        state.tracerActive=false;      pcall(function() toggles.togTracer:Set(false,true) end)
        state.spamElectroActive=false; pcall(function() toggles.togSpamE:Set(false,true) end)
        state.antiFallEnabled=false;   pcall(function() toggles.togFall:Set(false,true) end)
        state.infLifeAuto=false;       pcall(function() toggles.togInfLife:Set(false,true) end)
        state.knockbackActive=false;   pcall(function() toggles.togKnock:Set(false,true) end)
        state.hoverActive=false;       pcall(function() toggles.togHover:Set(false,true) end)
        state.auraActive=false;        pcall(function() toggles.togAura:Set(false,true) end)
        state.trailActive=false;       pcall(function() toggles.togTrail:Set(false,true) end)
        setMusicEnabled(false);  pcall(function() toggles.togMusic:Set(false,true) end)
        pcall(function()
            local char=Player.Character
            local hum=char and char:FindFirstChildWhichIsA("Humanoid")
            local hrp=char and char:FindFirstChild("HumanoidRootPart")
            if hum then
                hum.WalkSpeed=16
                pcall(function() hum.JumpHeight=7.2 end)
                pcall(function() hum.JumpPower=50 end)
            end
            if hrp then
                local bv=hrp:FindFirstChild("SolFlyBV");if bv then bv:Destroy() end
                local bg=hrp:FindFirstChild("SolFlyBG");if bg then bg:Destroy() end
            end
            if char then
                for _,p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then pcall(function() p.CanCollide=true end) end
                end
            end
        end)
        pcall(function() Camera.CameraType=Enum.CameraType.Custom end)
        genv.SolSession=nil
        pcall(function()
            local fg=CoreGui:FindFirstChild("SolFlyBtns") or Player.PlayerGui:FindFirstChild("SolFlyBtns")
            if fg then fg:Destroy() end
            if ctx._cmdWin then ctx._cmdWin:Destroy();ctx._cmdWin=nil end
        end)
        pcall(function()
            for _,name in ipairs({"SolUI","SolStatus","SolKey","SolIntro","SolNotify","SolFlyBtns","SolCmdWin"}) do
                local g=CoreGui:FindFirstChild(name);if g then g:Destroy() end
                local p=Player.PlayerGui:FindFirstChild(name);if p then p:Destroy() end
            end
        end)
        pcall(function()
            local SS=game:GetService("SoundService")
            local s1=SS:FindFirstChild("SolMusic");if s1 then s1:Stop();s1:Destroy() end
            local s2=workspace:FindFirstChild("SolMusic");if s2 then s2:Stop();s2:Destroy() end
        end)
        pcall(function()
            local box=workspace:FindFirstChild("SolAFKBox");if box then box:Destroy() end
        end)
        pcall(function()
            for _,ch in ipairs(workspace:GetChildren()) do
                if ch.Name=="SolBead" then pcall(function() ch:Destroy() end) end
            end
        end)
        pcall(function()
            for _,n in ipairs({"SolIntroBur","SolIntroCC","SolIntroDOF"}) do
                local e=Lighting:FindFirstChild(n);if e then e:Destroy() end
            end
        end)
    end)
end

executeCommand = function(msg)
    local rest = msg
    if rest:sub(1,#getPrefix())==getPrefix() then
        rest = rest:sub(#getPrefix()+1)
    end
    rest = rest:match("^%s*(.-)%s*$") or rest
    local cmd, args = rest:match("^(%S+)%s*(.*)$")
    if not cmd or cmd=="" then return end
    cmd=cmd:lower(); args=args or ""

    local m1=UN_MAP[cmd]; if m1 then cmd=m1; args="off" end

    local userAliases=aliasRead()
    local expansion=userAliases[cmd]
    if expansion and type(expansion)=="string" then
        local ep=expansion:match("^%s*(.-)%s*$")
        local ec,ea=ep:match("^(%S+)%s*(.*)$")
        if ec and ec~="" then
            cmd=ec:lower()
            args=args~="" and (ea.." "..args):match("^%s*(.-)%s*$") or ea
        end
    end

    local m2=UN_MAP[cmd]; if m2 then cmd=m2; args="off" end

    if cmd=="help" or cmd=="?" or cmd=="cmds" then
        Notify("Commands printed to F9 console — type /help",3)
        print(string.rep("═",56))
        print("SOL UI  (prefix:"..getPrefix()..")")
        local rows={
            "heal · speed <n> · jump <n> · reset",
            "fly | unfly · noclip | unnc · hover · antifall",
            "tp <player> · bring <player>",
            "coinmagnet · tracers · spam · inflife · knock · aura · trail",
            "buy <item> · money",
            "music · skip · vol <n>",
            "outline <color|off> · theme <name>",
            "prefix <c> · cmdbar · fps · ping",
            "addalias <cmd> <alias> · removealias · aliases",
            "summon electro <shape> · invisible · nametag <text|off>",
            "rejoin · exec <lua> · remotes · players · tpme",
            "terminate",
        }
        for _,r in ipairs(rows) do print("  "..r) end
        print(string.rep("═",56))

    elseif cmd=="heal" or cmd=="h" then
        task.spawn(function() performHeal(Notify) end)
        Notify("Healing...")

    elseif cmd=="speed" or cmd=="ws" or cmd=="walkspeed" or cmd=="spd" then
        local n=tonumber(args)
        if not n then Notify("Usage: speed <n>",2); return end
        n=math.clamp(n,0,500)
        local hum=Player.Character and Player.Character:FindFirstChildWhichIsA("Humanoid")
        if hum then hum.WalkSpeed=n; Notify("Speed → "..n,2)
        else Notify("No character",2) end

    elseif cmd=="jump" or cmd=="jp" or cmd=="jumpheight" or cmd=="jh" or cmd=="jumppower" then
        local n=tonumber(args)
        if not n then Notify("Usage: jump <n>",2); return end
        n=math.clamp(n,0,999)
        local hum=Player.Character and Player.Character:FindFirstChildWhichIsA("Humanoid")
        if hum then
            pcall(function() hum.JumpHeight=n end)
            pcall(function() hum.JumpPower=n end)
            Notify("Jump → "..n,2)
        else Notify("No character",2) end

    elseif cmd=="fly" or cmd=="flight" or cmd=="fl" then
        _cmdFly(args)

    elseif cmd=="noclip" or cmd=="nc" or cmd=="ghost" then
        local en=parseToggle(args,_G._SolNoclip or false)
        _G._SolNoclip=en
        if en then
            task.spawn(function()
                while _G._SolNoclip and alive() do
                    pcall(function()
                        local ch=Player.Character
                        if ch then
                            for _,p in ipairs(ch:GetDescendants()) do
                                if p:IsA("BasePart") then p.CanCollide=false end
                            end
                        end
                    end)
                    task.wait()
                end
            end)
            Notify("Noclip ON",2)
        else
            pcall(function()
                local ch=Player.Character
                if ch then
                    for _,p in ipairs(ch:GetDescendants()) do
                        if p:IsA("BasePart") then p.CanCollide=true end
                    end
                end
            end)
            Notify("Noclip OFF",2)
        end

    elseif cmd=="reset" or cmd=="respawn" or cmd=="suicide" or cmd=="die" then
        pcall(function()
            local hum=Player.Character and Player.Character:FindFirstChildWhichIsA("Humanoid")
            if hum then hum.Health=0 end
        end)
        Notify("Resetting...",1.5)

    elseif cmd=="tp" or cmd=="teleport" or cmd=="goto" then
        if args=="" then Notify("Usage: tp <player>",2); return end
        local tgt=findPlayer(args)
        if not tgt then Notify("Player not found: "..args,2); return end
        local tHRP=tgt.Character and tgt.Character:FindFirstChild("HumanoidRootPart")
        local mHRP=Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
        if tHRP and mHRP then mHRP.CFrame=tHRP.CFrame*CFrame.new(3,0,0); Notify("TP → "..tgt.DisplayName,2)
        else Notify("Character not loaded",2) end

    elseif cmd=="bring" or cmd=="pull" then
        if not IS_CREATOR then Notify("Creator only",2); return end
        if args=="" then Notify("Usage: bring <player>",2); return end
        local tgt=findPlayer(args)
        if not tgt then Notify("Player not found: "..args,2); return end
        local tHRP=tgt.Character and tgt.Character:FindFirstChild("HumanoidRootPart")
        local mHRP=Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
        if tHRP and mHRP then tHRP.CFrame=mHRP.CFrame*CFrame.new(4,0,0); Notify("Brought "..tgt.DisplayName,2)
        else Notify("Character not loaded",2) end

    elseif cmd=="coinmagnet" or cmd=="cm" or cmd=="magnet" or cmd=="coins" then
        state.coinActive=parseToggle(args,state.coinActive)
        pcall(function() toggles.togCoin:Set(state.coinActive,true) end)
        Notify("Coin Magnet "..(state.coinActive and "ON" or "OFF"),2)

    elseif cmd=="tracers" or cmd=="tr" or cmd=="tracer" then
        state.tracerActive=parseToggle(args,state.tracerActive)
        pcall(function() toggles.togTracer:Set(state.tracerActive,true) end)
        Notify("Tracers "..(state.tracerActive and "ON" or "OFF"),2)

    elseif cmd=="spam" or cmd=="spame" or cmd=="electro" or cmd=="se" then
        state.spamElectroActive=parseToggle(args,state.spamElectroActive)
        pcall(function() toggles.togSpamE:Set(state.spamElectroActive,true) end)
        Notify("Spam Electro "..(state.spamElectroActive and "ON" or "OFF"),2)

    elseif cmd=="antifall" or cmd=="af" or cmd=="nofall" then
        state.antiFallEnabled=parseToggle(args,state.antiFallEnabled)
        pcall(function() toggles.togFall:Set(state.antiFallEnabled,true) end)
        Notify("Anti-Fall "..(state.antiFallEnabled and "ON" or "OFF"),2)

    elseif cmd=="inflife" or cmd=="il" or cmd=="inf" or cmd=="infinf" then
        state.infLifeAuto=parseToggle(args,state.infLifeAuto)
        pcall(function() toggles.togInfLife:Set(state.infLifeAuto,true) end)
        Notify("Inf Life "..(state.infLifeAuto and "ON" or "OFF"),2)

    elseif cmd=="knock" or cmd=="knockback" or cmd=="kb" then
        state.knockbackActive=parseToggle(args,state.knockbackActive)
        pcall(function() toggles.togKnock:Set(state.knockbackActive,true) end)
        Notify("Knockback "..(state.knockbackActive and "ON" or "OFF"),2)

    elseif cmd=="hover" or cmd=="float" then
        state.hoverActive=parseToggle(args,state.hoverActive)
        pcall(function() toggles.togHover:Set(state.hoverActive,true) end)
        Notify("Hover "..(state.hoverActive and "ON" or "OFF"),2)

    elseif cmd=="aura" or cmd=="au" then
        state.auraActive=parseToggle(args,state.auraActive)
        pcall(function() toggles.togAura:Set(state.auraActive,true) end)
        Notify("Aura "..(state.auraActive and "ON" or "OFF"),2)

    elseif cmd=="trail" or cmd=="tr2" then
        state.trailActive=parseToggle(args,state.trailActive)
        pcall(function() toggles.togTrail:Set(state.trailActive,true) end)
        Notify("Trail "..(state.trailActive and "ON" or "OFF"),2)

    elseif cmd=="music" or cmd=="m" or cmd=="mu" then
        local v=parseToggle(args,state.musicEnabled)
        setMusicEnabled(v)
        pcall(function() toggles.togMusic:Set(v,true) end)
        Notify("Music "..(v and "ON" or "OFF"),2)

    elseif cmd=="skip" or cmd=="next" or cmd=="ns" or cmd=="nexttrack" then
        nextTrack(); Notify("Skipping...",1.5)

    elseif cmd=="vol" or cmd=="volume" or cmd=="v" then
        local n=tonumber(args)
        if not n then Notify("Usage: vol <1-100>",2); return end
        setMusicVolume(math.clamp(math.floor(n),1,100)/100)
        Notify("Volume: "..math.clamp(math.floor(n),1,100).."%",2)

    elseif cmd=="buy" or cmd=="b" or cmd=="get" or cmd=="g" or cmd=="purchase" then
        _cmdBuy(args)

    elseif cmd=="money" or cmd=="cash" or cmd=="bal" or cmd=="balance" or cmd=="stats" then
        local ls=Player:FindFirstChild("leaderstats")
        if not ls then Notify("leaderstats not found",2); return end
        if args~="" then
            local stat=ls:FindFirstChild(args)
            if stat then Notify(args.." → "..formatNum(stat.Value),4)
            else Notify("'"..args.."' not found",1.5) end
        else
            local parts={}
            for _,child in ipairs(ls:GetChildren()) do
                if child:IsA("IntValue") or child:IsA("NumberValue") then
                    parts[#parts+1]=child.Name..": "..formatNum(child.Value)
                end
            end
            Notify(#parts>0 and table.concat(parts,"  |  ") or "No currencies found",5)
        end

    elseif cmd=="outline" or cmd=="ol" then
        if args=="" then Notify("Usage: outline <color|off>",2)
        else setOutline(args) end

    elseif cmd=="theme" then
        _cmdTheme(args)

    elseif cmd=="prefix" or cmd=="pref" then
        if args~="" then setPrefix(args); Notify("Prefix → "..getPrefix(),2)
        else Notify("Current prefix: "..getPrefix(),2) end

    elseif cmd=="fps" then
        Notify("FPS: "..tostring(_sharedFPSRef.v),2)

    elseif cmd=="ping" or cmd=="ms" then
        local _,pv=pcall(function()
            return game:GetService("Stats").Network.ServerStatsItem["Data Ping"].Value
        end)
        Notify("Ping: "..(type(pv)=="number" and math.floor(pv).." ms" or "N/A"),2)

    elseif cmd=="cmdbar" or cmd=="cb" or cmd=="commandbar" then
        openCmdBarWindow()

    elseif cmd=="addalias" or cmd=="aa" then
        _cmdAddAlias(args)

    elseif cmd=="removealias" or cmd=="rmalias" or cmd=="ra" then
        if args=="" then Notify("Usage: removealias <alias>",2); return end
        local aName=args:match("^%S+"):lower()
        local tbl=aliasRead()
        if tbl[aName] then
            tbl[aName]=nil; aliasWrite(tbl)
            Notify("Alias removed: /"..aName,2)
        else Notify('No alias "'..aName..'"',2) end

    elseif cmd=="aliases" then
        local tbl=aliasRead()
        local count=0; for _ in pairs(tbl) do count=count+1 end
        if count==0 then Notify("No aliases yet — use addalias",3)
        else
            local batch={}
            for n,v in pairs(tbl) do
                batch[#batch+1]=string.format("/%s → %s",n,v)
                if #batch>=4 then Notify(table.concat(batch,"\n"),6); batch={}; task.wait(0.08) end
            end
            if #batch>0 then Notify(table.concat(batch,"\n"),6) end
        end

    elseif cmd=="summon" then
        local sub,rest2=args:match("^(%S+)%s*(.*)$")
        if sub and sub:lower()=="electro" then task.spawn(function() parseSummon(rest2) end)
        else Notify("Usage: summon electro <shape> [size]",4) end

    elseif cmd=="exec" or cmd=="run" or cmd=="lua" then
        if not IS_CREATOR then Notify("Creator only",2); return end
        if args=="" then Notify("Usage: exec <lua code>",2); return end
        task.spawn(function()
            local fn,err=(loadstring or load)(args)
            if fn then
                local ok,re=pcall(fn)
                if not ok then Notify("Exec error: "..tostring(re):sub(1,80),4) end
            else Notify("Syntax error: "..tostring(err):sub(1,80),4) end
        end)
        Notify("Executing…",1)

    elseif cmd=="remotes" or cmd=="rems" then
        if not IS_CREATOR then Notify("Creator only",2); return end
        local found={}
        pcall(function()
            for _,v in ipairs(RepStore:GetDescendants()) do
                if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
                    found[#found+1]=v.Name.." ("..v.ClassName..")"
                end
            end
        end)
        if #found==0 then Notify("No remotes in ReplicatedStorage",3)
        else
            Notify(#found.." remote(s) — see F9",4)
            print("── Sol Remotes ── ("..#found..")")
            for _,r in ipairs(found) do print("  "..r) end
        end

    elseif cmd=="players" or cmd=="plist" or cmd=="who" then
        local parts={}
        for _,p in ipairs(Players:GetPlayers()) do
            parts[#parts+1]=p.DisplayName.." ["..p.UserId.."]"
        end
        Notify(table.concat(parts,"  |  "),6)

    elseif cmd=="tpme" or cmd=="tphere" or cmd=="pullall" then
        if not IS_CREATOR then Notify("Creator only",2); return end
        local mHRP=Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
        if not mHRP then Notify("No character",2); return end
        local count=0
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=Player then
                pcall(function()
                    local h=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                    if h then
                        h.CFrame=mHRP.CFrame*CFrame.new(math.random(-6,6),0,math.random(-6,6))
                        count=count+1
                    end
                end)
                task.wait(0.05)
            end
        end
        Notify("Pulled "..count.." player(s)",3)

    elseif cmd=="rejoin" or cmd=="rj" then
        Notify("Rejoining…",2)
        task.delay(0.5,function()
            pcall(function()
                game:GetService("TeleportService"):Teleport(game.PlaceId,Player)
            end)
        end)

    elseif cmd=="invisible" or cmd=="invis" or cmd=="inv" then
        local en=parseToggle(args,_G._SolInvis or false)
        _G._SolInvis=en
        task.spawn(function()
            local ch=Player.Character
            if not ch then Notify("No character",2); return end
            for _,part in ipairs(ch:GetDescendants()) do
                if part:IsA("BasePart") and part.Name~="HumanoidRootPart" then
                    pcall(function() part.LocalTransparencyModifier=en and 1 or 0 end)
                end
                if part:IsA("Decal") or part:IsA("SpecialMesh") then
                    pcall(function() part.Transparency=en and 1 or 0 end)
                end
            end
            Notify("Invisible "..(en and "ON" or "OFF"),2)
        end)

    elseif cmd=="nametag" or cmd=="tag" or cmd=="nt" then
        _cmdNametag(args)

    elseif cmd=="terminate" or cmd=="term" or cmd=="exit" or cmd=="quit" then
        _cmdTerminate()

    else
        Notify("Unknown command: "..cmd.."  |  type /help",2)
    end
end


    -- ── Public API ───────────────────────────────────────────────────
    return { executeCommand = executeCommand }
end
