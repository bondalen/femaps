<template>
  <q-page class="q-pa-none page-fill column">
    <div ref="mapEl" class="col map-host" />
    <div v-if="status" class="map-status text-caption q-pa-sm bg-white">{{ status }}</div>
  </q-page>
</template>

<script setup lang="ts">
/**
 * Карта на OpenLayers (Canvas), без WebGL.
 * MapLibre отложен: требует GPU/WebGL — на части рабочих станций и в Cursor Browser недоступен.
 */
import { onMounted, onBeforeUnmount, ref } from 'vue';
import Map from 'ol/Map';
import View from 'ol/View';
import TileLayer from 'ol/layer/Tile';
import VectorTileLayer from 'ol/layer/VectorTile';
import OSM from 'ol/source/OSM';
import VectorTileSource from 'ol/source/VectorTile';
import MVT from 'ol/format/MVT';
import { fromLonLat } from 'ol/proj';
import { Stroke, Style } from 'ol/style';

import 'ol/ol.css';

const mapEl = ref<HTMLElement | null>(null);
const status = ref('Загрузка карты…');
let map: Map | null = null;

type MartinCatalog = { tiles?: Record<string, unknown> };
type TileJson = {
  bounds?: [number, number, number, number];
  vector_layers?: Array<{ id: string }>;
};

function pickSourceId(raw: MartinCatalog & Record<string, unknown>): string {
  const bag =
    raw.tiles && typeof raw.tiles === 'object'
      ? (raw.tiles as Record<string, unknown>)
      : raw;
  if ('railways' in bag) return 'railways';
  const keys = Object.keys(bag).filter((k) => k !== 'fonts' && k !== 'sprites');
  if (!keys.length) throw new Error('catalog empty');
  return keys[0];
}

onMounted(async () => {
  if (!mapEl.value) return;

  try {
    const catalogRes = await fetch('/tiles/catalog');
    if (!catalogRes.ok) throw new Error(`catalog HTTP ${catalogRes.status}`);
    const catalog = (await catalogRes.json()) as MartinCatalog & Record<string, unknown>;
    const sourceId = pickSourceId(catalog);

    const metaRes = await fetch(`/tiles/${sourceId}`);
    if (!metaRes.ok) throw new Error(`tilejson HTTP ${metaRes.status}`);
    const meta = (await metaRes.json()) as TileJson;
    const bounds = meta.bounds;

    const centerLonLat = bounds
      ? ([(bounds[0] + bounds[2]) / 2, (bounds[1] + bounds[3]) / 2] as [number, number])
      : ([-0.62, 44.62] as [number, number]);

    map = new Map({
      target: mapEl.value,
      layers: [
        new TileLayer({ source: new OSM() }),
        new VectorTileLayer({
          source: new VectorTileSource({
            format: new MVT(),
            url: `/tiles/${sourceId}/{z}/{x}/{y}`,
            maxZoom: 18
          }),
          style: new Style({
            stroke: new Stroke({ color: '#c2410c', width: 2.5 })
          })
        })
      ],
      view: new View({
        center: fromLonLat(centerLonLat),
        zoom: bounds ? 10 : 5
      })
    });

    if (bounds) {
      const { transformExtent } = await import('ol/proj');
      map.getView().fit(transformExtent(bounds, 'EPSG:4326', 'EPSG:3857'), {
        padding: [40, 40, 40, 40],
        maxZoom: 12,
        duration: 0
      });
    }

    status.value =
      `OpenLayers · слой: ${sourceId}` +
      (bounds ? ` · bounds [${bounds.map((n) => n.toFixed(2)).join(', ')}]` : '') +
      ' · без WebGL';
  } catch (e) {
    status.value = e instanceof Error ? e.message : String(e);
  }
});

onBeforeUnmount(() => {
  map?.setTarget(undefined);
  map = null;
});
</script>

<style scoped>
.map-host {
  min-height: 320px;
  width: 100%;
}
.map-status {
  border-top: 1px solid #e2e8f0;
}
</style>
