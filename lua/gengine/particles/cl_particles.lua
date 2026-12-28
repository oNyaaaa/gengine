-- Client-side effect execution and test command.
Engine_Particles.ClientEffects = Engine_Particles.ClientEffects or {}

function Engine_Particles:Create(name, pos, amount)
    if not self.Config.Enabled then return false end
    if not isstring(name) or not isvector(pos) then return false end

    local effect = self.Effects[name]
    if not isfunction(effect) then return false end

    amount = math.Clamp(tonumber(amount) or self.Config.DefaultAmount, 1, self.Config.MaxAmount)

    effect(pos, amount)
    return true
end

net.Receive("gEngine.Particles", function()
    local name = net.ReadString()
    local pos = net.ReadVector()
    local amount = net.ReadUInt(7)

    -- Validate received values before dispatching an effect.
    if not Engine_Particles.NetworkedEffects[name] then return end
    Engine_Particles:Create(name, pos, amount)
end)

-- Load effect definitions after the shared registration API exists.
include("gengine/particles/effects/cl_sparks.lua")
include("gengine/particles/effects/cl_smoke.lua")
include("gengine/particles/effects/cl_fire.lua")
