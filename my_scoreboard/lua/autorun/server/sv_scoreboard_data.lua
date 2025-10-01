-- NOVA Scoreboard: серверная логика (с нормальными названиями составов)

-- Словарь для перевода классов в названия
local TrainNames = {
    ["gmod_subway_81-717_mvm"]   = "81-717",
    ["gmod_subway_81-717_lvz"]   = "81-717 (ЛВЗ)",
    ["gmod_subway_81-718"]       = "81-718",
    ["gmod_subway_81-720"]       = "81-720 Яуза",
    ["gmod_subway_ezh3"]         = "Еж3",
    ["gmod_subway_em508t"]       = "Ем-508Т",
    ["gmod_subway_ezh"]          = "Еж",
    ["gmod_subway_ema"]          = "Ема",
    ["gmod_subway_81-722"]       = "81-722 Юбилейный",
    ["gmod_subway_81-760"]       = "81-760 Ока",
    ["gmod_subway_81-765"]       = "81-765 Москва",
    ["gmod_subway_81-540"]       = "81-540",
    ["gmod_subway_81-541"]       = "81-541",
    ["gmod_subway_81-553"]       = "81-553",
    ["gmod_subway_81-554"]       = "81-554",
}

-- Функция перевода класса в название
local function GetTrainName(ent)
    local class = ent:GetClass()
    if TrainNames[class] then
        return TrainNames[class]
    end
    return ent.TrainName or class or "Поезд"
end

-- При спавне состава
hook.Add("MetrostroiTrainSpawn", "NOVA_UpdateConsistData", function(ply, train)
    if not IsValid(ply) or not IsValid(train) then return end

    -- Название состава
    local consistName = GetTrainName(train)
    ply:SetNWString("Consist", consistName)

    -- Количество вагонов
    local wagons = 1
    if train.WagonList and istable(train.WagonList) then
        wagons = #train.WagonList
    elseif train.Wagons and istable(train.Wagons) then
        wagons = #train.Wagons
    end
    ply:SetNWInt("Wagons", wagons)

    -- Номер маршрута
    local route = train.RouteNumber or "—"
    ply:SetNWString("Route", tostring(route))
end)

-- Периодическое обновление
timer.Create("NOVA_UpdateData", 5, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        local foundTrain
        for _, ent in ipairs(ents.FindByClass("gmod_subway_*")) do
            if ent.GetDriver and ent:GetDriver() == ply then
                foundTrain = ent
                break
            end
        end

        if IsValid(foundTrain) then
            -- Название состава
            local consistName = GetTrainName(foundTrain)
            ply:SetNWString("Consist", consistName)

            -- Количество вагонов
            local wagons = 1
            if foundTrain.WagonList and istable(foundTrain.WagonList) then
                wagons = #foundTrain.WagonList
            elseif foundTrain.Wagons and istable(foundTrain.Wagons) then
                wagons = #foundTrain.Wagons
            end
            ply:SetNWInt("Wagons", wagons)

            -- Номер маршрута
            local route = foundTrain.RouteNumber or "—"
            ply:SetNWString("Route", tostring(route))

            -- Ближайшая станция
            local pos = foundTrain:GetPos()
            local nearestStation = "Неизвестно"
            local minDist = math.huge

            if Metrostroi and Metrostroi.Stations then
                for id, st in pairs(Metrostroi.Stations) do
                    if st.pos then
                        local dist = pos:Distance(st.pos)
                        if dist < minDist then
                            minDist = dist
                            nearestStation = st.names and st.names[1] or ("Станция " .. id)
                        end
                    end
                end
            end
            ply:SetNWString("Location", nearestStation)
        else
            ply:SetNWString("Consist", "—")
            ply:SetNWInt("Wagons", 0)
            ply:SetNWString("Route", "—")
            ply:SetNWString("Location", "—")
        end
    end
end)