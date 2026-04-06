--[[  FISHY HUB  ·  Spammer + Grab  ]]--

local Players                = game:GetService("Players")
local TweenService           = game:GetService("TweenService")
local UserInputService       = game:GetService("UserInputService")
local ReplicatedStorage      = game:GetService("ReplicatedStorage")
local ProximityPromptService = game:GetService("ProximityPromptService")

local LP = Players.LocalPlayer

-- destroy old
for _, n in ipairs({"FishyHubCombined","FishyToggles","FishySpamGui","FishyInstantGrab","FishyUltra"}) do
    pcall(function()
        local c=game:GetService("CoreGui"):FindFirstChild(n); if c then c:Destroy() end
        local p=LP.PlayerGui:FindFirstChild(n);               if p then p:Destroy() end
    end)
end

local function tw(o,t,p) TweenService:Create(o,t,p):Play() end
local fast = TweenInfo.new(0.12,Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local med  = TweenInfo.new(0.22,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)

local C = {
    bg0=Color3.fromRGB(5,4,12),   bg1=Color3.fromRGB(10,8,22),
    bg2=Color3.fromRGB(16,12,34), bg3=Color3.fromRGB(22,17,46),
    v1 =Color3.fromRGB(140,40,255),p1=Color3.fromRGB(255,50,160),
    g1 =Color3.fromRGB(40,255,150),tw=Color3.fromRGB(240,238,255),
    tm =Color3.fromRGB(100,92,160),td=Color3.fromRGB(60,54,100),
    b0 =Color3.fromRGB(40,32,80),  b1=Color3.fromRGB(80,60,150),
}

-- ════════════════════════════════════════
--  INSTANT GRAB
-- ════════════════════════════════════════
local function TriggerPrompt(prompt)
    if not prompt then return end
    pcall(function()
        prompt.HoldDuration=0
        prompt:InputHoldBegin(); task.wait(0.05); prompt:InputHoldEnd()
    end)
end

local function GrabOnce(onResult)
    task.spawn(function()
        pcall(function()
            local char=LP.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then
                onResult(false,"No character"); return
            end
            local root=char.HumanoidRootPart
            for _,prompt in pairs(workspace:GetDescendants()) do
                if prompt:IsA("ProximityPrompt") then
                    local part=prompt.Parent
                    while part and not part:IsA("BasePart") do part=part.Parent end
                    if part and part:IsA("BasePart") then
                        local bb=part:FindFirstChildOfClass("BillboardGui")
                        if bb and bb.Enabled then
                            root.CFrame=part.CFrame*CFrame.new(0,3,0)
                            task.wait(0.1); TriggerPrompt(prompt)
                            task.wait(0.05); TriggerPrompt(prompt)
                            onResult(true,part.Name); return
                        end
                    end
                end
            end
            for _,obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("BillboardGui") and obj.Enabled and obj.Parent and obj.Parent:IsA("BasePart") then
                    local part=obj.Parent
                    local prompt=part:FindFirstChildOfClass("ProximityPrompt")
                    if prompt then
                        root.CFrame=part.CFrame*CFrame.new(0,3,0)
                        task.wait(0.1); TriggerPrompt(prompt)
                        task.wait(0.05); TriggerPrompt(prompt)
                        onResult(true,part.Name); return
                    end
                end
            end
            onResult(false,"Nothing found")
        end)
    end)
end

ProximityPromptService.PromptButtonHoldBegan:Connect(function(p)
    TriggerPrompt(p); task.wait(0.05); TriggerPrompt(p)
end)

-- ════════════════════════════════════════
--  SPAMMER
-- ════════════════════════════════════════
local SPAM_CMDS={";rocket",";balloon",";nightvision",";jumpscare",";ragdoll",";inverse",";jail",";tiny",";morph"}
local SPAM={target=nil,active=false,thread=nil}
local spamStatusLbl, spamDot

local function sendChat(msg)
    pcall(function()
        local de=ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        local r=de and de:FindFirstChild("SayMessageRequest")
        if r then r:FireServer(msg,"All") end
    end)
    pcall(function()
        local ch=game:GetService("TextChatService").TextChannels:FindFirstChild("RBXGeneral")
        if ch then ch:SendAsync(msg) end
    end)
end

local function stopSpam()
    SPAM.active=false; SPAM.target=nil
    if SPAM.thread then pcall(task.cancel,SPAM.thread); SPAM.thread=nil end
    if spamStatusLbl then spamStatusLbl.Text="No target"; spamStatusLbl.TextColor3=C.tm end
    if spamDot then tw(spamDot,fast,{BackgroundColor3=C.p1}) end
end

local function startSpam(name)
    stopSpam(); SPAM.target=name; SPAM.active=true
    if spamStatusLbl then spamStatusLbl.Text="⚡ "..name; spamStatusLbl.TextColor3=C.p1 end
    if spamDot then tw(spamDot,fast,{BackgroundColor3=C.g1}) end
    SPAM.thread=task.spawn(function()
        for _,cmd in ipairs(SPAM_CMDS) do
            if not SPAM.active then break end
            sendChat(cmd.." "..name); task.wait(0.06)
        end
        SPAM.active=false; SPAM.target=nil
        if spamStatusLbl then spamStatusLbl.Text="✓ Done"; spamStatusLbl.TextColor3=C.g1 end
        if spamDot then tw(spamDot,fast,{BackgroundColor3=C.p1}) end
    end)
end

-- ════════════════════════════════════════
--  GUI HELPERS
-- ════════════════════════════════════════
local ROOT=Instance.new("ScreenGui")
ROOT.Name="FishyHubCombined"; ROOT.ResetOnSpawn=false
ROOT.ZIndexBehavior=Enum.ZIndexBehavior.Sibling; ROOT.DisplayOrder=100
if not pcall(function() ROOT.Parent=game:GetService("CoreGui") end) then
    ROOT.Parent=LP.PlayerGui
end

local function Frm(p,sz,pos,col,tr)
    local f=Instance.new("Frame",p); f.Size=sz
    f.Position=pos or UDim2.fromOffset(0,0)
    f.BackgroundColor3=col or C.bg1
    if tr then f.BackgroundTransparency=tr end
    f.BorderSizePixel=0; return f
end
local function Lbl(p,txt,sz,col,font,xa)
    local l=Instance.new("TextLabel",p); l.BackgroundTransparency=1; l.Text=txt or ""
    l.TextSize=sz or 12; l.Font=font or Enum.Font.GothamBold
    l.TextColor3=col or C.tw; l.TextXAlignment=xa or Enum.TextXAlignment.Left; return l
end
local function Cr(p,r) Instance.new("UICorner",p).CornerRadius=UDim.new(0,r or 10) end
local function St(p,col,t) local u=Instance.new("UIStroke",p); u.Color=col or C.b1; u.Thickness=t or 1.2; return u end

-- ════════════════════════════════════════
--  MAIN WINDOW
-- ════════════════════════════════════════
local HALO=Frm(ROOT,UDim2.fromOffset(250,480),UDim2.new(1,-262,1,-492),C.v1,0.9); Cr(HALO,22)
local MAIN=Frm(HALO,UDim2.new(1,-2,1,-2),UDim2.fromOffset(1,1),C.bg0); Cr(MAIN,21)
MAIN.ClipsDescendants=true

-- Header
local HDR=Frm(MAIN,UDim2.new(1,0,0,60),UDim2.fromOffset(0,0),C.bg1); Cr(HDR,21)
Frm(HDR,UDim2.new(1,0,0,22),UDim2.new(0,0,1,-22),C.bg1) -- bottom corner fix
local hg=Instance.new("UIGradient",HDR)
hg.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(20,12,50)),ColorSequenceKeypoint.new(1,Color3.fromRGB(6,4,14))})
hg.Rotation=135
local hIco=Frm(HDR,UDim2.fromOffset(38,38),UDim2.fromOffset(14,11),C.bg2); Cr(hIco,11); St(hIco,C.b1,1)
local hIcoL=Lbl(hIco,"⚡",20,C.tw,Enum.Font.GothamBold); hIcoL.Size=UDim2.new(1,0,1,0); hIcoL.TextXAlignment=Enum.TextXAlignment.Center
local hT=Lbl(HDR,"FISHY HUB",16,C.tw,Enum.Font.GothamBlack); hT.Size=UDim2.new(0,150,0,20); hT.Position=UDim2.fromOffset(60,10)
local hS=Lbl(HDR,"Spammer + Instant Grab",9,C.tm,Enum.Font.GothamMedium); hS.Size=UDim2.new(0,170,0,14); hS.Position=UDim2.fromOffset(61,30)
local hDiv=Frm(HDR,UDim2.new(1,-28,0,1),UDim2.fromOffset(14,58),C.b0); Cr(hDiv,99)
local hDG=Instance.new("UIGradient",hDiv)
hDG.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.new(0,0,0)),ColorSequenceKeypoint.new(0.5,C.v1),ColorSequenceKeypoint.new(1,Color3.new(0,0,0))})

-- Tab bar
local TABBAR=Frm(MAIN,UDim2.new(1,-20,0,30),UDim2.fromOffset(10,66),C.bg1); Cr(TABBAR,9); St(TABBAR,C.b0,1)
local tabSlide=Frm(TABBAR,UDim2.new(0.5,-3,1,-4),UDim2.fromOffset(2,2),C.v1); Cr(tabSlide,7)
local tg=Instance.new("UIGradient",tabSlide)
tg.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(170,80,255)),ColorSequenceKeypoint.new(1,C.v1)}); tg.Rotation=90

local t1=Instance.new("TextButton",TABBAR); t1.Size=UDim2.new(0.5,-4,1,-4); t1.Position=UDim2.fromOffset(2,2)
t1.BackgroundTransparency=1; t1.BorderSizePixel=0; t1.Text="⚡  GRAB"
t1.Font=Enum.Font.GothamBold; t1.TextSize=11; t1.TextColor3=C.tw; t1.AutoButtonColor=false

local t2=Instance.new("TextButton",TABBAR); t2.Size=UDim2.new(0.5,-4,1,-4); t2.Position=UDim2.new(0.5,0,0,2)
t2.BackgroundTransparency=1; t2.BorderSizePixel=0; t2.Text="💬  SPAM"
t2.Font=Enum.Font.GothamBold; t2.TextSize=11; t2.TextColor3=C.tm; t2.AutoButtonColor=false

-- Content area
local CONT=Frm(MAIN,UDim2.new(1,0,1,-100),UDim2.fromOffset(0,100),C.bg0,1); CONT.ClipsDescendants=true

local function makePane()
    local f=Instance.new("ScrollingFrame",CONT)
    f.Size=UDim2.new(1,-16,1,-6); f.Position=UDim2.fromOffset(8,4)
    f.BackgroundTransparency=1; f.BorderSizePixel=0
    f.ScrollBarThickness=2; f.ScrollBarImageColor3=C.b1
    f.AutomaticCanvasSize=Enum.AutomaticSize.Y; f.CanvasSize=UDim2.new(0,0,0,0); f.Visible=false
    local ll=Instance.new("UIListLayout",f); ll.Padding=UDim.new(0,6); ll.SortOrder=Enum.SortOrder.LayoutOrder
    Instance.new("UIPadding",f).PaddingBottom=UDim.new(0,8)
    return f
end
local pGrab=makePane(); pGrab.Visible=true
local pSpam=makePane()

local activeTab=1
local function switchTab(n)
    if activeTab==n then return end; activeTab=n
    tw(tabSlide,med,{Position=UDim2.fromOffset(n==1 and 2 or (TABBAR.AbsoluteSize.X*0.5),2)})
    t1.TextColor3=n==1 and C.tw or C.tm
    t2.TextColor3=n==2 and C.tw or C.tm
    pGrab.Visible=n==1; pSpam.Visible=n==2
end
t1.MouseButton1Click:Connect(function() switchTab(1) end)
t2.MouseButton1Click:Connect(function() switchTab(2) end)
task.delay(0.05,function() tabSlide.Position=UDim2.fromOffset(2,2) end)

-- Status bar
local SB=Frm(MAIN,UDim2.new(1,-20,0,20),UDim2.fromOffset(10,0),C.bg1)
SB.Position=UDim2.new(0,10,1,-22); Cr(SB,7); St(SB,C.b0,1)
local execN="Unknown"; pcall(function() if getexecutorname then execN=getexecutorname() end end)
Lbl(SB,"  "..execN,8,C.td,Enum.Font.Gotham).Size=UDim2.new(0.5,0,1,0)
local sbR=Lbl(SB,LP.Name.."  ",8,C.td,Enum.Font.Gotham,Enum.TextXAlignment.Right)
sbR.Size=UDim2.new(0.5,0,1,0); sbR.Position=UDim2.new(0.5,0,0,0)

-- ════════════════════════════════════════
--  GRAB PANE
-- ════════════════════════════════════════
local gCard=Frm(pGrab,UDim2.new(1,0,0,68),UDim2.fromOffset(0,0),C.bg1); gCard.LayoutOrder=1; Cr(gCard,12); St(gCard,C.b0,1)
local gDot=Frm(gCard,UDim2.fromOffset(8,8),UDim2.fromOffset(12,8),C.td); Cr(gDot,99)
local gStat=Lbl(gCard,"Ready to grab",10,C.tm,Enum.Font.GothamMedium); gStat.Size=UDim2.new(1,-30,0,14); gStat.Position=UDim2.fromOffset(26,4)
local gBF=Frm(gCard,UDim2.new(1,-16,0,36),UDim2.fromOffset(8,24),C.v1); Cr(gBF,10)
local gg=Instance.new("UIGradient",gBF)
gg.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(190,70,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(110,20,230))}); gg.Rotation=160
local gBtn=Instance.new("TextButton",gBF); gBtn.Size=UDim2.new(1,0,1,0); gBtn.BackgroundTransparency=1
gBtn.Text="⚡  INSTANT GRAB"; gBtn.Font=Enum.Font.GothamBlack; gBtn.TextSize=14; gBtn.TextColor3=C.tw; gBtn.AutoButtonColor=false
gBtn.MouseEnter:Connect(function() tw(gBF,fast,{BackgroundColor3=Color3.fromRGB(200,80,255)}) end)
gBtn.MouseLeave:Connect(function() tw(gBF,fast,{BackgroundColor3=C.v1}) end)
local gBusy=false
gBtn.MouseButton1Click:Connect(function()
    if gBusy then return end; gBusy=true
    gBtn.Text="⏳  Grabbing..."; tw(gBF,fast,{BackgroundColor3=C.bg2})
    gStat.Text="Scanning..."; gStat.TextColor3=Color3.fromRGB(255,180,40); tw(gDot,fast,{BackgroundColor3=Color3.fromRGB(255,180,40)})
    GrabOnce(function(ok,name)
        if ok then
            gBtn.Text="✅  Grabbed!"; tw(gBF,fast,{BackgroundColor3=C.g1})
            gStat.Text="✓ "..tostring(name); gStat.TextColor3=C.g1; tw(gDot,fast,{BackgroundColor3=C.g1})
        else
            gBtn.Text="❌  "..tostring(name); tw(gBF,fast,{BackgroundColor3=C.p1})
            gStat.Text="Nothing found"; gStat.TextColor3=C.p1; tw(gDot,fast,{BackgroundColor3=C.p1})
        end
        task.delay(1.5,function()
            gBusy=false; gBtn.Text="⚡  INSTANT GRAB"; tw(gBF,med,{BackgroundColor3=C.v1})
            gStat.Text="Ready to grab"; gStat.TextColor3=C.tm; tw(gDot,fast,{BackgroundColor3=C.td})
        end)
    end)
end)

-- ════════════════════════════════════════
--  SPAM PANE
-- ════════════════════════════════════════
local stC=Frm(pSpam,UDim2.new(1,0,0,36),UDim2.fromOffset(0,0),C.bg1); stC.LayoutOrder=1; Cr(stC,10); St(stC,C.b0,1)
spamDot=Frm(stC,UDim2.fromOffset(8,8),UDim2.fromOffset(11,14),C.p1); Cr(spamDot,99)
spamStatusLbl=Lbl(stC,"No target selected",10,C.tm,Enum.Font.GothamBold)
spamStatusLbl.Size=UDim2.new(1,-28,1,0); spamStatusLbl.Position=UDim2.fromOffset(24,0)
spamStatusLbl.TextTruncate=Enum.TextTruncate.AtEnd

local stopC=Frm(pSpam,UDim2.new(1,0,0,36),UDim2.fromOffset(0,0),C.bg1); stopC.LayoutOrder=2; Cr(stopC,10); St(stopC,C.b0,1)
local stopB=Instance.new("TextButton",stopC)
stopB.Size=UDim2.new(1,-12,0,26); stopB.Position=UDim2.fromOffset(6,5)
stopB.BackgroundColor3=Color3.fromRGB(50,10,35); stopB.BorderSizePixel=0; stopB.AutoButtonColor=false
stopB.Text="⏹  STOP"; stopB.Font=Enum.Font.GothamBold; stopB.TextSize=11; stopB.TextColor3=C.p1; Cr(stopB,8)
stopB.MouseEnter:Connect(function() tw(stopB,fast,{BackgroundColor3=C.p1,TextColor3=C.bg0}) end)
stopB.MouseLeave:Connect(function() tw(stopB,fast,{BackgroundColor3=Color3.fromRGB(50,10,35),TextColor3=C.p1}) end)
stopB.MouseButton1Click:Connect(stopSpam)

local pDiv=Lbl(pSpam,"👤  Select target",9,C.p1,Enum.Font.GothamBold)
pDiv.Size=UDim2.new(1,0,0,18); pDiv.LayoutOrder=3; pDiv.BackgroundTransparency=1

local plrList=Instance.new("Frame",pSpam)
plrList.Size=UDim2.new(1,0,0,0); plrList.BackgroundTransparency=1
plrList.AutomaticSize=Enum.AutomaticSize.Y; plrList.LayoutOrder=4; plrList.BorderSizePixel=0
local plrLL=Instance.new("UIListLayout",plrList); plrLL.Padding=UDim.new(0,4)

local refC=Frm(pSpam,UDim2.new(1,0,0,34),UDim2.fromOffset(0,0),C.bg1); refC.LayoutOrder=5; Cr(refC,10); St(refC,C.b0,1)
local refB=Instance.new("TextButton",refC)
refB.Size=UDim2.new(1,-12,0,24); refB.Position=UDim2.fromOffset(6,5)
refB.BackgroundColor3=C.bg2; refB.BorderSizePixel=0; refB.AutoButtonColor=false
refB.Text="🔄  Refresh"; refB.Font=Enum.Font.GothamBold; refB.TextSize=11
refB.TextColor3=Color3.fromRGB(170,80,255); Cr(refB,7)
refB.MouseEnter:Connect(function() tw(refB,fast,{BackgroundColor3=C.bg3}) end)
refB.MouseLeave:Connect(function() tw(refB,fast,{BackgroundColor3=C.bg2}) end)

local spamBadges={}
local function rebuildPlayers()
    for _,c in ipairs(plrList:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
    spamBadges={}
    local others={}
    for _,p in ipairs(Players:GetPlayers()) do if p~=LP then table.insert(others,p) end end
    if #others==0 then
        local el=Lbl(plrList,"No other players",10,C.td,Enum.Font.Gotham)
        el.Size=UDim2.new(1,0,0,28); el.BackgroundTransparency=1; el.TextXAlignment=Enum.TextXAlignment.Center; return
    end
    for _,plr in ipairs(others) do
        local pn=plr.Name
        local row=Instance.new("TextButton",plrList)
        row.Size=UDim2.new(1,0,0,46); row.BackgroundColor3=C.bg1
        row.BorderSizePixel=0; row.Text=""; row.AutoButtonColor=false; Cr(row,10)
        local rSt=St(row,C.b0,1)
        local av=Frm(row,UDim2.fromOffset(32,32),UDim2.fromOffset(8,7),C.bg2); Cr(av,99)
        local avL=Lbl(av,pn:sub(1,1):upper(),13,Color3.fromRGB(170,80,255),Enum.Font.GothamBlack)
        avL.Size=UDim2.new(1,0,1,0); avL.TextXAlignment=Enum.TextXAlignment.Center
        local nL=Lbl(row,pn,11,C.tw,Enum.Font.GothamBold)
        nL.Size=UDim2.new(1,-90,0,16); nL.Position=UDim2.fromOffset(48,6); nL.TextTruncate=Enum.TextTruncate.AtEnd
        local sL=Lbl(row,"tap to spam",9,C.td,Enum.Font.Gotham)
        sL.Size=UDim2.new(1,-90,0,12); sL.Position=UDim2.fromOffset(48,24)
        local pl=Frm(row,UDim2.fromOffset(34,18),UDim2.new(1,-42,0.5,-9),C.bg2); Cr(pl,99)
        local pk=Frm(pl,UDim2.fromOffset(12,12),UDim2.fromOffset(3,3),C.tm); Cr(pk,99)
        local function setPill(on)
            tw(pk,med,{Position=on and UDim2.fromOffset(19,3) or UDim2.fromOffset(3,3),BackgroundColor3=on and C.tw or C.tm})
            tw(pl,med,{BackgroundColor3=on and C.p1 or C.bg2})
        end
        if SPAM.active and SPAM.target==pn then setPill(true); sL.Text="spamming..."; sL.TextColor3=C.p1; rSt.Color=C.p1 end
        spamBadges[pn]={setPill=setPill,sL=sL,rSt=rSt,row=row}
        row.MouseEnter:Connect(function() if not(SPAM.active and SPAM.target==pn) then tw(row,fast,{BackgroundColor3=C.bg2}) end end)
        row.MouseLeave:Connect(function() if not(SPAM.active and SPAM.target==pn) then tw(row,fast,{BackgroundColor3=C.bg1}); rSt.Color=C.b0 end end)
        row.MouseButton1Click:Connect(function()
            if SPAM.active and SPAM.target==pn then
                stopSpam()
                for _,b in pairs(spamBadges) do b.setPill(false); b.sL.Text="tap to spam"; b.sL.TextColor3=C.td; tw(b.row,fast,{BackgroundColor3=C.bg1}); b.rSt.Color=C.b0 end
            else
                stopSpam()
                for _,b in pairs(spamBadges) do b.setPill(false); b.sL.Text="tap to spam"; b.sL.TextColor3=C.td; tw(b.row,fast,{BackgroundColor3=C.bg1}); b.rSt.Color=C.b0 end
                startSpam(pn)
                local b=spamBadges[pn]
                if b then b.setPill(true); b.sL.Text="spamming..."; b.sL.TextColor3=C.p1; b.rSt.Color=C.p1; tw(b.row,fast,{BackgroundColor3=C.bg2}) end
            end
        end)
    end
end
refB.MouseButton1Click:Connect(rebuildPlayers)
Players.PlayerAdded:Connect(function() task.wait(0.3); rebuildPlayers() end)
Players.PlayerRemoving:Connect(function() task.wait(0.1); rebuildPlayers() end)

-- ════════════════════════════════════════
--  DRAG
-- ════════════════════════════════════════
do
    local drag,ds,ss=false,nil,nil
    HDR.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 then
            drag=true; ds=Vector2.new(i.Position.X,i.Position.Y)
            ss=Vector2.new(HALO.AbsolutePosition.X,HALO.AbsolutePosition.Y)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and i.UserInputType==Enum.UserInputType.MouseMovement then
            local d=Vector2.new(i.Position.X,i.Position.Y)-ds
            HALO.Position=UDim2.fromOffset(ss.X+d.X,ss.Y+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end
    end)
end

UserInputService.InputBegan:Connect(function(i,gpe)
    if gpe then return end
    if i.KeyCode==Enum.KeyCode.RightShift then MAIN.Visible=not MAIN.Visible end
end)

-- ════════════════════════════════════════
--  BOOT
-- ════════════════════════════════════════
HALO.BackgroundTransparency=1; MAIN.BackgroundTransparency=1
task.delay(0.05,function()
    tw(HALO,TweenInfo.new(0.45,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{BackgroundTransparency=0.9})
    tw(MAIN,TweenInfo.new(0.45,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{BackgroundTransparency=0})
end)
task.delay(0.15,rebuildPlayers)
print("[Fishy Hub] Loaded | RightShift = toggle")
