local Engine = {}
util.AddNetworkString("AC_Checks")
util.AddNetworkString("AC_ExpectHB")
util.AddNetworkString("AC_NofityAdmin")
util.AddNetworkString("AC_WTFBlindTarg")
util.AddNetworkString("AC_CVCheck")
resource.AddSingleFile("sound/csr/guis_he_cheatser.mp3")
hook.Add("PlayerInitialSpawn", "PLUB", function(ply)
    ply.ExpectedHB = false
    ply.Count = 0
    ply.acSound = CreateSound(ply, "csr/guis_he_cheatser.mp3")
end)

timer.Create("PlHB2", 2, 0, function()
    for k, ply in pairs(player.GetAll()) do
        if IsValid(ply) and ply:IsFullyAuthenticated() then ply.ExpectedHB = false end
    end
end)

timer.Create("PlHB", 5, 0, function()
    for k, ply in pairs(player.GetAll()) do
        if IsValid(ply) and ply:IsFullyAuthenticated() and ply.ExpectedHB == false then
            if not ply.acSound:IsPlaying() then
                ply.acSound:Play()
                timer.Simple(3, function() ply.acSound:Stop() end)
            end

            for k, v in pairs(player.GetAll()) do
                if not v:IsAdmin() then continue end
                net.Start("AC_NofityAdmin")
                net.WriteString(ply:Nick())
                net.WriteString(tostring(ply.Count))
                net.WriteString("[HeartBeat] false")
                net.Send(v)
                net.Start("AC_WTFBlindTarg")
                net.Send(ply)
            end
        end
    end
end)

net.Receive("AC_ExpectHB", function(len, ply)
    -- 
    local tbl = net.ReadString()
    local str_find = string.find(tbl, "gengine/core/cl_dots.lua")
    if str_find then ply.ExpectedHB = true end
end)

function Engine:HeartBeat(max)
    local Pumping = false
    local Pump = 0
    while Pump < max do
        Pump = Pump + 1
        Pumping = Pump >= max and true
    end

    if Pumping then
        net.Start("AC_Checks")
        net.Broadcast()
        return true
    end
    return false
end

local convar_detet = {
    ["sv_cheats"] = 0,
    ["sv_allowcslua"] = 0,
    ["mat_fullbright"] = 0,
    ["mat_proxy"] = 0,
    ["mat_wireframe"] = 0,
    ["host_timescale"] = 1
}

net.Receive("AC_CVCheck", function(len, ply)
    local detection = net.ReadFloat()
    local str = net.ReadString()
    if GetConVar(str):GetFloat() ~= convar_detet[str] then
        if not ply.acSound:IsPlaying() then
            ply.acSound:Play()
            timer.Simple(3, function() ply.acSound:Stop() end)
        end

        for k, v in pairs(player.GetAll()) do
            if not v:IsAdmin() then continue end
            net.Start("AC_NofityAdmin")
            net.WriteString(ply:Nick())
            net.WriteString(tostring(ply.Count))
            net.WriteString("[" .. str .. "] " .. detection)
            net.Send(v)
            net.Start("AC_WTFBlindTarg")
            net.Send(ply)
        end
    end
end)

local ESPConfig = {
    MaxDistance = 10000,
    ViewAngle = 11.5,
    CheckInterval = 0.1,
    TargetCooldown = 1,
    EvidenceThreshold = 10,
    EvidenceDecay = 2,
    ReportCooldown = 30
}

local function NotifyAdmins(ply, evidence)
    if not IsValid(ply) then return end
    net.Start("AC_NofityAdmin")
    net.WriteString(ply:Nick())
    net.WriteString(tostring(math.floor(evidence)))
    net.WriteString("[ESP] Suspicious behaviour")
    net.Broadcast()
end

local function InitializeESP(ply)
    ply.ESPData = {
        Evidence = 0,
        LastReport = 0,
        LastCheck = CurTime(),
        LastScan = 0,
        Targets = {}
    }
end

hook.Add("PlayerInitialSpawn", "AC_ESP_Init", InitializeESP)
hook.Add("PlayerDisconnected", "AC_ESP_Cleanup", function(ply) ply.ESPData = nil end)
hook.Add("SetupMove", "detectesp", function(ply, mv, cmd)
    if not SERVER then return end
    if not IsValid(ply) or not ply:Alive() then return end
    ply.ESPData = ply.ESPData or {
        Evidence = 0,
        LastReport = 0,
        LastCheck = CurTime(),
        LastScan = 0,
        Targets = {}
    }

    local data = ply.ESPData
    local now = CurTime()
    if now - data.LastScan < ESPConfig.CheckInterval then return end
    data.LastScan = now
    local elapsed = now - data.LastCheck
    data.Evidence = math.max(0, data.Evidence - elapsed * ESPConfig.EvidenceDecay)
    data.LastCheck = now
    local eyePos = ply:EyePos()
    local aimDir = mv:GetAngles():Forward()
    local targets = ents.FindInCone(eyePos, aimDir, ESPConfig.MaxDistance, math.cos(math.rad(ESPConfig.ViewAngle)))
    for _, target in ipairs(targets) do
        if not IsValid(target) then continue end
        if not target:IsPlayer() then continue end
        if target == ply or not target:Alive() then continue end
        local targetPos = target:WorldSpaceCenter()
        local tr = util.TraceLine({
            start = eyePos,
            endpos = targetPos,
            filter = ply,
            mask = MASK_VISIBLE
        })

        local visible = not tr.Hit or tr.Entity == target
        local previous = data.Targets[target]
        if not istable(previous) then
            data.Targets[target] = {
                Visible = visible,
                FirstSeen = now,
                LastSeen = now
            }

            continue
        end

        if previous.Visible and not visible then
            target:SetPreventTransmit(ply, false)
            data.Targets[target] = nil
        elseif not previous.Visible and visible then
            target:SetPreventTransmit(ply, true)
        end

        previous.Visible = visible
        previous.LastSeen = now
    end

    for target, info in pairs(data.Targets) do
        if not IsValid(target) then
            data.Targets[target] = nil
        elseif not istable(info) then
            data.Targets[target] = nil
        elseif now - info.LastSeen > 60 then
            data.Targets[target] = nil
        end
    end
end)

hook.Add("EntityFireBullets", "NoRecoil", function(ent, data) data.Spread = data.Spread end)
timer.Create("engine:loop", 1, 0, function()
    -- 
    Engine:HeartBeat(5)
end)
return Engine