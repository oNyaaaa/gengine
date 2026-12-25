local Engine = {}
util.AddNetworkString("AC_Checks")
util.AddNetworkString("AC_ExpectHB")
util.AddNetworkString("AC_NofityAdmin")
util.AddNetworkString("AC_WTFBlindTarg")
util.AddNetworkString("AC_CVCheck")
util.AddNetworkString("AC_FKTS")
util.AddNetworkString("AC_Cheater")
resource.AddSingleFile("sound/csr/guis_he_cheatser.mp3")
hook.Add("PlayerInitialSpawn", "PLUB", function(ply)
    ply.ExpectedHB = false
    ply.Count = 0
    ply.HasESP = false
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

net.Receive("AC_CVCheck", function(len, ply)
    local detection = net.ReadFloat()
    local str = net.ReadString()
    if GetConVar(str):GetFloat() ~= detection then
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

net.Receive("AC_Cheater", function(len, ply) ply.HasESP = true end)
hook.Add("SetupMove", "detectesp", function(ply, mv, cmd)
    if not SERVER then return end
    if ply:IsAdmin() then return end
    if not IsValid(ply) or not ply:Alive() then return end
    if not ply.HasESP then return end
    ply.ESPDetected = ply.ESPDetected or {}
    ply.Count = ply.Count or 0
    local eyePos = ply:EyePos()
    local aimDir = mv:GetAngles():Forward()
    -- Find entities inside the viewing cone
    local targets = ents.FindInCone(eyePos, aimDir, 500, math.cos(math.rad(11.5)))
    for _, target in ipairs(targets) do
        if not IsValid(target) then continue end
        if not target:IsPlayer() then continue end
        if target == ply or not target:Alive() then continue end
        local targetPos = target:WorldSpaceCenter()
        local direction = (targetPos - eyePos):GetNormalized()
        -- Confirm target is inside the viewing angle
        local dot = aimDir:Dot(direction)
        if dot > 0.98 then
            local tr = util.TraceLine({
                start = eyePos,
                endpos = targetPos,
                filter = ply,
                mask = MASK_VISIBLE
            })

            local canSeeTarget = tr.Entity == target or not tr.Hit
            if not canSeeTarget then
                local lastDetected = ply.ESPDetected[target] or 0
                if lastDetected < CurTime() then
                    ply.Count = ply.Count + 1
                    ply.ESPDetected[target] = CurTime() + 1
                    if ply.Count >= 10 then
                        util.ScreenShake(ply:GetPos(), 5, 5, 10, 5000)
                        for _, admin in ipairs(player.GetAll()) do
                            if not admin:IsAdmin() then continue end
                            net.Start("AC_NofityAdmin")
                            net.WriteString(ply:Nick())
                            net.WriteString(tostring(ply.Count))
                            net.WriteString("[ESP] false")
                            net.Send(admin)
                        end

                        net.Start("AC_WTFBlindTarg")
                        net.Send(ply)
                    end
                end
            end
        end
    end
end)

net.Receive("AC_FKTS", function(len, ply)
    if not IsValid(ply) or not ply:Alive() then return end
    local nf = net.ReadFloat()
    if ply:InVehicle() then return end
    local speed = ply:GetVelocity():Length2D()
    if not ply.rs then
        ply.rs = ply:GetRunSpeed()
        ply.ws = ply:GetWalkSpeed()
    end

    if GetConVar("host_timescale"):GetFloat() == 1 then
        ply:SetRunSpeed(ply.rs)
        ply:SetWalkSpeed(ply.ws)
        return
    end

    if speed > ply:GetMaxSpeed() then
        ply:SetRunSpeed(ply.rs / nf)
        ply:SetWalkSpeed(ply.ws / nf)
    end
end)

hook.Add("EntityFireBullets", "NoRecoil", function(ent, data) data.Spread = data.Spread end)
timer.Create("engine:loop", 1, 0, function()
    -- 
    Engine:HeartBeat(5)
end)
return Engine