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

local StringIsExhast = "sparks"
hook.Add("Think", "flashyengine", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if input.IsKeyDown(KEY_F) and ply:InVehicle() then
        net.Start("engine_Flashy_Send")
        net.SendToServer()
    end

    local Car = ply:GetEyeTrace().Entity
    if not IsValid(Car) or not Car:IsVehicle() and not ply:InVehicle() then return end
    if not ply:KeyDown(IN_SPEED) then return end
    net.Start("engine_speedspark_send")
    net.WriteEntity(Car)
    net.WriteString(StringIsExhast)
    net.SendToServer()
end)

local glowSprite = Material("sprites/light_glow02_add")
hook.Add("PostDrawTranslucentRenderables", "PropGlow", function()
    for ent in pairs(engine_Vec) do
        if not IsValid(ent) then
            engine_Vec[ent] = nil
            continue
        end

        if engine_Vec[ent] then
            local pos = ent:GetPos() - Vector(0, -20, 2)
            render.SetMaterial(glowSprite)
            render.DrawSprite(pos, 450, 180, Color(0, 200, 255, 255))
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

    for k, v in pairs(Car.EngineGlow) do
        local button = SH.Engine:GetButton(scroll)
        button:SetPos(5, 50)
        button:SetSize(50, 50)
        local txt_cex = "Exhast Glow: "
        button:SetClickableText(txt_cex .. v.Name)
        button.DoClick = function(s)
            net.Start("engine_speedspark_send")
            net.WriteEntity(Car)
            net.WriteString(v.Name)
            net.SendToServer()
            StringIsExhast = v.Name
            print(v.Name)
            button:SetClickableText(txt_cex .. v.Name .. " Enabled: " .. v.Name)
        end
    end
end)