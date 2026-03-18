--[[
  Sol UI — ui_lib.lua
  Standalone UI component library.
  Load via:  local UI = loadstring(game:HttpGet(URL))()
  Requires a context table injected via the returned loader.
--]]

return function(ctx)
    -- ── Unpack context ──────────────────────────────────────────────
    local P            = ctx.P
    local ACCENT       = ctx.ACCENT          -- Color3 (initial value)
    local onAccent     = ctx.onAccent        -- fn(callback)
    local tween        = ctx.tween           -- fn(obj, props, dur, style, dir)
    local springTween  = ctx.springTween     -- fn(obj, prop, target, k, d)
    local registerSpin = ctx.registerSpin    -- fn(grad, speed)
    local Store        = ctx.Store           -- { set, get, watch }
    local UIS          = ctx.UIS
    local RunService   = ctx.RunService
    local Camera       = ctx.Camera
    local alive        = ctx.alive           -- fn() → bool

    -- ── Core factory ────────────────────────────────────────────────
    local UI = {}

    function UI.new(class, parent, props)
        local inst = Instance.new(class)
        if props then
            for k, v in pairs(props) do inst[k] = v end
        end
        if parent then inst.Parent = parent end
        return inst
    end

    function UI.corner(parent, r)
        return UI.new("UICorner", parent, { CornerRadius = UDim.new(0, r or 9) })
    end

    function UI.stroke(parent, color, thickness, transp)
        return UI.new("UIStroke", parent, {
            Color           = color or P.white,
            Thickness       = thickness or 1,
            Transparency    = transp or 0.76,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
    end

    function UI.gradient(parent, rotation, colorSeq, transSeq)
        local g = UI.new("UIGradient", parent, { Rotation = rotation or 0 })
        if colorSeq then g.Color        = colorSeq end
        if transSeq then g.Transparency = transSeq end
        return g
    end

    function UI.padding(parent, all)
        local v = type(all) == "number" and UDim.new(0, all) or UDim.new(0, 0)
        return UI.new("UIPadding", parent, {
            PaddingLeft   = (type(all) == "table" and UDim.new(0, all[1])) or v,
            PaddingRight  = (type(all) == "table" and UDim.new(0, all[2])) or v,
            PaddingTop    = (type(all) == "table" and UDim.new(0, all[3])) or v,
            PaddingBottom = (type(all) == "table" and UDim.new(0, all[4])) or v,
        })
    end

    function UI.label(parent, text, size, props)
        local defaults = {
            BackgroundTransparency = 1,
            Text                   = text,
            TextColor3             = P.textHi,
            Font                   = Enum.Font.GothamMedium,
            TextSize               = size or 10,
            ZIndex                 = 10,
            RichText               = true,
            TextXAlignment         = Enum.TextXAlignment.Center,
        }
        if props then for k, v in pairs(props) do defaults[k] = v end end
        return UI.new("TextLabel", parent, defaults)
    end

    -- Internal base button (no ripple yet — added after UI.ripple is defined)
    local function _baseButton(parent, text, zIndex, callback)
        local btn = UI.new("TextButton", parent, {
            BackgroundColor3       = P.btn,
            BackgroundTransparency = 0.80,
            Text                   = text,
            TextColor3             = P.textHi,
            Font                   = Enum.Font.GothamBold,
            TextSize               = 9,
            ZIndex                 = zIndex or 10,
            AutoButtonColor        = false,
        })
        UI.corner(btn, 10)
        local stroke = UI.stroke(btn, P.white, 1, 0.78)
        btn.MouseEnter:Connect(function()
            tween(btn,    { BackgroundTransparency = 0.52 }, 0.18, Enum.EasingStyle.Quint)
            tween(stroke, { Color = ACCENT, Transparency = 0.28 }, 0.18, Enum.EasingStyle.Quint)
        end)
        btn.MouseLeave:Connect(function()
            tween(btn,    { BackgroundTransparency = 0.80 }, 0.24, Enum.EasingStyle.Quint)
            tween(stroke, { Color = P.white, Transparency = 0.78 }, 0.24, Enum.EasingStyle.Quint)
        end)
        btn.MouseButton1Down:Connect(function()
            tween(btn, { BackgroundTransparency = 0.24, BackgroundColor3 = ACCENT }, 0.08, Enum.EasingStyle.Sine)
        end)
        btn.MouseButton1Up:Connect(function()
            tween(btn, { BackgroundTransparency = 0.52, BackgroundColor3 = P.btn }, 0.16, Enum.EasingStyle.Quint)
        end)
        if callback then btn.MouseButton1Click:Connect(callback) end
        return btn, stroke
    end

    function UI.sep(parent, yOffset, zIndex)
        return UI.new("Frame", parent, {
            Size                   = UDim2.new(1, -16, 0, 1),
            Position               = UDim2.new(0, 8, 0, yOffset),
            BackgroundColor3       = P.white,
            BackgroundTransparency = 0.82,
            BorderSizePixel        = 0,
            ZIndex                 = zIndex or 11,
        })
    end

    -- ── UI.ripple ───────────────────────────────────────────────────
    function UI.ripple(btn, color)
        color = color or Color3.fromRGB(255, 255, 255)
        btn.MouseButton1Down:Connect(function(x, y)
            local abs  = btn.AbsolutePosition
            local sz   = btn.AbsoluteSize
            local lx   = x - abs.X
            local ly   = y - abs.Y
            local maxR = math.sqrt(sz.X^2 + sz.Y^2) * 1.15
            local clip = UI.new("Frame", btn, {
                Size                   = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                ZIndex                 = btn.ZIndex + 2,
                ClipsDescendants       = true,
            })
            local ripple = UI.new("Frame", clip, {
                Size                   = UDim2.new(0, 0, 0, 0),
                Position               = UDim2.new(0, lx, 0, ly),
                AnchorPoint            = Vector2.new(0.5, 0.5),
                BackgroundColor3       = color,
                BackgroundTransparency = 0.62,
                ZIndex                 = btn.ZIndex + 3,
            })
            UI.corner(ripple, 9999)
            tween(ripple, {
                Size                   = UDim2.new(0, maxR * 2, 0, maxR * 2),
                BackgroundTransparency = 0.86,
            }, 0.55, Enum.EasingStyle.Quint)
            task.delay(0.38, function()
                if ripple.Parent then
                    tween(ripple, { BackgroundTransparency = 1 }, 0.28, Enum.EasingStyle.Sine)
                end
            end)
            task.delay(0.68, function()
                if clip.Parent then clip:Destroy() end
            end)
        end)
    end

    -- ── UI.tooltip ──────────────────────────────────────────────────
    function UI.tooltip(element, text, yOffset)
        yOffset = yOffset or -28
        local tipHolder, tipBody
        element.MouseEnter:Connect(function()
            if tipHolder then return end
            local tipW = math.clamp(math.floor(#text * 6.5) + 22, 50, 220)
            tipHolder = UI.new("Frame", element, {
                Size                   = UDim2.new(0, tipW, 0, 22),
                Position               = UDim2.new(0.5, 0, 0, yOffset),
                AnchorPoint            = Vector2.new(0.5, 1),
                BackgroundTransparency = 1,
                ZIndex                 = 999,
            })
            tipBody = UI.new("Frame", tipHolder, {
                Size                   = UDim2.new(1, 0, 1, 0),
                BackgroundColor3       = Color3.fromRGB(18, 20, 32),
                BackgroundTransparency = 0.06,
                ZIndex                 = 999,
            })
            UI.corner(tipBody, 7)
            UI.stroke(tipBody, P.white, 1, 0.80)
            UI.new("TextLabel", tipBody, {
                Size                   = UDim2.new(1, -6, 1, 0),
                Position               = UDim2.new(0, 3, 0, 0),
                BackgroundTransparency = 1,
                Text                   = text,
                TextColor3             = P.textHi,
                Font                   = Enum.Font.GothamBold,
                TextSize               = 10,
                ZIndex                 = 1000,
                RichText               = true,
            })
            tipHolder.Position = UDim2.new(0.5, 0, 0, yOffset + 6)
            tipBody.BackgroundTransparency = 1
            tween(tipHolder, { Position = UDim2.new(0.5, 0, 0, yOffset) }, 0.18, Enum.EasingStyle.Quint)
            tween(tipBody, { BackgroundTransparency = 0.06 }, 0.16, Enum.EasingStyle.Sine)
        end)
        element.MouseLeave:Connect(function()
            if not tipHolder then return end
            local th = tipHolder; tipHolder = nil; tipBody = nil
            tween(th, { Position = UDim2.new(0.5, 0, 0, yOffset + 6) }, 0.15, Enum.EasingStyle.Sine)
            task.delay(0.16, function() if th.Parent then th:Destroy() end end)
        end)
    end

    -- ── UI.badge ────────────────────────────────────────────────────
    function UI.badge(parent, text, zIndex)
        local badgeFrame = UI.new("Frame", parent, {
            Size                   = UDim2.new(0, 32, 0, 18),
            BackgroundColor3       = ACCENT,
            BackgroundTransparency = 0.06,
            ZIndex                 = zIndex or 12,
        })
        UI.corner(badgeFrame, 9)
        onAccent(function(c) if badgeFrame.Parent then badgeFrame.BackgroundColor3 = c end end)
        local badgeLbl = UI.new("TextLabel", badgeFrame, {
            Size                   = UDim2.new(1, -8, 1, 0),
            Position               = UDim2.new(0, 4, 0, 0),
            BackgroundTransparency = 1,
            Text                   = tostring(text),
            TextColor3             = P.white,
            Font                   = Enum.Font.GothamBold,
            TextSize               = 10,
            ZIndex                 = (zIndex or 12) + 1,
        })
        function badgeFrame:SetText(t)
            badgeLbl.Text = tostring(t)
            tween(badgeFrame, { BackgroundTransparency = 0 }, 0.08, Enum.EasingStyle.Sine)
            task.delay(0.10, function()
                if badgeFrame.Parent then
                    tween(badgeFrame, { BackgroundTransparency = 0.08 }, 0.18, Enum.EasingStyle.Sine)
                end
            end)
        end
        function badgeFrame:SetColor(c)
            badgeFrame.BackgroundColor3 = c
        end
        return badgeFrame
    end

    -- ── UI.progressRing ─────────────────────────────────────────────
    function UI.progressRing(parent, size, thickness, zIndex)
        thickness = thickness or 4
        zIndex    = zIndex or 12
        size      = size or 32
        local holder = UI.new("Frame", parent, {
            Size                   = UDim2.new(0, size, 0, size),
            BackgroundTransparency = 1,
            ZIndex                 = zIndex,
        })
        local trackBg = UI.new("Frame", holder, {
            Size                   = UDim2.new(1, 0, 1, 0),
            BackgroundColor3       = Color3.fromRGB(24, 28, 48),
            BackgroundTransparency = 0.30,
            ZIndex                 = zIndex,
        })
        UI.corner(trackBg, size / 2)
        UI.new("UIStroke", trackBg, {
            Color           = Color3.fromRGB(40, 44, 64),
            Thickness       = thickness,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        local arc = UI.new("Frame", holder, {
            Size                   = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            ZIndex                 = zIndex + 1,
        })
        UI.new("UIStroke", arc, {
            Color           = ACCENT,
            Thickness       = thickness,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        UI.corner(arc, size / 2)
        onAccent(function(c)
            local s = arc:FindFirstChildWhichIsA("UIStroke")
            if s then s.Color = c end
        end)
        local ring = { _progress = 0, holder = holder }
        function ring:SetProgress(p)
            p = math.clamp(p, 0, 1)
            ring._progress = p
            tween(arc, { Rotation = p * 360 }, 0.45, Enum.EasingStyle.Quint)
        end
        function ring:SetColor(c)
            local s = arc:FindFirstChildWhichIsA("UIStroke")
            if s then s.Color = c end
        end
        function ring:SetPosition(pos) holder.Position = pos end
        function ring:SetAnchor(ap)   holder.AnchorPoint = ap end
        return ring
    end

    -- ── UI.progressBar ──────────────────────────────────────────────
    function UI.progressBar(parent, h, zIndex)
        h      = h or 4
        zIndex = zIndex or 12
        local track = UI.new("Frame", parent, {
            Size                   = UDim2.new(1, 0, 0, h),
            BackgroundColor3       = Color3.fromRGB(18, 22, 40),
            BackgroundTransparency = 0.24,
            ZIndex                 = zIndex,
            ClipsDescendants       = true,
        })
        UI.corner(track, math.ceil(h / 2))
        local fill = UI.new("Frame", track, {
            Size             = UDim2.new(0, 0, 1, 0),
            BackgroundColor3 = ACCENT,
            BorderSizePixel  = 0,
            ZIndex           = zIndex + 1,
        })
        UI.corner(fill, math.ceil(h / 2))
        onAccent(function(c) if fill.Parent then fill.BackgroundColor3 = c end end)
        local glow = UI.new("Frame", fill, {
            Size                   = UDim2.new(0, h * 4, 0, h * 2),
            Position               = UDim2.new(1, -h, 0.5, 0),
            AnchorPoint            = Vector2.new(0.5, 0.5),
            BackgroundColor3       = ACCENT,
            BackgroundTransparency = 0.50,
            ZIndex                 = zIndex + 2,
        })
        UI.corner(glow, h * 2)
        onAccent(function(c) if glow.Parent then glow.BackgroundColor3 = c end end)
        local bar = { _v = 0, holder = track }
        function bar:Set(v, instant)
            v = math.clamp(v, 0, 1); bar._v = v
            tween(fill, { Size = UDim2.new(v, 0, 1, 0) }, instant and 0 or 0.35, Enum.EasingStyle.Quint)
            glow.Visible = v > 0.02 and v < 0.99
        end
        function bar:SetColor(c)
            if fill.Parent then fill.BackgroundColor3 = c end
            if glow.Parent then glow.BackgroundColor3 = c end
        end
        function bar:Pulse()
            tween(fill, { BackgroundTransparency = 0.40 }, 0.08, Enum.EasingStyle.Sine)
            task.delay(0.09, function()
                if fill.Parent then tween(fill, { BackgroundTransparency = 0 }, 0.20, Enum.EasingStyle.Sine) end
            end)
        end
        function bar:Destroy()
            if track.Parent then track:Destroy() end
        end
        return bar
    end

    -- ── UI.iconButton ───────────────────────────────────────────────
    function UI.iconButton(parent, icon, size, zIndex, callback)
        size   = size or 32
        zIndex = zIndex or 12
        local holder = UI.new("Frame", parent, {
            Size                   = UDim2.new(0, size, 0, size),
            BackgroundColor3       = P.panel,
            BackgroundTransparency = 0.36,
            ZIndex                 = zIndex,
        })
        UI.corner(holder, size / 2)
        UI.stroke(holder, P.white, 1, 0.76)
        local glow = UI.new("Frame", holder, {
            Size                   = UDim2.new(1, 14, 1, 14),
            Position               = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint            = Vector2.new(0.5, 0.5),
            BackgroundColor3       = ACCENT,
            BackgroundTransparency = 1,
            ZIndex                 = zIndex - 1,
        })
        UI.corner(glow, size / 2 + 7)
        onAccent(function(c) if glow.Parent then glow.BackgroundColor3 = c end end)
        local btn = UI.new("TextButton", holder, {
            Size                   = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text                   = icon,
            TextColor3             = P.textHi,
            Font                   = Enum.Font.GothamBold,
            TextSize               = math.floor(size * 0.36),
            ZIndex                 = zIndex + 1,
            AutoButtonColor        = false,
        })
        UI.ripple(btn, ACCENT)
        btn.MouseEnter:Connect(function()
            tween(holder, { BackgroundTransparency = 0.18 }, 0.14, Enum.EasingStyle.Sine)
            tween(glow,   { BackgroundTransparency = 0.72 }, 0.14, Enum.EasingStyle.Sine)
            tween(holder, { Size = UDim2.new(0, size+3, 0, size+3) }, 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        end)
        btn.MouseLeave:Connect(function()
            tween(holder, { BackgroundTransparency = 0.42 }, 0.18, Enum.EasingStyle.Sine)
            tween(glow,   { BackgroundTransparency = 1    }, 0.18, Enum.EasingStyle.Sine)
            tween(holder, { Size = UDim2.new(0, size, 0, size) }, 0.18, Enum.EasingStyle.Sine)
        end)
        btn.MouseButton1Down:Connect(function()
            tween(holder, { Size = UDim2.new(0, size-3, 0, size-3) }, 0.08, Enum.EasingStyle.Sine)
            tween(glow,   { BackgroundTransparency = 0.50 }, 0.08, Enum.EasingStyle.Sine)
        end)
        btn.MouseButton1Up:Connect(function()
            tween(holder, { Size = UDim2.new(0, size, 0, size) }, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            tween(glow,   { BackgroundTransparency = 1 }, 0.18, Enum.EasingStyle.Sine)
        end)
        if callback then btn.MouseButton1Click:Connect(callback) end
        return { holder = holder, btn = btn }
    end

    -- ── UI.shimmer ──────────────────────────────────────────────────
    function UI.shimmer(frame, speed)
        speed = speed or 1.4
        local shim = UI.new("Frame", frame, {
            Size                   = UDim2.new(0.5, 0, 1, 0),
            Position               = UDim2.new(-0.5, 0, 0, 0),
            BackgroundColor3       = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.88,
            ZIndex                 = (frame.ZIndex or 10) + 2,
        })
        UI.gradient(shim, 90, nil, NumberSequence.new({
            NumberSequenceKeypoint.new(0,   1),
            NumberSequenceKeypoint.new(0.4, 0.72),
            NumberSequenceKeypoint.new(0.6, 0.72),
            NumberSequenceKeypoint.new(1,   1),
        }))
        local running = true
        task.spawn(function()
            while running and shim.Parent do
                shim.Position = UDim2.new(-0.5, 0, 0, 0)
                tween(shim, { Position = UDim2.new(1, 0, 0, 0) }, speed, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
                task.wait(speed + 0.3)
            end
        end)
        return function()
            running = false
            if shim.Parent then shim:Destroy() end
        end
    end

    -- ── UI.divider ──────────────────────────────────────────────────
    function UI.divider(parent, text, zIndex)
        zIndex = zIndex or 11
        local h = text and text ~= "" and 18 or 10
        local holder = UI.new("Frame", parent, {
            Size                   = UDim2.new(1, 0, 0, h),
            BackgroundTransparency = 1,
            ZIndex                 = zIndex,
        })
        if text and text ~= "" then
            UI.new("Frame", holder, {
                Size = UDim2.new(0.38, -4, 0, 1), Position = UDim2.new(0, 6, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = P.white,
                BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = zIndex,
            })
            UI.new("TextLabel", holder, {
                Size = UDim2.new(0.24, 0, 1, 0), Position = UDim2.new(0.38, 0, 0, 0),
                BackgroundTransparency = 1, Text = text, TextColor3 = P.textLo,
                Font = Enum.Font.GothamMedium, TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Center, ZIndex = zIndex + 1,
            })
            UI.new("Frame", holder, {
                Size = UDim2.new(0.38, -4, 0, 1), Position = UDim2.new(0.62, 4, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = P.white,
                BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = zIndex,
            })
        else
            UI.new("Frame", holder, {
                Size = UDim2.new(1, -12, 0, 1), Position = UDim2.new(0, 6, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = P.white,
                BackgroundTransparency = 0.85, BorderSizePixel = 0, ZIndex = zIndex,
            })
        end
        return holder
    end

    -- ── UI.searchInput ──────────────────────────────────────────────
    function UI.searchInput(parent, placeholder, onSearch, zIndex)
        zIndex = zIndex or 10
        local holder = UI.new("Frame", parent, {
            Size                   = UDim2.new(1, 0, 0, 32),
            BackgroundColor3       = Color3.fromRGB(13, 16, 30),
            BackgroundTransparency = 0.18,
            ZIndex                 = zIndex,
        })
        UI.corner(holder, 10)
        local stroke = UI.stroke(holder, P.white, 1, 0.78)
        UI.new("TextLabel", holder, {
            Size = UDim2.new(0, 22, 1, 0), BackgroundTransparency = 1,
            Text = "", TextSize = 9, ZIndex = zIndex + 1,
        })
        local ib = UI.new("TextBox", holder, {
            Size = UDim2.new(1, -48, 1, 0), Position = UDim2.new(0, 22, 0, 0),
            BackgroundTransparency = 1, TextColor3 = P.textHi,
            PlaceholderText = placeholder or "Search…", PlaceholderColor3 = P.textLo,
            Font = Enum.Font.GothamMedium, TextSize = 9, ZIndex = zIndex + 1,
            ClearTextOnFocus = false,
        })
        local clearBtn = UI.new("TextButton", holder, {
            Size = UDim2.new(0, 22, 1, 0), Position = UDim2.new(1, -24, 0, 0),
            BackgroundTransparency = 1, Text = "×", TextColor3 = P.textLo,
            Font = Enum.Font.GothamBold, TextSize = 9, ZIndex = zIndex + 2,
            AutoButtonColor = false, Visible = false,
        })
        ib.Focused:Connect(function()
            tween(stroke, { Color = ACCENT, Transparency = 0.32 }, 0.18)
            tween(holder, { BackgroundTransparency = 0.06 }, 0.18)
        end)
        ib.FocusLost:Connect(function()
            tween(stroke, { Color = P.white, Transparency = 0.80 }, 0.18)
            tween(holder, { BackgroundTransparency = 0.22 }, 0.18)
        end)
        ib:GetPropertyChangedSignal("Text"):Connect(function()
            local t = ib.Text
            clearBtn.Visible = #t > 0
            if onSearch then onSearch(t) end
        end)
        clearBtn.MouseButton1Click:Connect(function()
            ib.Text = ""; clearBtn.Visible = false
            if onSearch then onSearch("") end
        end)
        onAccent(function(c) if stroke.Parent then stroke.Color = c end end)
        return { frame = holder, input = ib,
            SetValue = function(v) ib.Text = tostring(v or "") end,
            Clear    = function() ib.Text = "" end }
    end

    -- ── UI.stagger ──────────────────────────────────────────────────
    function UI.stagger(frames, props, dur, delay, style)
        dur = dur or 0.28; delay = delay or 0.055; style = style or Enum.EasingStyle.Quint
        for i, f in ipairs(frames) do
            task.delay((i - 1) * delay, function()
                if f and f.Parent then tween(f, props, dur, style, Enum.EasingDirection.Out) end
            end)
        end
    end

    -- ── UI.contextMenu ──────────────────────────────────────────────
    function UI.contextMenu(parentSg, items)
        local ITEM_H = 37; local MENU_W = 174; local PAD = 8
        local overlay = UI.new("Frame", parentSg, {
            Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1,
            ZIndex = 200, Visible = false,
        })
        local overlayBtn = UI.new("TextButton", overlay, {
            Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1,
            Text = "", ZIndex = 200, AutoButtonColor = false,
        })
        local totalH = #items * ITEM_H + PAD * 2
        local menu = UI.new("Frame", parentSg, {
            Size = UDim2.new(0, MENU_W, 0, totalH),
            BackgroundColor3 = Color3.fromRGB(10, 13, 24),
            BackgroundTransparency = 0.02, ZIndex = 201,
            Visible = false, ClipsDescendants = true,
        })
        UI.corner(menu, 12)
        local menuStroke = UI.stroke(menu, ACCENT, 1, 0.48)
        onAccent(function(c) if menuStroke and menuStroke.Parent then menuStroke.Color = c end end)
        local menuShadow = UI.new("Frame", menu, {
            Size = UDim2.new(1,24,1,24), Position = UDim2.new(0.5,0,0.5,5),
            AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = Color3.new(0,0,0),
            BackgroundTransparency = 0.58, ZIndex = 199,
        })
        UI.corner(menuShadow, 15)

        local ctx
        for i, item in ipairs(items) do
            local yOff = PAD + (i-1) * ITEM_H
            local row = UI.new("TextButton", menu, {
                Size = UDim2.new(1,0,0,ITEM_H), Position = UDim2.new(0,0,0,yOff),
                BackgroundColor3 = ACCENT, BackgroundTransparency = 1,
                Text = "", ZIndex = 202, AutoButtonColor = false,
            })
            local iconW = item.icon and 28 or 0
            if item.icon then
                UI.new("TextLabel", row, {
                    Size = UDim2.new(0,iconW,1,0), BackgroundTransparency = 1,
                    Text = item.icon, TextSize = 10, ZIndex = 203,
                })
            end
            local lbl = UI.new("TextLabel", row, {
                Size = UDim2.new(1,-(iconW+10),1,0), Position = UDim2.new(0,iconW+8,0,0),
                BackgroundTransparency = 1, Text = item.label or "",
                TextColor3 = P.textHi, Font = Enum.Font.GothamMedium, TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 203,
            })
            if i < #items then
                UI.new("Frame", menu, {
                    Size = UDim2.new(1,-14,0,1), Position = UDim2.new(0,7,0,yOff+ITEM_H),
                    BackgroundColor3 = P.white, BackgroundTransparency = 0.90, ZIndex = 202,
                })
            end
            row.MouseEnter:Connect(function()
                tween(row, { BackgroundTransparency = 0.80 }, 0.09, Enum.EasingStyle.Sine)
                tween(lbl, { TextColor3 = P.white }, 0.09, Enum.EasingStyle.Sine)
            end)
            row.MouseLeave:Connect(function()
                tween(row, { BackgroundTransparency = 1 }, 0.13, Enum.EasingStyle.Sine)
                tween(lbl, { TextColor3 = P.textHi }, 0.13, Enum.EasingStyle.Sine)
            end)
            row.MouseButton1Click:Connect(function()
                ctx.Hide()
                if item.callback then task.spawn(function() pcall(item.callback) end) end
            end)
        end

        local visible = false
        local function show(x, y)
            local vp = Camera.ViewportSize
            visible = true
            menu.Position = UDim2.new(0, math.min(x, vp.X-MENU_W-4), 0, math.min(y, vp.Y-totalH-4))
            menu.Size     = UDim2.new(0, MENU_W, 0, 0)
            menu.Visible  = true; overlay.Visible = true
            springTween(menu, "Size", UDim2.new(0, MENU_W, 0, totalH), 280, 22)
        end
        local function hide()
            if not visible then return end
            visible = false; overlay.Visible = false
            tween(menu, { Size = UDim2.new(0, MENU_W, 0, 0) }, 0.14, Enum.EasingStyle.Quint)
            task.delay(0.16, function()
                if not visible and menu.Parent then menu.Visible = false end
            end)
        end
        overlayBtn.MouseButton1Click:Connect(hide)
        ctx = {
            Show = show, Hide = hide,
            Destroy = function()
                hide()
                task.delay(0.20, function()
                    pcall(function() if overlay.Parent then overlay:Destroy() end end)
                    pcall(function() if menu.Parent    then menu:Destroy()    end end)
                end)
            end,
        }
        return ctx
    end

    -- ── UI.accentPulse ──────────────────────────────────────────────
    function UI.accentPulse(frame, dur)
        if not frame or not frame.Parent then return end
        dur = dur or 0.6
        local orig = frame.BackgroundColor3; local origTr = frame.BackgroundTransparency
        tween(frame, { BackgroundColor3 = ACCENT, BackgroundTransparency = 0.15 }, dur*0.2, Enum.EasingStyle.Sine)
        task.delay(dur*0.2, function()
            if frame.Parent then
                tween(frame, { BackgroundColor3 = orig, BackgroundTransparency = origTr }, dur*0.8, Enum.EasingStyle.Quint)
            end
        end)
    end

    -- ── UI.spinner ──────────────────────────────────────────────────
    function UI.spinner(parent, size, zIndex)
        size = size or 24; zIndex = zIndex or 12
        local holder = UI.new("Frame", parent, {
            Size = UDim2.new(0,size,0,size), BackgroundTransparency = 1, ZIndex = zIndex,
        })
        local ring = UI.new("Frame", holder, {
            Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.fromRGB(30,34,52),
            BackgroundTransparency = 0.40, ZIndex = zIndex,
        })
        UI.corner(ring, size/2)
        UI.new("UIStroke", ring, {
            Color = Color3.fromRGB(44,50,72),
            Thickness = math.max(2, math.floor(size*0.14)),
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        local arc = UI.new("Frame", holder, {
            Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, ZIndex = zIndex+1,
        })
        UI.corner(arc, size/2)
        local arcStroke = UI.new("UIStroke", arc, {
            Color = ACCENT, Thickness = math.max(2, math.floor(size*0.14)),
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        onAccent(function(c) if arcStroke.Parent then arcStroke.Color = c end end)
        local spinGr = UI.gradient(arc, 0, ColorSequence.new({
            ColorSequenceKeypoint.new(0, ACCENT),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(10,12,22)),
        }))
        registerSpin(spinGr, 280)
        return holder
    end

    -- ── UI.button (with ripple + optional tooltip) ──────────────────
    function UI.button(parent, text, zIndex, callback, tooltipText)
        local btn, stroke = _baseButton(parent, text, zIndex, callback)
        UI.ripple(btn, ACCENT)
        if tooltipText then UI.tooltip(btn, tooltipText) end
        return btn, stroke
    end

    -- ── UI.glassPanel ───────────────────────────────────────────────
    function UI.glassPanel(parent, size, pos, zBase)
        zBase = zBase or 5
        local holder = UI.new("Frame", parent, {
            Size = size, Position = pos, BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5,0.5), ZIndex = zBase, ClipsDescendants = false,
        })
        local shadow = UI.new("Frame", holder, {
            Size = UDim2.new(1,10,1,10), Position = UDim2.new(0.5,0,0.5,0),
            AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = ACCENT,
            BackgroundTransparency = 0.90, ZIndex = zBase-1,
        })
        UI.corner(shadow, 20)
        onAccent(function(c) if shadow.Parent then shadow.BackgroundColor3 = c end end)
        local spinFrame = UI.new("Frame", holder, {
            Size = UDim2.new(1,6,1,6), Position = UDim2.new(0.5,0,0.5,0),
            AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = P.white, ZIndex = zBase,
        })
        UI.corner(spinFrame, 18)
        local spinGrad = UI.gradient(spinFrame, 0, ColorSequence.new({
            ColorSequenceKeypoint.new(0,    ACCENT),
            ColorSequenceKeypoint.new(0.45, Color3.fromRGB(10,12,22)),
            ColorSequenceKeypoint.new(1,    ACCENT),
        }))
        onAccent(function(c)
            if not spinGrad.Parent then return end
            spinGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0,    c),
                ColorSequenceKeypoint.new(0.45, Color3.fromRGB(10,12,22)),
                ColorSequenceKeypoint.new(1,    c),
            })
        end)
        registerSpin(spinGrad, 72)
        local body = UI.new("Frame", holder, {
            Name = "Body", Size = UDim2.new(1,0,1,0),
            Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5),
            BackgroundColor3 = P.panel, BackgroundTransparency = 0.28,
            ZIndex = zBase+1, Active = true,
        })
        UI.corner(body, 18)
        UI.stroke(body, P.white, 1, 0.76)
        local gloss = UI.new("Frame", body, {
            Size = UDim2.new(1,-4,0.26,0), Position = UDim2.new(0,2,0,2),
            BackgroundColor3 = P.white, BackgroundTransparency = 0.91,
            ZIndex = zBase+2, ClipsDescendants = true,
        })
        UI.corner(gloss, 17)
        UI.gradient(gloss, 90, nil, NumberSequence.new({
            NumberSequenceKeypoint.new(0,   0),
            NumberSequenceKeypoint.new(0.6, 0.5),
            NumberSequenceKeypoint.new(1,   1),
        }))
        return { holder=holder, body=body, spinGrad=spinGrad, shadow=shadow, spinFrame=spinFrame }
    end

    -- ── UI.draggable ────────────────────────────────────────────────
    local function _makeDraggable(handle, target)
        local dragging = false
        local startMX, startMY, startOffX, startOffY = 0, 0, 0, 0
        local scaleX, scaleY = 0.5, 0.5
        local _moveConn = nil
        local function stopDrag()
            dragging = false
            if _moveConn then _moveConn:Disconnect(); _moveConn = nil end
            pcall(function()
                local p = target.Position
                Store.set("drag_pos:"..tostring(target), {
                    xs=p.X.Scale, xo=p.X.Offset, ys=p.Y.Scale, yo=p.Y.Offset })
            end)
        end
        handle.InputBegan:Connect(function(i)
            if i.UserInputType ~= Enum.UserInputType.MouseButton1
            and i.UserInputType ~= Enum.UserInputType.Touch then return end
            dragging = true
            pcall(function() i.Handled = true end)
            local mp = UIS:GetMouseLocation()
            startMX = mp.X; startMY = mp.Y
            local p = target.Position
            startOffX = p.X.Offset; startOffY = p.Y.Offset
            scaleX = p.X.Scale;     scaleY = p.Y.Scale
            if _moveConn then _moveConn:Disconnect() end
            _moveConn = RunService.Heartbeat:Connect(function()
                if not alive() then stopDrag(); return end
                if not dragging then stopDrag(); return end
                local mp2 = UIS:GetMouseLocation()
                target.Position = UDim2.new(
                    scaleX, startOffX + (mp2.X - startMX),
                    scaleY, startOffY + (mp2.Y - startMY))
            end)
        end)
        UIS.InputEnded:Connect(function(i)
            if not alive() then return end
            if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then
                if dragging then stopDrag() end
            end
        end)
    end

    function UI.draggable(element) _makeDraggable(element, element) end
    UI._makeDraggable = _makeDraggable  -- expose for window system

    return UI
end
