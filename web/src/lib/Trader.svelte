<script lang="ts">
    import { visibilityStore as visibility, Trader, Config, Locale } from "$lib/stores/VisibilityStore";
    import { fetchNui } from "$lib/utils/fetchNui";

    // Credit to AI for the Typescript and some of the html

    let SellingProgress: Record<string, number> = {};

    function CloseUI() {
        fetchNui('HideUI')
        visibility.hide()
    }

    function FormatCurrency(value: number): string {
        const { Symbol, Position, Separator } = $Config.Currency;
        const formattedValue = Separator ? value.toLocaleString() : value.toString();
         
        return Position === 'before'
            ? `${Symbol} ${formattedValue}`
            : `${formattedValue} ${Symbol}`;
    }

    function SellItem(Item: { Item: string; Label: string; Price: number; Time: number }) {
        if (Object.keys(SellingProgress).length > 0 || SellingProgress[Item.Item] !== undefined) return;
         
        fetchNui('HaveItem', Item)
            .then((Data) => {
                if (Data.Success) {
                    SellingProgress[Item.Item] = 0;
                    const StartTime = Date.now();
                    const Duration = Item.Time * Data.Amount;
                    const Interval = setInterval(() => {
                        const Elapsed = Date.now() - StartTime;
                        let Progress = (Elapsed / Duration) * 100;
                        SellingProgress[Item.Item] = Math.min(Progress, 100);
                        if (Progress >= 100) {
                            clearInterval(Interval);
                            delete SellingProgress[Item.Item];
                            fetchNui('SellItem', { Item: Item, Amount: Data.Amount, Trader: $Trader.Name })
                        }
                    }, 16);
                }
            })
    }

    function SellAll() {
        (async () => {
            for (const Item of $Trader.Items) {
                const Data = await fetchNui('HaveItem', Item);
                if (!Data.Success) continue;
                SellingProgress[Item.Item] = 0;
                const StartTime = Date.now();
                const Duration = Item.Time * Data.Amount;
                await new Promise((resolve) => {
                    const Interval = setInterval(() => {
                        const Elapsed = Date.now() - StartTime;
                        let Progress = (Elapsed / Duration) * 100;
                        SellingProgress[Item.Item] = Math.min(Progress, 100);
                        if (Progress >= 100) {
                            clearInterval(Interval);
                            delete SellingProgress[Item.Item];
                            fetchNui('SellItem', { Item: Item, Amount: Data.Amount, Trader: $Trader.Name });
                            resolve();
                        }
                    }, 16);
                });
            }
        })();
    }
</script>
<div class="fixed inset-0 flex items-center justify-center bg-black bg-opacity-50 select-none">
    <div class="w-[400px] h-[700px] bg-[#121212] rounded-md shadow-2xl flex flex-col overflow-hidden border border-[#333333]">
        <header class="bg-[#1a1a1a] border-b border-[#333333] px-4 py-3 flex justify-between items-center">
            <div class="flex items-center">
                <h1 class="text-white font-medium">{$Trader.Label}</h1>
            </div>
            <div class="flex items-center gap-4">
                <button onclick={CloseUI} class="text-gray-400 hover:text-white">
                    <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
                </button>
            </div>
        </header>

        <div class="flex-1 overflow-y-auto p-4 hide-scrollbar">
            {#each $Trader.Items as Item (Item.Item)}
                <div class="py-2 border-b border-[#333333] last:border-b-0">
                    <div class="flex items-center justify-between gap-3 mb-2">
                        <div class="w-16 h-16 bg-[#252525] rounded-md mr-3 flex items-center justify-center overflow-hidden flex-shrink-0">
                            <img src={$Config.ImageUrl + Item.Item + '.png'} class="max-w-[90%] max-h-[90%] object-contain" />
                        </div>
                        <div class="flex-1">
                            <p class="text-white text-sm font-medium">{Item.Label}</p>
                        </div>
                        <div class="text-right">
                            <p class="text-blue-400 text-sm font-medium">{FormatCurrency(Item.Price)}</p>
                        </div>
                        <button onclick={() => SellItem(Item)} class="bg-blue-500 hover:bg-blue-400 text-white px-4 py-1 rounded text-sm transition-colors">
                            {$Locale.Sell}
                        </button>
                    </div>
                    {#if SellingProgress[Item.Item] !== undefined}
                        <div class="w-full bg-gray-700 rounded-full h-1 mt-1">
                            <div
                                class="bg-blue-500 h-1 rounded-full"
                                style="width: {SellingProgress[Item.Item]}%"
                            ></div>
                        </div>
                    {/if}
                </div>
            {/each}
        </div>

        <div class="bg-[#222222] px-3 py-3 border-t border-[#333333]">
            <button onclick={SellAll} class="w-full bg-blue-500 hover:bg-blue-400 text-white py-2 rounded text-sm font-medium transition-colors">
                {$Locale.SellEverything}
            </button>
        </div>
    </div>
</div>

<style>
    .hide-scrollbar::-webkit-scrollbar {
        display: none;
    }
   
    .hide-scrollbar {
        -ms-overflow-style: none;
        scrollbar-width: none;
    }
   
    .percentage-text {
        transition: all 0.5s ease-out;
    }
   
    * {
        user-select: none;
        -webkit-user-select: none;
        -moz-user-select: none;
        -ms-user-select: none;
    }
</style>