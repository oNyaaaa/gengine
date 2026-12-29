local engine_Vec = {}
net.Receive("engine_meshy", function()
    local ent = net.ReadEntity()
    local bool = net.ReadBool()
    if not IsValid(ent) then return end
    engine_Vec[ent] = bool
end)

net.Receive("engine_flashy", function()
    local bool = net.ReadBool()
    if bool then
        local dlight = DynamicLight(LocalPlayer():EntIndex())
        if dlight then
            dlight.pos = LocalPlayer():GetShootPos()
            dlight.r = 255
            dlight.g = 255
            dlight.b = 255
            dlight.brightness = 4
            dlight.decay = 1000
            dlight.size = 256
            dlight.dietime = CurTime() + 1
        end
    end
end)

net.Receive("engine_speedspark", function()
    local Car = net.ReadEntity()
    local eff = net.ReadString()
    local pos = Car:LocalToWorld(Vector(0, -110, 20))
    Engine_Particles:Create(eff, pos, 12)
end)

local ScreenBlur = false
hook.Add("RenderScreenspaceEffects", "PostProcessingExample", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local Car = ply:GetEyeTrace().Entity
    if ScreenBlur and IsValid(Car) and Car:IsVehicle() and ply:KeyDown(IN_SPEED) and ply:InVehicle() then DrawMotionBlur(0.2, 0.8, 0.01) end
end)

local StringIsExhast = "sparks"
hook.Add("Think", "flashyengine", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if input.IsKeyDown(KEY_F) and ply:InVehicle() then
        net.Start("engine_Flashy_Send")
        net.SendToServer()
    end

    local Car = ply:GetEyeTrace().Entity
    if IsValid(Car) and Car:IsVehicle() and ply:KeyDown(IN_SPEED) and ply:InVehicle() then
        net.Start("engine_speedspark_send")
        net.WriteEntity(Car)
        net.WriteString(StringIsExhast)
        net.SendToServer()
    end
end)

Engine_Particles:Register("glow_under", function(pos, amount)
    local emitter = ParticleEmitter(pos)
    if not emitter then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local Car = ply:GetEyeTrace().Entity
    for i = 1, amount do
        local ang = Car:GetAngles()
        local offset = ang:Forward() * math.Rand(-20, 20) + ang:Right() * math.Rand(-65, 65) + ang:Up() * -2
        local particle = emitter:Add("sprites/light_glow02_add", pos + offset)
        if not particle then continue end
        particle:SetVelocity(Vector(0, 0, 2))
        particle:SetGravity(Vector(0, 0, 0))
        particle:SetDieTime(0.015)
        particle:SetStartAlpha(180)
        particle:SetEndAlpha(0)
        particle:SetStartSize(math.Rand(20, 35))
        particle:SetEndSize(math.Rand(35, 50))
        particle:SetColor(0, 200, 255)
        particle:SetAirResistance(0)
        particle:SetRoll(math.Rand(0, 360))
        particle:SetRollDelta(0)
    end

    emitter:Finish()
end)

hook.Add("PostDrawTranslucentRenderables", "PropGlow", function()
    for ent in pairs(engine_Vec) do
        if not IsValid(ent) then
            engine_Vec[ent] = nil
            continue
        end

        if engine_Vec[ent] then
            local pos = ent:LocalToWorld(Vector(0, -20, 2))
            Engine_Particles:Create("glow_under", pos, 100, ent)
        end
    end
end)

concommand.Add("engine_pimpmyride", function(ply, cmd, args)
    local Car = ply:GetEyeTrace().Entity
    if not IsValid(Car) then return end
    if not Car:IsVehicle() then return end
    if not Car.EngineCombine then
        Car.EngineCombine = {
            {
                Name = "Glow",
                Enable = false
            }
        }

        Car.EngineGlow = {
            {
                Name = "fire",
                Enable = false
            },
            {
                Name = "smoke",
                Enable = false
            },
            {
                Name = "sparks",
                Enable = false
            },
        }
    end

    local frame = SH.Engine:GetFrame()
    frame:SetSize(500, 500)
    frame:SetTitles("Engine - Pimp My Ride")
    frame:MakePopup()
    local scroll = SH.Engine:GetScroll(frame)
    for k, v in pairs(Car.EngineCombine) do
        local button = SH.Engine:GetButton(scroll)
        button:SetPos(5, 50)
        button:SetSize(50, 50)
        local txt_cex = "Car Glow: "
        button:SetClickableText(txt_cex .. v.Name .. " - " .. tostring(v.Enable))
        button.DoClick = function(s)
            v.Enable = not v.Enable
            net.Start("engine_glow")
            net.WriteBool(v.Enable)
            net.SendToServer()
            button:SetClickableText(txt_cex .. v.Name .. " - " .. tostring(v.Enable))
        end
    end

    local button = SH.Engine:GetButton(scroll)
    button:SetPos(5, 50)
    button:SetSize(50, 50)
    local txt_cex = "Exhast Glow: "
    button:SetClickableText(txt_cex .. StringIsExhast)
    button.DoClick = function(s)
        local menu = DermaMenu()
        for k, v in pairs(Car.EngineGlow) do
            menu:AddOption(v.Name, function()
                net.Start("engine_speedspark_send")
                net.WriteEntity(Car)
                net.WriteString(v.Name)
                net.SendToServer()
                StringIsExhast = v.Name
                button:SetClickableText(txt_cex .. StringIsExhast)
            end)
        end

        menu:AddOption("None", function()
            net.Start("engine_speedspark_send")
            net.WriteEntity(Car)
            net.WriteString("none")
            net.SendToServer()
            StringIsExhast = "none"
        end)

        menu:Open()
    end

    local button2 = SH.Engine:GetButton(scroll)
    button2:SetPos(5, 50)
    button2:SetSize(50, 50)
    local txt_cex2 = "Visual ScreenBlur: "
    button2:SetClickableText(txt_cex2 .. tostring(ScreenBlur))
    button2.DoClick = function(s)
        ScreenBlur = not ScreenBlur
        button2:SetClickableText(txt_cex2 .. tostring(ScreenBlur))
    end
end)