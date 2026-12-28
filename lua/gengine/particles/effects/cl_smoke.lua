-- Expanding, slowly rising smoke.
Engine_Particles:Register("smoke", function(pos, amount)
    local emitter = ParticleEmitter(pos)
    if not emitter then return end

    for i = 1, amount do
        local particle = emitter:Add("particle/particle_smokegrenade", pos + VectorRand() * 4)
        if not particle then continue end

        particle:SetVelocity(VectorRand() * 15 + Vector(0, 0, 35))
        particle:SetGravity(Vector(0, 0, 15))
        particle:SetDieTime(math.Rand(2, 4))
        particle:SetStartAlpha(100)
        particle:SetEndAlpha(0)
        particle:SetStartSize(math.Rand(12, 20))
        particle:SetEndSize(math.Rand(45, 70))
        particle:SetColor(120, 120, 120)
        particle:SetAirResistance(30)
        particle:SetRoll(math.Rand(0, 360))
        particle:SetRollDelta(math.Rand(-1, 1))
    end

    emitter:Finish()
end)
