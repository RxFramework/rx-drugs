local StolenDrugs = {}

local function getAvailableDrugs(source)
    local AvailableDrugs = {}
    local Player = RXCore.Functions.GetPlayer(source)

    if not Player then return nil end

    for k in pairs(Config.DrugsPrice) do
        local item = Player.Functions.GetItemByName(k)

        if item then
            AvailableDrugs[#AvailableDrugs + 1] = {
                item = item.name,
                amount = item.amount,
                label = RXCore.Shared.Items[item.name]['label']
            }
        end
    end
    return table.type(AvailableDrugs) ~= 'empty' and AvailableDrugs or nil
end

RXCore.Functions.CreateCallback('rx-drugs:server:cornerselling:getAvailableDrugs', function(source, cb)
    cb(getAvailableDrugs(source))
end)

RegisterNetEvent('rx-drugs:server:giveStealItems', function(drugType, amount)
    local src = source
    local Player = RXCore.Functions.GetPlayer(src)
    if not Player or StolenDrugs == {} then return end
    for k, v in pairs(StolenDrugs) do
        if drugType == v.item and amount == v.amount then
            exports['rx-inventory']:AddItem(src, drugType, amount, false, false, 'rx-drugs:server:giveStealItems')
            table.remove(StolenDrugs, k)
        end
    end
end)

RegisterNetEvent('rx-drugs:server:sellCornerDrugs', function(drugType, amount, price)
    local src = source
    local Player = RXCore.Functions.GetPlayer(src)
    local availableDrugs = getAvailableDrugs(src)
    if not availableDrugs or not Player then return end
    local item = availableDrugs[drugType].item
    local hasItem = Player.Functions.GetItemByName(item)
    if hasItem.amount >= amount then
        TriggerClientEvent('RXCore:Notify', src, Lang:t('success.offer_accepted'), 'success')
        exports['rx-inventory']:RemoveItem(src, item, amount, false, 'rx-drugs:server:sellCornerDrugs')
        Player.Functions.AddMoney('cash', price, 'rx-drugs:server:sellCornerDrugs')
        TriggerClientEvent('rx-inventory:client:ItemBox', src, RXCore.Shared.Items[item], 'remove')
        TriggerClientEvent('rx-drugs:client:refreshAvailableDrugs', src, getAvailableDrugs(src))
    else
        TriggerClientEvent('rx-drugs:client:cornerselling', src)
    end
end)

RegisterNetEvent('rx-drugs:server:robCornerDrugs', function(drugType, amount)
    local src = source
    local Player = RXCore.Functions.GetPlayer(src)
    local availableDrugs = getAvailableDrugs(src)
    if not availableDrugs or not Player then return end
    local item = availableDrugs[drugType].item
    exports['rx-inventory']:RemoveItem(src, item, amount, false, 'rx-drugs:server:robCornerDrugs')
    table.insert(StolenDrugs, { item = item, amount = amount })
    TriggerClientEvent('rx-inventory:client:ItemBox', src, RXCore.Shared.Items[item], 'remove')
    TriggerClientEvent('rx-drugs:client:refreshAvailableDrugs', src, getAvailableDrugs(src))
end)
