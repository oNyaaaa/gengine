-- Server-side network sender.
util.AddNetworkString("gEngine.Particles")

-- Send a registered, whitelisted visual effect to clients near a position.
-- Pass nil as recipients to use the position's PVS.
function Engine_Particles:Emit(name, pos, amount, recipients)
    if not self.Config.Enabled then return false end
    if not isstring(name) or not self.NetworkedEffects[name] then return false end
    if not isvector(pos) then return false end

    amount = math.Clamp(tonumber(amount) or self.Config.DefaultAmount, 1, self.Config.MaxAmount)

    net.Start("gEngine.Particles")
        net.WriteString(name)
        net.WriteVector(pos)
        net.WriteUInt(amount, 7)

    if istable(recipients) then
        net.Send(recipients)
    else
        net.SendPVS(pos)
    end

    return true
end
