local Config = lib.load('config')

lib.locale()

exports('OpenTrade', function(Name)
    if not Name then return end
    local Trader = lib.callback.await('mani-traders:server:GetTrader', false, Name)
    if not Trader then return end

    Trader.Name = Name

    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'OpenTrader',
        data = Trader
    })
end)

RegisterNUICallback('HideUI', function(_, cb)
    cb({})
    SetNuiFocus(false, false)
end)

RegisterNUICallback('HaveItem', function(Data, cb)
    local ItemCount = exports['mani-bridge']:inventorySearch('count', Data.Item)
    if ItemCount <= 0 then cb({ Success = false }) return end

    cb({ Success = true, Amount = ItemCount })
end)

RegisterNUICallback('SellItem', function(Data, cb)
    local Success, Error = lib.callback.await('mani-traders:server:SellItem', false, Data)

    if Success then
        exports['mani-bridge']:Notify(locale('Notify.Success'), locale('Notify.ItemSold', Data.Item.Label, Data.Item.Price * Data.Amount), 'success')
    else
        exports['mani-bridge']:Notify(locale('Notify.Error'), locale('Notify.SomethingWentWrong'), 'error')
    end

    cb({ Success = Success })
end)

CreateThread(function()
    Wait(100)

    SendNUIMessage({
        action = 'InitializeConfig',
        data = {
            Config = Config,
            Locale = lib.getLocales()
        }
    })
end)
