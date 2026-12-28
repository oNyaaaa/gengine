-- Rising orange fire wisps.
Engine_Particles:Register("fire", function(pos, amount)
    local emitter = ParticleEmitter(pos)
    if not emitter then return end

    for i = 1, amount do
        local particle = emitter:Add("effects/fire_cloud1", pos + VectorRand() * 5)
        if not particle then continue end

        particle:SetVelocity(VectorRand() * 20 + Vector(0, 0, 65))
        particle:SetGravity(Vector(0, 0, 20))
        particle:SetDieTime(math.Rand(0.4, 1.2))
        particle:SetStartAlpha(220)
        particle:SetEndAlpha(0)
        particle:SetStartSize(math.Rand(10, 18))
        particle:SetEndSize(0)
        particle:SetColor(255, 130, 35)
        particle:SetAirResistance(40)
        particle:SetRoll(math.Rand(0, 360))
        particle:SetRollDelta(math.Rand(-3, 3))
    end

    emitter:Finish()
end)
