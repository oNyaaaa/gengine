local ClientEngine = {}
local clientHooks = {}
local once = false
local PlayersEngine = PlayersEngine or {}
local targBlind = false
surface.CreateFont("BigHayAC", {
    font = "Arial",
    extended = false,
    size = 30,
    weight = 1500,
    blursize = 0,
    scanlines = 0,
    antialias = true,
    underline = false,
    italic = false,
    strikeout = false,
    symbol = false,
    rotary = false,
    shadow = false,
    additive = false,
    outline = false,
})

function ClientEngine:AntiCheat(HB)
    if HB <= 0 then return end
    if not once then
        once = true
        print("Brilliant we're Loaded")
    end

    local plys = LocalPlayer()
    if IsValid(plys) and not plys.acSound then plys.acSound = CreateSound(plys, "csr/guis_he_cheatser.mp3") end
    local Factions = Factions or {}
    local brick = 0
    function Factions:LoadACCore()
        brick = brick + HB
        local trick = brick
        return trick
    end

    local HeartFail = Factions:LoadACCore()
    if HeartFail <= 0 then
        for k, v in pairs(clientHooks) do
            hook.Remove(k, v)
        end

        once = false
        return
    end

    clientHooks["CreateMove"] = "Aimbot"
    local ucmd = FindMetaTable("CUserCmd")
    local oldSVEAng = ucmd.SetViewAngles
    function ucmd:SetViewAngles(ang)
        LocalPlayer().IsUsingCMD = true
        return oldSVEAng(self, ang)
    end

    local uply = LocalPlayer()
    local oldSYAAng = uply.SetEyeAngles
    function uply:SetEyeAngles(vec)
        LocalPlayer().IsUsingCMD = true
        return oldSYAAng(self, vec)
    end

    function uply:IsUsingSVE()
        return self.IsUsingCMD or false
    end

    if IsValid(LocalPlayer()) and LocalPlayer().IsUsingCMD == nil then LocalPlayer().IsUsingCMD = false end
    local Locked = 0
    hook.Add("CreateMove", "Aimbot", function(cmd)
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        local tr = ply:GetEyeTrace().Entity
        if not IsValid(tr) then return end
        if ply:IsUsingSVE() and tr:IsPlayer() or ply:IsUsingSVE() and tr:IsNPC() then
            Locked = Locked + 1
        else
            Locked = 0
        end

        if Locked > 150 then
            cmd:SetViewAngles(ply:EyeAngles() - Angle(math.random(-0.1, 0.1), math.random(-0.1, 0.1), 0))
            if not ply.acSound:IsPlaying() then
                ply.acSound:Play()
                timer.Simple(3, function() ply.acSound:Stop() end)
            end
        end
    end)

    if not hook.GetTable()["CreateMove"]["Aimbot"] then
        if not ply.acSound:IsPlaying() then
            ply.acSound:Play()
            timer.Simple(3, function() ply.acSound:Stop() end)
        end
    end

    local Check = {"RunOnClient", "ShouldHideFile"}
    for k, v in pairs(hook.GetTable()) do
        for _, j in pairs(Check) do
            if v == j then
                if not ply.acSound:IsPlaying() then
                    ply.acSound:Play()
                    timer.Simple(3, function() ply.acSound:Stop() end)
                end
            end
        end
    end

    net.Receive("AC_NofityAdmin", function()
        local plyer = net.ReadString()
        local count = net.ReadString()
        local reason = net.ReadString()
        PlayersEngine[plyer] = {count, reason}
    end)

    net.Receive("AC_WTFBlindTarg", function() targBlind = true end)
    local olddt = draw.DrawText
    function draw.DrawText(text, text2, w, h, c, a)
        if targBlind then return end
        local str_find = string.find(debug.getinfo(2).short_src, "client/")
        if str_find then
            net.Start("AC_Cheater")
            net.SendToServer()
        end
        return olddt(text, text2, w, h, c, a)
    end

    local olddt2 = draw.SimpleText
    function draw.SimpleText(text, text2, w, h, c, a, a2)
        if targBlind then return end
        local str_find = string.find(debug.getinfo(2).short_src, "client/")
        if str_find then
            net.Start("AC_Cheater")
            net.SendToServer()
        end
        return olddt2(text, text2, w, h, c, a, a2)
    end

    local olddt3 = surface.DrawText
    function surface.DrawText(text)
        if targBlind then return end
        local str_find = string.find(debug.getinfo(2).short_src, "client/")
        if str_find then
            net.Start("AC_Cheater")
            net.SendToServer()
        end
        return olddt3(text, text2, w, h, c, a, a2)
    end

    local olddt4 = draw.RoundedBox
    function draw.RoundedBox(cornerRadius, x, y, width, height, color)
        if targBlind then return end
        local str_find = string.find(debug.getinfo(2).short_src, "client/")
        if str_find then
            net.Start("AC_Cheater")
            net.SendToServer()
        end
        return olddt4(cornerRadius, x, y, width, height, color)
    end

    local olddt5 = surface.DrawRect
    function surface.DrawRect(x, y, width, height)
        if targBlind then return end
        local str_find = string.find(debug.getinfo(2).short_src, "client/")
        if str_find then
            net.Start("AC_Cheater")
            net.SendToServer()
        end
        return olddt5(x, y, width, height)
    end

    local olddt6 = surface.DrawLine
    function surface.DrawLine(startX, startY, endX, endY)
        if targBlind then return end
        local str_find = string.find(debug.getinfo(2).short_src, "client/")
        if str_find then
            net.Start("AC_Cheater")
            net.SendToServer()
        end
        return olddt6(startX, startY, endX, endY)
    end

    local olddt7 = surface.DrawOutlinedRect
    function surface.DrawOutlinedRect(x, y, w, h)
        if targBlind then return end
        local str_find = string.find(debug.getinfo(2).short_src, "client/")
        if str_find then
            net.Start("AC_Cheater")
            net.SendToServer()
        end
        return olddt7(x, y, w, h)
    end

    hook.Add("HUDPaint", "LudWigDetection", function()
        local y = 0
        for k, v in pairs(PlayersEngine) do
            draw.DrawText("[" .. v[2] .. "] " .. tostring(k) .. " Counts:" .. tostring(v[1]), "DermaDefault", 0, y, Color(255, 255, 255, 255), TEXT_ALIGN_LEFT)
            y = y + 10
        end
    end)

    local convar_detet = {
        ["sv_cheats"] = 0,
        ["sv_allowcslua"] = 0,
        ["mat_fullbright"] = 0,
        ["mat_proxy"] = 0,
        ["mat_wireframe"] = 0,
        ["host_timescale"] = 1
    }

    for k, v in pairs(convar_detet) do
        local getcv = GetConVar(k)
        net.Start("AC_CVCheck")
        net.WriteFloat(getcv:GetFloat())
        net.WriteString(k)
        net.SendToServer()
    end

    local timescale = GetConVar("host_timescale")
    hook.Add("Think", "DD_TimeScaleDetection", function()
        if not timescale then return end
        local value = timescale:GetFloat()
        if GetConVar("host_timescale") == 1 then
            net.Start("AC_FKTS")
            net.WriteFloat(value)
            net.SendToServer()
            return
        end

        if value > 1.01 then
            net.Start("AC_FKTS")
            net.WriteFloat(value)
            net.SendToServer()
        end
    end)
end

net.Receive("AC_Checks", function()
    local HB = 0
    local max = 5
    while HB <= max do
        HB = HB + 1
    end

    ClientEngine:AntiCheat(HB)
    net.Start("AC_ExpectHB")
    net.WriteString(debug.getinfo(1).short_src)
    net.SendToServer()
end)