-- Short-lived sparks that shoot outward and bounce on the world.
Engine_Particles:Register("sparks", function(pos, amount)
    local emitter = ParticleEmitter(pos)
    if not emitter then return end

    for i = 1, amount do
        local particle = emitter:Add("effects/spark", pos)
        if not particle then continue end

        particle:SetVelocity(VectorRand() * math.Rand(100, 300))
        particle:SetGravity(Vector(0, 0, -600))
        particle:SetDieTime(math.Rand(0.3, 0.8))
        particle:SetStartAlpha(255)
        particle:SetEndAlpha(0)
        particle:SetStartSize(math.Rand(2, 4))
        particle:SetEndSize(0)
        particle:SetColor(255, 190, 80)
        particle:SetAirResistance(80)
        particle:SetBounce(0.4)
        particle:SetCollide(true)
        particle:SetRoll(math.Rand(0, 360))
        particle:SetRollDelta(math.Rand(-5, 5))
    end

    emitter:Finish()
end)
