util.AddNetworkString("engine_meshy")
util.AddNetworkString("engine_Flashy_Send")
util.AddNetworkString("engine_flashy")
util.AddNetworkString("engine_glow")
net.Receive("engine_glow", function(len, ply)
    if not IsValid(ply) then return end
    local tr = ply:GetEyeTrace()
    if not tr.Entity:IsVehicle() then return end
    local nb = net.ReadBool()
    net.Start("engine_meshy")
    net.WriteEntity(tr.Entity)
    net.WriteBool(nb)
    net.Broadcast()
end)

net.Receive("engine_Flashy_Send", function(len, ply)
    if not IsValid(ply) then return end
    local tr = ply:GetEyeTrace()
    if not tr.Entity:IsVehicle() then return end
    ply.igniteFlash = not ply.igniteFlash
    net.Start("engine_flashy")
    net.WriteBool(ply.igniteFlash)
    net.Broadcast()
end)