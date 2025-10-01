-- Scoreboard NOVA

local sbFrame
local logo = Material("nova/nova_icon_512.png", "smooth")

-- Цвета
local colors = {
    bg        = Color(20,20,20,230),
    header    = Color(15,15,15,240),
    text      = Color(255,255,255),
    subtext   = Color(200,200,200),
    line      = Color(200,50,50,200),
    row_bg    = Color(50,50,50,200)
}

-- Цвета должностей
local jobColors = {
    ["Машинист"]   = Color(0,200,0),
    ["Диспетчер"]  = Color(0,150,255),
    ["Инженер"]    = Color(255,200,0),
    ["Пассажир"]   = Color(200,200,200)
}

-- Шрифты
surface.CreateFont("NOVA_Header", { font="Roboto", size=32, weight=800 })
surface.CreateFont("NOVA_Col",    { font="Roboto", size=18, weight=600 })
surface.CreateFont("NOVA_Cell",   { font="Roboto", size=20, weight=500 })

-- Создание окна
local function OpenScoreboard()
    if IsValid(sbFrame) then sbFrame:Remove() end

    sbFrame = vgui.Create("DFrame")
    sbFrame:SetSize(ScrW() * 0.9, ScrH() * 0.66) -- ширина 90%, высота 2/3
    sbFrame:Center()
    sbFrame:MakePopup()
    sbFrame:SetTitle("")
    sbFrame:ShowCloseButton(false)
    sbFrame:SetDraggable(false)
    sbFrame:SetKeyboardInputEnabled(false)

    function sbFrame:Paint(w,h)
        surface.SetDrawColor(colors.bg)
        surface.DrawRect(0,0,w,h)
    end

    -- Header
    sbFrame.Header = vgui.Create("Panel", sbFrame)
    sbFrame.Header:Dock(TOP)
    sbFrame.Header:SetTall(70)
    function sbFrame.Header:Paint(w,h)
        surface.SetDrawColor(colors.header)
        surface.DrawRect(0,0,w,h)

        if logo then
            surface.SetMaterial(logo)
            surface.SetDrawColor(255,255,255,255)
            surface.DrawTexturedRect(10, 10, 48, 48)
        end

        draw.SimpleText("NOVA", "NOVA_Header", 70, h/2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(os.date("%H:%M:%S %d.%m.%Y"), "NOVA_Col", w-20, h/2, colors.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    -- Колонки
    sbFrame.Columns = vgui.Create("Panel", sbFrame)
    sbFrame.Columns:Dock(TOP)
    sbFrame.Columns:SetTall(30)
    function sbFrame.Columns:Paint(w,h)
        draw.SimpleText("НИКНЕЙМ", "NOVA_Col", 70, h/2, colors.subtext, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("ДОЛЖНОСТЬ", "NOVA_Col", w*0.2, h/2, colors.subtext, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("СТАЖ", "NOVA_Col", w*0.32, h/2, colors.subtext, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("СОСТАВ", "NOVA_Col", w*0.45, h/2, colors.subtext, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("МАРШРУТ", "NOVA_Col", w*0.6, h/2, colors.subtext, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("ВАГОНЫ", "NOVA_Col", w*0.72, h/2, colors.subtext, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("МЕСТОПОЛОЖЕНИЕ", "NOVA_Col", w*0.85, h/2, colors.subtext, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("ПИНГ", "NOVA_Col", w-40, h/2, colors.subtext, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        surface.SetDrawColor(colors.line)
        surface.DrawRect(0,h-2,w,2)
    end

    -- Scroll
    local scroll = vgui.Create("DScrollPanel", sbFrame)
    scroll:Dock(FILL)

    for _, ply in ipairs(player.GetAll()) do
        local row = vgui.Create("DPanel", scroll)
        row:Dock(TOP)
        row:SetTall(40)
        row:DockMargin(0,0,0,2)

        function row:Paint(w,h)
            surface.SetDrawColor(colors.row_bg)
            surface.DrawRect(0,0,w,h)

            if not IsValid(row.Avatar) then
                row.Avatar = vgui.Create("AvatarImage", row)
                row.Avatar:SetSize(32,32)
                row.Avatar:SetPlayer(ply, 32)
                row.Avatar:SetPos(5,4)
            end

            draw.SimpleText(ply:Nick(), "NOVA_Cell", 45, h/2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            -- должность
            local job = ply:GetNWString("Job", "—")
            local jobColor = jobColors[job] or colors.text
            draw.SimpleText(job, "NOVA_Cell", w*0.2, h/2, jobColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- стаж
            local hours = ply:GetNWInt("Playtime", 0)
            local hoursText = (hours > 0) and (hours .. " ч") or "—"
            draw.SimpleText(hoursText, "NOVA_Cell", w*0.32, h/2, colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- состав
            local consist = ply:GetNWString("Consist", "—")
            draw.SimpleText(consist, "NOVA_Cell", w*0.45, h/2, colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- маршрут
            local route = ply:GetNWString("Route", "—")
            draw.SimpleText(route, "NOVA_Cell", w*0.6, h/2, colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- вагоны
            local wagons = ply:GetNWInt("Wagons", 0)
            local wagonsText = (wagons > 0) and tostring(wagons) or "—"
            draw.SimpleText(wagonsText, "NOVA_Cell", w*0.72, h/2, colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- местоположение
            local loc = ply:GetNWString("Location", "—")
            draw.SimpleText(loc, "NOVA_Cell", w*0.85, h/2, colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- пинг
            draw.SimpleText(ply:Ping(), "NOVA_Cell", w-40, h/2, colors.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    -- Footer
    sbFrame.Footer = vgui.Create("Panel", sbFrame)
    sbFrame.Footer:Dock(BOTTOM)
    sbFrame.Footer:SetTall(30)
    function sbFrame.Footer:Paint(w,h)
        surface.SetDrawColor(255,255,255,40)
        surface.DrawRect(0,0,w,1)
        draw.SimpleText(game.GetMap().."  |  Игроков: "..#player.GetAll().."/"..game.MaxPlayers(),
            "NOVA_Col", 10, h/2, colors.subtext, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

local function CloseScoreboard()
    if IsValid(sbFrame) then sbFrame:Remove() end
end

hook.Add("ScoreboardShow", "NOVA_SB_Open", function()
    OpenScoreboard()
    return true
end)
hook.Add("ScoreboardHide", "NOVA_SB_Close", function()
    CloseScoreboard()
    return true
end)