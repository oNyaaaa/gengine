-- Shared API and configuration.
Engine_Particles = Engine_Particles or {}

Engine_Particles.Config = Engine_Particles.Config or {
    Enabled = true,
    DefaultAmount = 8,
    MaxAmount = 64,
    MaxMessageLength = 128
}

-- Only effects listed here can be triggered over the network.
Engine_Particles.NetworkedEffects = {
    sparks = true,
    smoke = true,
    fire = true
}

Engine_Particles.Effects = Engine_Particles.Effects or {}

function Engine_Particles:Register(name, callback)
    if not isstring(name) or name == "" then return false end
    if not isfunction(callback) then return false end

    self.Effects[name] = callback
    return true
end
