local PANEL = {}
surface.CreateFont("Library_onyaaa", {
    font = "Roboto",
    size = 26,
    weight = 180
})

function PANEL:Init()
    self.Panel = vgui.Create("Panel", self)
    self.Panel:Dock(TOP)
    self.Panel:SetTall(40)
    self.Panel.Paint = function(s, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(64, 64, 64, 255))
        draw.DrawText(self.TextTitle or "", "Library_onyaaa", w * 0.28, 0, color_white, TEXT_ALIGN_LEFT)
    end

    self:SetTitle("")
    self:SetPos(100, 100)
    self:SetSize(ScrW() - 200, 10)
end

function PANEL:SetTitles(txt)
    self.TextTitle = txt
end

function PANEL:Paint(w, h)
    draw.RoundedBox(0, 0, 0, w, h, Color(64, 64, 64, 255))
end

vgui.Register("engine_frame", PANEL, "DFrame")
function SH.Engine:GetFrame()
    return vgui.Create("engine_frame")
end