SH.Deployable = SH.Deployable or {}
local Socket = {
    ["Foundation"] = {Vector(100, 100, 100)}
}

SH.Deployable["Attach_1"] = function(ent, attach) return ent:GetPos() - Socket[attach] end