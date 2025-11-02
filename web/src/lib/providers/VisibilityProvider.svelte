<script lang="ts">
	import { onMount } from "svelte";
	import { visibilityStore as visibility, Trader, Config, Locale } from "$lib/stores/VisibilityStore";
	import { useNuiEvent } from "$lib/hooks/useNuiEvent";
	import { fetchNui } from "$lib/utils/fetchNui";

	onMount(() => {
		const keyHandler = (e: KeyboardEvent) => {
			if ($visibility && e.code === "Escape") {
				fetchNui("HideUI");
				visibility.hide();
			}
		};

		window.addEventListener("keydown", keyHandler);
		return () => window.removeEventListener("keydown", keyHandler);
	});

	useNuiEvent("OpenTrader", (Data: { Items: any; Label: string }) => {
		visibility.show();
		Trader.set(Data)
	});

	useNuiEvent("InitializeConfig", (Data: { Config: any; Locale: any }) => {
		Config.set(Data.Config)
		Locale.set(Data.Locale)
	});

	useNuiEvent("HideUI", () => {
		visibility.hide();
	});
</script>

{#if $visibility}
	<slot />
{/if}
