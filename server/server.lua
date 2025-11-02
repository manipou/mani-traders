local Traders = {}

lib.locale()

exports('RegisterTrader', function(Name, Items)
    if Traders[Name] then lib.print.info(('[Trader] Overwriting Trader: %s'):format(Name)) end

    Traders[Name] = Items
end)

exports('GetTraders', function() return Traders end)
exports('GetTrader', function(Name) return Traders[Name] end)
lib.callback.register('mani-traders:server:GetTrader', function(Source, Name) return Traders[Name] end)

lib.callback.register('mani-traders:server:SellItem', function(Source, Data)
    local Item = Data.Item
    local Trader = Traders[Data.Trader]
    local Amount = Data.Amount

    if not Trader then return false end

    for i = 1, #Trader.Items do
        if Trader.Items[i].Item == Item.Item then

            local TraderItem = Trader.Items[i]

            if not exports['mani-bridge']:RemoveItem(Source, Item.Item, Amount) then return false end

            if Trader.Currency.Type == 'Item' then
                exports['mani-bridge']:AddItem(Source, Trader.Currency.Value, TraderItem.Price * Amount)
            else
                exports['mani-bridge']:AddMoney(Source, Trader.Currency.Value, TraderItem.Price * Amount)
            end

            return true
        end
    end

    return false
end)