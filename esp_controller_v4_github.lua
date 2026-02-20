--[[
    ESP Controller v4.0 — Fluent UI
    https://github.com/YOUR_NAME/esp-controller

    Features:
      • Skeleton ESP
      • Arrow ESP        (RGB, прозрачность, заливка, размеры)
      • China Hat        (конус на голове, RGB, прозрачность)
      • FOV Circle       (радиус 10-360, кнопка сброс, RGB)
      • Radar            (X/Y позиция, масштаб, полный RGB для всего)
      • Настройки        (ресайз меню, акцент цвет UI)

    Mobile + PC optimized
    Requires: HttpGet (Skeleton + HealthBarLerp)
--]]

--[[
    ESP Controller — Fluent UI v3.0
    Features: Skeleton, Arrow, China Hat, FOV, Radar, full color controls
    PC + Mobile optimized
--]]

-- ════════════════════════════════════════════════════════════════════
--  FLUENT UI CORE
-- ════════════════════════════════════════════════════════════════════
local Fluent = {
    Theme = {
        Main        = Color3.fromRGB(15, 15, 15),
        Secondary   = Color3.fromRGB(25, 25, 25),
        Hover       = Color3.fromRGB(35, 35, 35),
        Active      = Color3.fromRGB(20, 20, 20),
        Stroke      = Color3.fromRGB(60, 60, 60),
        Text        = Color3.fromRGB(230, 230, 230),
        Accent      = Color3.fromRGB(80, 150, 80),
        Placeholder = Color3.fromRGB(120, 120, 120),
    }
}

local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui          = game:GetService("CoreGui")
local TextService      = game:GetService("TextService")

local function tween(obj, props, dur, style, dir)
    local t = TweenService:Create(obj,
        TweenInfo.new(dur or 0.2, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    t:Play(); return t
end

-- function to update all UI accent colors
local AccentTargets = {}
local function SetAccentColor(c3)
    Fluent.Theme.Accent = c3
    for _, obj in pairs(AccentTargets) do
        pcall(function()
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                obj.TextColor3 = c3
            elseif obj:IsA("Frame") or obj:IsA("UIStroke") then
                obj.BackgroundColor3 = c3
            end
        end)
    end
end

-- ── Notifications ────────────────────────────────────────────────────
do
    local ng = Instance.new("ScreenGui")
    ng.Name="Fluent_N"; ng.DisplayOrder=100; ng.ResetOnSpawn=false; ng.Parent=CoreGui
    local nl = Instance.new("Frame", ng)
    nl.Size=UDim2.new(0,300,1,-20); nl.Position=UDim2.new(1,-310,0,10)
    nl.BackgroundTransparency=1
    local ll = Instance.new("UIListLayout", nl)
    ll.VerticalAlignment=Enum.VerticalAlignment.Bottom; ll.Padding=UDim.new(0,8)

    function Fluent:Notify(cfg)
        local frame=Instance.new("Frame",nl)
        frame.Size=UDim2.new(1,0,0,0); frame.BackgroundColor3=self.Theme.Main
        frame.ClipsDescendants=true
        Instance.new("UICorner",frame).CornerRadius=UDim.new(0,6)
        Instance.new("UIStroke",frame).Color=self.Theme.Stroke
        local tl=Instance.new("TextLabel",frame)
        tl.Size=UDim2.new(1,-20,0,20); tl.Position=UDim2.new(0,10,0,8)
        tl.BackgroundTransparency=1; tl.Text=cfg.Title or ""
        tl.TextColor3=self.Theme.Accent; tl.TextSize=14
        tl.Font=Enum.Font.GothamBold; tl.TextXAlignment=Enum.TextXAlignment.Left
        local cl=Instance.new("TextLabel",frame)
        cl.Size=UDim2.new(1,-20,0,0); cl.Position=UDim2.new(0,10,0,28)
        cl.BackgroundTransparency=1; cl.Text=cfg.Content or ""
        cl.TextColor3=self.Theme.Text; cl.TextSize=13; cl.Font=Enum.Font.Gotham
        cl.TextWrapped=true; cl.TextXAlignment=Enum.TextXAlignment.Left
        cl.TextYAlignment=Enum.TextYAlignment.Top
        local th=TextService:GetTextSize(cfg.Content or "",13,Enum.Font.Gotham,Vector2.new(280,9999)).Y
        cl.Size=UDim2.new(1,-20,0,th)
        tween(frame,{Size=UDim2.new(1,0,0,th+40)},0.3)
        task.delay(cfg.Duration or 5,function()
            tween(frame,{Size=UDim2.new(1,0,0,0),BackgroundTransparency=1},0.3).Completed:Connect(function()
                frame:Destroy()
            end)
        end)
    end
end

-- ── CreateWindow ──────────────────────────────────────────────────────
function Fluent:CreateWindow(cfg)
    cfg=cfg or {}
    local size=cfg.Size or UDim2.new(0,560,0,450)
    local win={CurrentTab=nil,Minimized=false}

    local sg=Instance.new("ScreenGui")
    sg.Name="Fluent_v3"; sg.ResetOnSpawn=false; sg.Parent=CoreGui

    local mf=Instance.new("Frame",sg)
    mf.Size=size
    mf.Position=UDim2.new(0.5,-size.X.Offset/2,0.5,-size.Y.Offset/2)
    mf.BackgroundColor3=self.Theme.Main; mf.BorderSizePixel=0; mf.ClipsDescendants=true
    Instance.new("UICorner",mf).CornerRadius=UDim.new(0,8)
    Instance.new("UIStroke",mf).Color=self.Theme.Stroke
    win.Frame=mf

    local tl2=Instance.new("TextLabel",mf)
    tl2.Size=UDim2.new(1,-80,0,35); tl2.Position=UDim2.new(0,12,0,0)
    tl2.BackgroundTransparency=1; tl2.Text=cfg.Title or "Fluent UI"
    tl2.TextColor3=self.Theme.Text; tl2.Font=Enum.Font.GothamBold
    tl2.TextSize=14; tl2.TextXAlignment=Enum.TextXAlignment.Left

    local ctrl=Instance.new("Frame",mf)
    ctrl.Size=UDim2.new(0,60,0,35); ctrl.Position=UDim2.new(1,-65,0,0)
    ctrl.BackgroundTransparency=1

    local function mkBtn(txt,x,cb)
        local b=Instance.new("TextButton",ctrl)
        b.Size=UDim2.new(0,25,0,25); b.Position=UDim2.new(0,x,0.5,-12.5)
        b.BackgroundColor3=self.Theme.Secondary; b.Text=txt
        b.TextColor3=self.Theme.Text; b.Font=Enum.Font.GothamBold
        b.TextSize=14; b.AutoButtonColor=false
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,4)
        b.MouseButton1Click:Connect(cb); return b
    end
    mkBtn("×",30,function()
        tween(mf,{Size=UDim2.new(0,size.X.Offset,0,0),
            Position=mf.Position+UDim2.new(0,0,0,mf.Size.Y.Offset/2)},0.3,
            Enum.EasingStyle.Back,Enum.EasingDirection.In).Completed:Connect(function() sg:Destroy() end)
    end)
    mkBtn("-",0,function()
        win.Minimized=not win.Minimized
        tween(mf,{Size=win.Minimized and UDim2.new(0,mf.Size.X.Offset,0,35) or
            UDim2.new(0,mf.Size.X.Offset,0,win._fullH or size.Y.Offset)},0.3)
    end)

    -- Drag (mouse + touch)
    local dActive,dStart,dStartPos=false,nil,nil
    mf.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or
           i.UserInputType==Enum.UserInputType.Touch then
            dActive=true; dStart=i.Position; dStartPos=mf.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if not dActive then return end
        if i.UserInputType==Enum.UserInputType.MouseMovement or
           i.UserInputType==Enum.UserInputType.Touch then
            local d=i.Position-dStart
            mf.Position=UDim2.new(dStartPos.X.Scale,dStartPos.X.Offset+d.X,
                                   dStartPos.Y.Scale,dStartPos.Y.Offset+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or
           i.UserInputType==Enum.UserInputType.Touch then dActive=false end
    end)

    local sb=Instance.new("Frame",mf)
    sb.Size=UDim2.new(0,145,1,-35); sb.Position=UDim2.new(0,0,0,35)
    sb.BackgroundColor3=self.Theme.Secondary; sb.BorderSizePixel=0
    local sbl=Instance.new("UIListLayout",sb); sbl.Padding=UDim.new(0,5)
    local sbp=Instance.new("UIPadding",sb); sbp.PaddingTop=UDim.new(0,6)
    sbp.PaddingLeft=UDim.new(0,5); sbp.PaddingRight=UDim.new(0,5)

    local cont=Instance.new("Frame",mf)
    cont.Size=UDim2.new(1,-155,1,-45); cont.Position=UDim2.new(0,150,0,40)
    cont.BackgroundTransparency=1

    -- resize API
    function win:SetSize(w, h)
        win._fullH=h
        tween(mf,{Size=UDim2.new(0,w,0,h)},0.25)
    end

    function win:CreateTab(name)
        local tab={}
        local page=Instance.new("ScrollingFrame",cont)
        page.Size=UDim2.new(1,0,1,0); page.BackgroundTransparency=1
        page.Visible=false; page.ScrollBarThickness=0
        page.AutomaticCanvasSize=Enum.AutomaticSize.Y; page.CanvasSize=UDim2.new(0,0,0,0)
        local pl=Instance.new("UIListLayout",page); pl.Padding=UDim.new(0,8)
        local pp=Instance.new("UIPadding",page)
        pp.PaddingTop=UDim.new(0,4); pp.PaddingLeft=UDim.new(0,4); pp.PaddingRight=UDim.new(0,6)

        local tbtn=Instance.new("TextButton",sb)
        tbtn.Size=UDim2.new(1,0,0,30); tbtn.BackgroundColor3=Fluent.Theme.Secondary
        tbtn.BackgroundTransparency=1; tbtn.Text=name
        tbtn.TextColor3=Fluent.Theme.Placeholder; tbtn.Font=Enum.Font.Gotham
        tbtn.TextSize=12; tbtn.AutoButtonColor=false
        Instance.new("UICorner",tbtn).CornerRadius=UDim.new(0,6)

        local function select()
            if win.CurrentTab then
                win.CurrentTab.page.Visible=false
                tween(win.CurrentTab.btn,{BackgroundTransparency=1,TextColor3=Fluent.Theme.Placeholder})
            end
            win.CurrentTab={page=page,btn=tbtn}
            page.Visible=true
            tween(tbtn,{BackgroundTransparency=0,TextColor3=Fluent.Theme.Text})
        end
        tbtn.MouseButton1Click:Connect(select)
        if not win.CurrentTab then select() end

        -- Toggle
        function tab:CreateToggle(c)
            local f=Instance.new("Frame",page)
            f.Size=UDim2.new(1,0,0,36); f.BackgroundTransparency=1
            local l=Instance.new("TextLabel",f)
            l.Size=UDim2.new(1,-50,1,0); l.Text=c.Text or "Toggle"
            l.TextColor3=Fluent.Theme.Text; l.BackgroundTransparency=1
            l.Font=Enum.Font.Gotham; l.TextSize=12; l.TextXAlignment=Enum.TextXAlignment.Left
            local box=Instance.new("TextButton",f)
            box.Size=UDim2.new(0,40,0,20); box.Position=UDim2.new(1,-42,0.5,-10)
            box.BackgroundColor3=Fluent.Theme.Secondary; box.Text=""; box.AutoButtonColor=false
            Instance.new("UICorner",box).CornerRadius=UDim.new(1,0)
            local dot=Instance.new("Frame",box)
            dot.Size=UDim2.new(0,16,0,16); dot.Position=UDim2.new(0,2,0.5,-8)
            dot.BackgroundColor3=Fluent.Theme.Text
            Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
            local state=c.Default or false
            local function upd()
                if state then
                    tween(dot,{Position=UDim2.new(1,-18,0.5,-8)})
                    tween(box,{BackgroundColor3=Fluent.Theme.Accent})
                else
                    tween(dot,{Position=UDim2.new(0,2,0.5,-8)})
                    tween(box,{BackgroundColor3=Fluent.Theme.Secondary})
                end
                if c.Callback then c.Callback(state) end
            end
            box.MouseButton1Click:Connect(function() state=not state; upd() end)
            upd()
            return {Set=function(v) state=v; upd() end}
        end

        -- Slider
        function tab:CreateSlider(c)
            local f=Instance.new("Frame",page)
            f.Size=UDim2.new(1,0,0,52); f.BackgroundTransparency=1
            local lbl=Instance.new("TextLabel",f)
            lbl.Size=UDim2.new(1,-48,0,20); lbl.Text=c.Text or "Slider"
            lbl.TextColor3=Fluent.Theme.Text; lbl.BackgroundTransparency=1
            lbl.Font=Enum.Font.Gotham; lbl.TextSize=12; lbl.TextXAlignment=Enum.TextXAlignment.Left
            local vl=Instance.new("TextLabel",f)
            vl.Size=UDim2.new(0,44,0,20); vl.Position=UDim2.new(1,-46,0,0)
            vl.Text=tostring(c.Default or c.Min or 0)
            vl.TextColor3=Fluent.Theme.Accent; vl.BackgroundTransparency=1
            vl.Font=Enum.Font.GothamBold; vl.TextSize=12; vl.TextXAlignment=Enum.TextXAlignment.Right
            table.insert(AccentTargets,vl)
            local track=Instance.new("Frame",f)
            track.Size=UDim2.new(1,0,0,6); track.Position=UDim2.new(0,0,0,34)
            track.BackgroundColor3=Fluent.Theme.Secondary
            Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)
            local fill=Instance.new("Frame",track)
            fill.Size=UDim2.new(0,0,1,0); fill.BackgroundColor3=Fluent.Theme.Accent
            Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
            table.insert(AccentTargets,fill)
            local thumb=Instance.new("Frame",track)
            thumb.Size=UDim2.new(0,14,0,14); thumb.AnchorPoint=Vector2.new(0.5,0.5)
            thumb.Position=UDim2.new(0,0,0.5,0); thumb.BackgroundColor3=Color3.fromRGB(220,220,220)
            Instance.new("UICorner",thumb).CornerRadius=UDim.new(1,0)

            local minV=c.Min or 0; local maxV=c.Max or 100
            local value=c.Default or minV
            local function setVal(x)
                x=math.clamp(x,0,1)
                value=math.floor(minV+(maxV-minV)*x)
                fill.Size=UDim2.new(x,0,1,0)
                thumb.Position=UDim2.new(x,0,0.5,0)
                vl.Text=tostring(value)
                if c.Callback then c.Callback(value) end
            end
            setVal((value-minV)/(maxV-minV))

            local function posToX(sx)
                local w=track.AbsoluteSize.X
                if w==0 then return 0 end
                return (sx-track.AbsolutePosition.X)/w
            end
            local sliding=false
            track.InputBegan:Connect(function(i)
                if i.UserInputType==Enum.UserInputType.MouseButton1 or
                   i.UserInputType==Enum.UserInputType.Touch then
                    sliding=true; setVal(posToX(i.Position.X))
                end
            end)
            UserInputService.InputChanged:Connect(function(i)
                if not sliding then return end
                if i.UserInputType==Enum.UserInputType.MouseMovement or
                   i.UserInputType==Enum.UserInputType.Touch then
                    setVal(posToX(i.Position.X))
                end
            end)
            UserInputService.InputEnded:Connect(function(i)
                if i.UserInputType==Enum.UserInputType.MouseButton1 or
                   i.UserInputType==Enum.UserInputType.Touch then sliding=false end
            end)
            return {Set=function(v) setVal((v-minV)/(maxV-minV)) end, GetValue=function() return value end}
        end

        -- Button
        function tab:CreateButton(c)
            local b=Instance.new("TextButton",page)
            b.Size=UDim2.new(1,0,0,34); b.BackgroundColor3=Fluent.Theme.Secondary
            b.Text=c.Text or "Button"; b.TextColor3=Fluent.Theme.Text
            b.Font=Enum.Font.Gotham; b.TextSize=12; b.AutoButtonColor=false
            Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
            b.MouseEnter:Connect(function() tween(b,{BackgroundColor3=Fluent.Theme.Hover}) end)
            b.MouseLeave:Connect(function() tween(b,{BackgroundColor3=Fluent.Theme.Secondary}) end)
            b.MouseButton1Click:Connect(function()
                tween(b,{BackgroundColor3=Fluent.Theme.Active},0.1).Completed:Connect(function()
                    tween(b,{BackgroundColor3=Fluent.Theme.Hover},0.1)
                end)
                if c.Callback then c.Callback() end
            end)
            return b
        end

        -- Label
        function tab:CreateLabel(text)
            local l=Instance.new("TextLabel",page)
            l.Size=UDim2.new(1,0,0,22); l.BackgroundTransparency=1
            l.Text=text; l.TextColor3=Fluent.Theme.Accent
            l.Font=Enum.Font.GothamBold; l.TextSize=11
            l.TextXAlignment=Enum.TextXAlignment.Left
            table.insert(AccentTargets,l)
        end

        return tab
    end

    return win
end

-- ════════════════════════════════════════════════════════════════════
--  SERVICES
-- ════════════════════════════════════════════════════════════════════
local Players    = game:GetService("Players")
local RS         = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Camera     = workspace.CurrentCamera
local Player     = Players.LocalPlayer
local Mouse      = Player:GetMouse()

repeat task.wait() until Player.Character and Player.Character.PrimaryPart

local V2    = Vector2.new
local V3    = Vector3.new
local CF    = CFrame.new
local COS   = math.cos
local SIN   = math.sin
local RAD   = math.rad
local ROUND = math.round
local PI    = math.pi

-- ════════════════════════════════════════════════════════════════════
--  SKELETON ESP
-- ════════════════════════════════════════════════════════════════════
local SkeletonLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/Blissful4992/ESPs/main/UniversalSkeleton.lua"))()
local Skeletons   = {}

local function AddSkeleton(p)
    if p~=Player then Skeletons[p]=SkeletonLib:NewSkeleton(p,true) end
end
local function SetSkeletonVisible(state)
    for _,s in pairs(Skeletons) do if s.SetVisible then s:SetVisible(state) end end
end
for _,p in ipairs(Players:GetPlayers()) do AddSkeleton(p) end
Players.PlayerAdded:Connect(AddSkeleton)
Players.PlayerRemoving:Connect(function(p)
    if Skeletons[p] then
        if Skeletons[p].Remove then Skeletons[p]:Remove() end
        Skeletons[p]=nil
    end
end)

-- ════════════════════════════════════════════════════════════════════
--  ARROW ESP
-- ════════════════════════════════════════════════════════════════════
local ArrowCfg={
    Enabled=true, DistFromCenter=80, Height=16, Width=16,
    Filled=true, Transparency=0, Thickness=1,
    R=255, G=255, B=255, AntiAliasing=false,
}
local function ArrowColor() return Color3.fromRGB(ArrowCfg.R,ArrowCfg.G,ArrowCfg.B) end
local ArrowInstances={}

local function GetRelArrow(pos,char)
    if not char or not char.PrimaryPart then return V2(0,0) end
    local rp=char.PrimaryPart.Position; local cp=Camera.CFrame.Position
    local r=CF(V3(rp.X,cp.Y,rp.Z),cp):PointToObjectSpace(pos)
    return V2(r.X,r.Z)
end
local function RelToCenter(v) return Camera.ViewportSize/2-v end
local function RotV(v,a)
    a=RAD(a); return V2(v.X*COS(a)-v.Y*SIN(a),v.X*SIN(a)+v.Y*COS(a))
end
local function AA(v)
    if not ArrowCfg.AntiAliasing then return v end
    return V2(ROUND(v.X),ROUND(v.Y))
end

local function SpawnArrow(plr)
    local arr=Drawing.new("Triangle")
    arr.Visible=false; arr.Filled=ArrowCfg.Filled
    arr.Thickness=ArrowCfg.Thickness; arr.Transparency=1-ArrowCfg.Transparency
    arr.Color=ArrowColor()
    ArrowInstances[plr]=arr
    coroutine.wrap(function()
        local c
        c=RS.RenderStepped:Connect(function()
            if not plr or not plr.Parent then
                arr:Remove(); ArrowInstances[plr]=nil; c:Disconnect(); return
            end
            local char=plr.Character
            local hum=char and char:FindFirstChildOfClass("Humanoid")
            if ArrowCfg.Enabled and char and char.PrimaryPart and hum and hum.Health>0 then
                local _,vis=Camera:WorldToViewportPoint(char.PrimaryPart.Position)
                if not vis then
                    arr.Color=ArrowColor(); arr.Filled=ArrowCfg.Filled
                    arr.Thickness=ArrowCfg.Thickness; arr.Transparency=1-ArrowCfg.Transparency
                    local rel=GetRelArrow(char.PrimaryPart.Position,Player.Character)
                    local dir=rel.Unit; local side=ArrowCfg.Width/2
                    local base=dir*ArrowCfg.DistFromCenter
                    local tip=dir*(ArrowCfg.DistFromCenter+ArrowCfg.Height)
                    arr.PointA=AA(RelToCenter(base+RotV(dir,90)*side))
                    arr.PointB=AA(RelToCenter(base+RotV(dir,-90)*side))
                    arr.PointC=AA(RelToCenter(tip))
                    arr.Visible=true
                else arr.Visible=false end
            else arr.Visible=false end
        end)
    end)()
end

for _,p in ipairs(Players:GetPlayers()) do if p~=Player then SpawnArrow(p) end end
Players.PlayerAdded:Connect(function(p) if p~=Player then SpawnArrow(p) end end)

-- ════════════════════════════════════════════════════════════════════
--  CHINA HAT (конус на голове)
-- ════════════════════════════════════════════════════════════════════
local HatCfg={
    Enabled=true, Transparency=0.45,
    R=255, G=220, B=80,   -- жёлтый по дефолту
    Height=28, Width=20,  -- высота и ширина конуса в пикселях
}
local function HatColor() return Color3.fromRGB(HatCfg.R,HatCfg.G,HatCfg.B) end
local HatInstances={}

local function SpawnHat(plr)
    -- Конус = два треугольника (левый и правый)
    local left  = Drawing.new("Triangle")
    local right = Drawing.new("Triangle")
    for _,t in ipairs({left,right}) do
        t.Visible=false; t.Filled=true
        t.Color=HatColor(); t.Transparency=1-HatCfg.Transparency
        t.Thickness=1
    end
    HatInstances[plr]={left=left,right=right}

    coroutine.wrap(function()
        local c
        c=RS.RenderStepped:Connect(function()
            if not plr or not plr.Parent then
                left:Remove(); right:Remove()
                HatInstances[plr]=nil; c:Disconnect(); return
            end
            local char=plr.Character
            local hum=char and char:FindFirstChildOfClass("Humanoid")
            local head=char and char:FindFirstChild("Head")

            if HatCfg.Enabled and char and head and hum and hum.Health>0 then
                local headPos=head.Position+V3(0,0.5,0)
                local tipPos =headPos+V3(0,2.2,0)   -- кончик конуса выше головы

                local headSP,headVis=Camera:WorldToViewportPoint(headPos)
                local tipSP,tipVis =Camera:WorldToViewportPoint(tipPos)

                if headVis then
                    local col=HatColor()
                    local tr =1-HatCfg.Transparency
                    for _,t in ipairs({left,right}) do
                        t.Color=col; t.Transparency=tr
                    end

                    local bx=headSP.X; local by=headSP.Y
                    local tx=tipSP.X;  local ty=tipSP.Y
                    local hw=HatCfg.Width/2
                    -- масштаб ширины по дистанции
                    local dist=(Camera.CFrame.Position-headPos).Magnitude
                    local scale=math.clamp(60/dist,0.3,3)
                    local w=hw*scale

                    -- левый треугольник: основание слева, вершина в tip
                    left.PointA =V2(bx-w, by)
                    left.PointB =V2(bx,   by)
                    left.PointC =V2(tx,   ty)
                    -- правый треугольник: основание справа
                    right.PointA=V2(bx,   by)
                    right.PointB=V2(bx+w, by)
                    right.PointC=V2(tx,   ty)

                    left.Visible=true; right.Visible=true
                else
                    left.Visible=false; right.Visible=false
                end
            else
                left.Visible=false; right.Visible=false
            end
        end)
    end)()
end

for _,p in ipairs(Players:GetPlayers()) do if p~=Player then SpawnHat(p) end end
Players.PlayerAdded:Connect(function(p) if p~=Player then SpawnHat(p) end end)
Players.PlayerRemoving:Connect(function(p)
    if HatInstances[p] then
        HatInstances[p].left:Remove(); HatInstances[p].right:Remove()
        HatInstances[p]=nil
    end
end)

-- ════════════════════════════════════════════════════════════════════
--  FOV CIRCLE
-- ════════════════════════════════════════════════════════════════════
local FovCfg={Enabled=true, Radius=100, R=255,G=255,B=255, Transparency=0.2}
local FovDefault=100

local FovCircle=Drawing.new("Circle")
FovCircle.Visible=false; FovCircle.Filled=false; FovCircle.Thickness=1
FovCircle.NumSides=64; FovCircle.Transparency=1-FovCfg.Transparency
FovCircle.Color=Color3.fromRGB(FovCfg.R,FovCfg.G,FovCfg.B)

RS.RenderStepped:Connect(function()
    if FovCfg.Enabled then
        FovCircle.Position=Camera.ViewportSize/2
        FovCircle.Radius=FovCfg.Radius
        FovCircle.Color=Color3.fromRGB(FovCfg.R,FovCfg.G,FovCfg.B)
        FovCircle.Transparency=1-FovCfg.Transparency
        FovCircle.Visible=true
    else
        FovCircle.Visible=false
    end
end)

-- ════════════════════════════════════════════════════════════════════
--  RADAR
-- ════════════════════════════════════════════════════════════════════
local LerpColor = loadstring(game:HttpGet("https://pastebin.com/raw/wRnsJeid"))()
local HpLerp    = LerpColor:Lerp(Color3.fromRGB(255,0,0),Color3.fromRGB(0,255,0))

local Radar={
    Enabled=true, Position=V2(200,200), Radius=100, Scale=1,
    BackR=10,  BackG=10,  BackB=10,
    BordR=75,  BordG=75,  BordB=75,
    DotR=60,   DotG=170,  DotB=255,
    LDotR=255, LDotG=255, LDotB=255,
    TeamR=0,   TeamG=255, TeamB=0,
    EnemyR=255,EnemyG=0,  EnemyB=0,
    HealthColor=true, TeamCheck=true,
    Draggable=false,  -- тоггл перетаскивания касанием
}
local function RColor(r,g,b) return Color3.fromRGB(r,g,b) end

local function NewCircle(tr,col,rad,filled,thick)
    local c=Drawing.new("Circle")
    c.Transparency=tr; c.Color=col; c.Visible=false; c.Thickness=thick
    c.Position=V2(0,0); c.Radius=rad
    c.NumSides=math.clamp(rad*55/100,10,75); c.Filled=filled
    return c
end

local RBg =NewCircle(0.9, RColor(Radar.BackR,Radar.BackG,Radar.BackB), Radar.Radius,true, 1)
local RBrd=NewCircle(0.75,RColor(Radar.BordR,Radar.BordG,Radar.BordB),Radar.Radius,false,3)
RBg.Visible=true;  RBg.Position=Radar.Position
RBrd.Visible=true; RBrd.Position=Radar.Position

local function GetRelRadar(pos)
    local char=Player.Character
    if char and char.PrimaryPart then
        local pp=char.PrimaryPart
        local cp=V3(Camera.CFrame.Position.X,pp.Position.Y,Camera.CFrame.Position.Z)
        local r=CF(pp.Position,cp):PointToObjectSpace(pos)
        return r.X,r.Z
    end
    return 0,0
end

local function PlaceDot(plr)
    local dot=NewCircle(1,RColor(Radar.DotR,Radar.DotG,Radar.DotB),3,true,1)
    coroutine.wrap(function()
        local c
        c=RS.RenderStepped:Connect(function()
            local char=plr.Character
            local hum=char and char:FindFirstChildOfClass("Humanoid")
            if Radar.Enabled and char and char.PrimaryPart and hum and hum.Health>0 then
                local rx,ry=GetRelRadar(char.PrimaryPart.Position)
                local np=Radar.Position-V2(rx*Radar.Scale,ry*Radar.Scale)
                if (np-Radar.Position).Magnitude<Radar.Radius-2 then
                    dot.Radius=3; dot.Position=np
                else
                    local dist=(Radar.Position-np).Magnitude
                    local calc=(Radar.Position-np).Unit*(dist-Radar.Radius)
                    dot.Radius=2; dot.Position=V2(np.X+calc.X,np.Y+calc.Y)
                end
                local base=RColor(Radar.DotR,Radar.DotG,Radar.DotB)
                if Radar.TeamCheck then
                    base=(plr.TeamColor==Player.TeamColor)
                        and RColor(Radar.TeamR,Radar.TeamG,Radar.TeamB)
                        or  RColor(Radar.EnemyR,Radar.EnemyG,Radar.EnemyB)
                end
                if Radar.HealthColor then base=HpLerp(hum.Health/hum.MaxHealth) end
                dot.Color=base; dot.Visible=true
            else
                dot.Visible=false
                if not Players:FindFirstChild(plr.Name) then dot:Remove(); c:Disconnect() end
            end
        end)
    end)()
end

local function NewLocalDot()
    local d=Drawing.new("Triangle")
    d.Visible=true; d.Thickness=1; d.Filled=true
    d.Color=RColor(Radar.LDotR,Radar.LDotG,Radar.LDotB)
    d.PointA=Radar.Position+V2(0,-6)
    d.PointB=Radar.Position+V2(-3,6)
    d.PointC=Radar.Position+V2(3,6)
    return d
end
local LDot=NewLocalDot()

for _,p in ipairs(Players:GetPlayers()) do if p~=Player then PlaceDot(p) end end
Players.PlayerAdded:Connect(function(p)
    if p~=Player then PlaceDot(p) end
    LDot:Remove(); LDot=NewLocalDot()
end)

coroutine.wrap(function()
    RS.RenderStepped:Connect(function()
        local show=Radar.Enabled
        RBg.Visible=show; RBrd.Visible=show
        if LDot then LDot.Visible=show end
        RBg.Position=Radar.Position;  RBg.Radius=Radar.Radius
        RBg.Color=RColor(Radar.BackR,Radar.BackG,Radar.BackB)
        RBrd.Position=Radar.Position; RBrd.Radius=Radar.Radius
        RBrd.Color=RColor(Radar.BordR,Radar.BordG,Radar.BordB)
        if LDot then
            LDot.Color=RColor(Radar.LDotR,Radar.LDotG,Radar.LDotB)
            LDot.PointA=Radar.Position+V2(0,-6)
            LDot.PointB=Radar.Position+V2(-3,6)
            LDot.PointC=Radar.Position+V2(3,6)
        end
    end)
end)()

-- Radar drag — только если Draggable=true
local inset=GuiService:GetGuiInset()
local rdrag=false; local rdOff=V2(0,0)
UIS.InputBegan:Connect(function(i)
    if not Radar.Draggable then return end
    local pos
    if i.UserInputType==Enum.UserInputType.MouseButton1 then
        pos=V2(Mouse.X,Mouse.Y+inset.Y)
    elseif i.UserInputType==Enum.UserInputType.Touch then
        pos=V2(i.Position.X,i.Position.Y)
    end
    if pos and (pos-Radar.Position).Magnitude<Radar.Radius then
        rdOff=Radar.Position-V2(Mouse.X,Mouse.Y); rdrag=true
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or
       i.UserInputType==Enum.UserInputType.Touch then rdrag=false end
end)
RS.RenderStepped:Connect(function()
    if rdrag and Radar.Draggable then
        Radar.Position=V2(Mouse.X,Mouse.Y)+rdOff
    end
end)

-- ════════════════════════════════════════════════════════════════════
--  UI WINDOW
-- ════════════════════════════════════════════════════════════════════
local Window=Fluent:CreateWindow({Title="ESP Controller",Size=UDim2.new(0,560,0,460)})

-- ══════════════════════════════════════════════
--  TAB: SKELETON
-- ══════════════════════════════════════════════
local SkTab=Window:CreateTab("Skeleton")
SkTab:CreateToggle({Text="Skeleton ESP", Default=true, Callback=function(s)
    SetSkeletonVisible(s)
    Fluent:Notify({Title="Skeleton", Content=s and "Включён" or "Выключен", Duration=2})
end})

-- ══════════════════════════════════════════════
--  TAB: ARROWS
-- ══════════════════════════════════════════════
local ArTab=Window:CreateTab("Arrows")
ArTab:CreateToggle({Text="Arrow ESP", Default=true, Callback=function(s)
    ArrowCfg.Enabled=s
    if not s then for _,a in pairs(ArrowInstances) do a.Visible=false end end
    Fluent:Notify({Title="Arrow ESP", Content=s and "Включён" or "Выключен", Duration=2})
end})
ArTab:CreateSlider({Text="Дистанция",Min=30,Max=300,Default=80,Callback=function(v) ArrowCfg.DistFromCenter=v end})
ArTab:CreateSlider({Text="Высота",   Min=5, Max=60, Default=16,Callback=function(v) ArrowCfg.Height=v end})
ArTab:CreateSlider({Text="Ширина",   Min=5, Max=60, Default=16,Callback=function(v) ArrowCfg.Width=v end})
ArTab:CreateSlider({Text="Толщина",  Min=1, Max=5,  Default=1, Callback=function(v) ArrowCfg.Thickness=v end})
ArTab:CreateToggle({Text="Заливка",      Default=true, Callback=function(s) ArrowCfg.Filled=s end})
ArTab:CreateToggle({Text="Anti-Aliasing",Default=false,Callback=function(s) ArrowCfg.AntiAliasing=s end})
ArTab:CreateLabel("── Цвет ──")
ArTab:CreateSlider({Text="R",Min=0,Max=255,Default=255,Callback=function(v) ArrowCfg.R=v end})
ArTab:CreateSlider({Text="G",Min=0,Max=255,Default=255,Callback=function(v) ArrowCfg.G=v end})
ArTab:CreateSlider({Text="B",Min=0,Max=255,Default=255,Callback=function(v) ArrowCfg.B=v end})
ArTab:CreateSlider({Text="Прозрачность %",Min=0,Max=100,Default=0,Callback=function(v) ArrowCfg.Transparency=v/100 end})

-- ══════════════════════════════════════════════
--  TAB: CHINA HAT
-- ══════════════════════════════════════════════
local HatTab=Window:CreateTab("China Hat")
HatTab:CreateToggle({Text="China Hat", Default=true, Callback=function(s)
    HatCfg.Enabled=s
    if not s then
        for _,h in pairs(HatInstances) do h.left.Visible=false; h.right.Visible=false end
    end
    Fluent:Notify({Title="China Hat", Content=s and "Включён" or "Выключен", Duration=2})
end})
HatTab:CreateSlider({Text="Высота конуса",Min=10,Max=60,Default=28,Callback=function(v) HatCfg.Height=v end})
HatTab:CreateSlider({Text="Ширина конуса",Min=5, Max=50,Default=20,Callback=function(v) HatCfg.Width=v end})
HatTab:CreateSlider({Text="Прозрачность %",Min=0,Max=90,Default=45,Callback=function(v) HatCfg.Transparency=v/100 end})
HatTab:CreateLabel("── Цвет ──")
HatTab:CreateSlider({Text="R",Min=0,Max=255,Default=255,Callback=function(v) HatCfg.R=v end})
HatTab:CreateSlider({Text="G",Min=0,Max=255,Default=220,Callback=function(v) HatCfg.G=v end})
HatTab:CreateSlider({Text="B",Min=0,Max=255,Default=80, Callback=function(v) HatCfg.B=v end})

-- ══════════════════════════════════════════════
--  TAB: FOV
-- ══════════════════════════════════════════════
local FovTab=Window:CreateTab("FOV")
local fovSlider
FovTab:CreateToggle({Text="FOV Circle", Default=true, Callback=function(s)
    FovCfg.Enabled=s; FovCircle.Visible=s
    Fluent:Notify({Title="FOV", Content=s and "Включён" or "Выключен", Duration=2})
end})
fovSlider=FovTab:CreateSlider({Text="Радиус FOV",Min=10,Max=360,Default=100,Callback=function(v)
    FovCfg.Radius=v
end})
FovTab:CreateButton({Text="Сброс (100)",Callback=function()
    FovCfg.Radius=FovDefault
    fovSlider.Set((FovDefault-10)/(360-10))
    Fluent:Notify({Title="FOV",Content="Сброшен до 100",Duration=2})
end})
FovTab:CreateLabel("── Цвет FOV ──")
FovTab:CreateSlider({Text="R",Min=0,Max=255,Default=255,Callback=function(v) FovCfg.R=v end})
FovTab:CreateSlider({Text="G",Min=0,Max=255,Default=255,Callback=function(v) FovCfg.G=v end})
FovTab:CreateSlider({Text="B",Min=0,Max=255,Default=255,Callback=function(v) FovCfg.B=v end})
FovTab:CreateSlider({Text="Прозрачность %",Min=0,Max=100,Default=20,Callback=function(v) FovCfg.Transparency=v/100 end})

-- ══════════════════════════════════════════════
--  TAB: RADAR
-- ══════════════════════════════════════════════
local RdTab=Window:CreateTab("Radar")
RdTab:CreateToggle({Text="Radar",Default=true,Callback=function(s)
    Radar.Enabled=s
    Fluent:Notify({Title="Radar",Content=s and "Включён" or "Выключен",Duration=2})
end})
RdTab:CreateToggle({Text="Перетаскивать касанием",Default=false,Callback=function(s)
    Radar.Draggable=s
end})
RdTab:CreateLabel("── Позиция ──")
RdTab:CreateSlider({Text="Позиция X",Min=50,Max=1870,Default=200,Callback=function(v)
    Radar.Position=V2(v,Radar.Position.Y)
end})
RdTab:CreateSlider({Text="Позиция Y",Min=50,Max=1030,Default=200,Callback=function(v)
    Radar.Position=V2(Radar.Position.X,v)
end})
RdTab:CreateLabel("── Настройки ──")
RdTab:CreateSlider({Text="Радиус",Min=50,Max=250,Default=100,Callback=function(v)
    Radar.Radius=v
    local ns=math.clamp(v*55/100,10,75)
    RBg.NumSides=ns; RBrd.NumSides=ns
end})
RdTab:CreateSlider({Text="Масштаб",Min=1,Max=20,Default=1,Callback=function(v) Radar.Scale=v end})
RdTab:CreateToggle({Text="Team Check",  Default=true, Callback=function(s) Radar.TeamCheck=s end})
RdTab:CreateToggle({Text="Health Color",Default=true, Callback=function(s) Radar.HealthColor=s end})
RdTab:CreateLabel("── Цвет фона ──")
RdTab:CreateSlider({Text="R",Min=0,Max=255,Default=10, Callback=function(v) Radar.BackR=v end})
RdTab:CreateSlider({Text="G",Min=0,Max=255,Default=10, Callback=function(v) Radar.BackG=v end})
RdTab:CreateSlider({Text="B",Min=0,Max=255,Default=10, Callback=function(v) Radar.BackB=v end})
RdTab:CreateLabel("── Цвет границы ──")
RdTab:CreateSlider({Text="R",Min=0,Max=255,Default=75, Callback=function(v) Radar.BordR=v end})
RdTab:CreateSlider({Text="G",Min=0,Max=255,Default=75, Callback=function(v) Radar.BordG=v end})
RdTab:CreateSlider({Text="B",Min=0,Max=255,Default=75, Callback=function(v) Radar.BordB=v end})
RdTab:CreateLabel("── Цвет точек врагов ──")
RdTab:CreateSlider({Text="R",Min=0,Max=255,Default=60,  Callback=function(v) Radar.DotR=v end})
RdTab:CreateSlider({Text="G",Min=0,Max=255,Default=170, Callback=function(v) Radar.DotG=v end})
RdTab:CreateSlider({Text="B",Min=0,Max=255,Default=255, Callback=function(v) Radar.DotB=v end})
RdTab:CreateLabel("── Цвет команды / врага ──")
RdTab:CreateSlider({Text="Team R",Min=0,Max=255,Default=0,  Callback=function(v) Radar.TeamR=v end})
RdTab:CreateSlider({Text="Team G",Min=0,Max=255,Default=255,Callback=function(v) Radar.TeamG=v end})
RdTab:CreateSlider({Text="Team B",Min=0,Max=255,Default=0,  Callback=function(v) Radar.TeamB=v end})
RdTab:CreateSlider({Text="Enemy R",Min=0,Max=255,Default=255,Callback=function(v) Radar.EnemyR=v end})
RdTab:CreateSlider({Text="Enemy G",Min=0,Max=255,Default=0,  Callback=function(v) Radar.EnemyG=v end})
RdTab:CreateSlider({Text="Enemy B",Min=0,Max=255,Default=0,  Callback=function(v) Radar.EnemyB=v end})
RdTab:CreateLabel("── Цвет своей точки ──")
RdTab:CreateSlider({Text="R",Min=0,Max=255,Default=255,Callback=function(v) Radar.LDotR=v end})
RdTab:CreateSlider({Text="G",Min=0,Max=255,Default=255,Callback=function(v) Radar.LDotG=v end})
RdTab:CreateSlider({Text="B",Min=0,Max=255,Default=255,Callback=function(v) Radar.LDotB=v end})

-- ══════════════════════════════════════════════
--  TAB: НАСТРОЙКИ
-- ══════════════════════════════════════════════
local SetTab=Window:CreateTab("Настройки")

SetTab:CreateLabel("── Размер меню ──")
local wSlider=SetTab:CreateSlider({Text="Ширина",Min=350,Max=800,Default=560,Callback=function(v)
    local h=Window.Frame.Size.Y.Offset
    Window:SetSize(v,h)
end})
local hSlider=SetTab:CreateSlider({Text="Высота",Min=300,Max=700,Default=460,Callback=function(v)
    local w=Window.Frame.Size.X.Offset
    Window:SetSize(w,v)
end})
SetTab:CreateButton({Text="Сброс размера",Callback=function()
    Window:SetSize(560,460)
    wSlider.Set((560-350)/(800-350))
    hSlider.Set((460-300)/(700-300))
end})

SetTab:CreateLabel("── Акцент цвет UI ──")
local acR,acG,acB=80,150,80
SetTab:CreateSlider({Text="Accent R",Min=0,Max=255,Default=80, Callback=function(v)
    acR=v; SetAccentColor(Color3.fromRGB(acR,acG,acB))
end})
SetTab:CreateSlider({Text="Accent G",Min=0,Max=255,Default=150,Callback=function(v)
    acG=v; SetAccentColor(Color3.fromRGB(acR,acG,acB))
end})
SetTab:CreateSlider({Text="Accent B",Min=0,Max=255,Default=80, Callback=function(v)
    acB=v; SetAccentColor(Color3.fromRGB(acR,acG,acB))
end})
SetTab:CreateButton({Text="Сброс акцента",Callback=function()
    acR,acG,acB=80,150,80
    SetAccentColor(Color3.fromRGB(80,150,80))
end})

Fluent:Notify({Title="ESP Controller",Content="Загружено успешно!",Duration=3})
