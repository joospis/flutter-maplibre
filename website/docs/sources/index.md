---
title: 'Sources'
description: 'The data sources that style layers draw on the map.'
icon: lucide/database
---

# Sources

A source holds data for the map, and [style layers](../style-layers/index.md)
draw it. Several layers can use the same source, for example a fill and a line
layer for the areas and outlines of the same polygons.

| Source                                                     | Data                                                  | Shown by                          |
|------------------------------------------------------------|-------------------------------------------------------|-----------------------------------|
| [`GeoJsonSource`](geojson.md)                              | Points, lines and polygons, optionally clustered      | Circle, fill, heatmap, line, symbol layers |
| [`VectorSource`](tiles.md#vector-tiles)                    | Vector tiles (MVT or MLT), also from PMTiles and MBTiles | Circle, fill, heatmap, line, symbol layers |
| [`RasterSource`](tiles.md#raster-tiles)                    | Image tiles, such as satellite imagery                | Raster layer                      |
| [`RasterDemSource`](tiles.md#raster-dem-tiles)             | Elevation tiles                                       | Hillshade and color relief layers |
| [`ImageSource`](media.md#image)                            | One image at four coordinates                         | Raster layer                      |
| [`VideoSource`](media.md#video)                            | One video at four coordinates, only on web            | Raster layer                      |

Every source has a named constructor for its input, such as
`GeoJsonSource.url` and `GeoJsonSource.data`. Add sources once the style has
loaded:

```dart
MapLibreMap(
  onStyleLoaded: (style) async {
    await style.sources.add(
      const VectorSource.url(id: 'roads', url: 'https://example.com/tiles.json'),
    );
  },
)
```

## Read and update sources

`style.sources` holds the sources of the style. It reads synchronously, and is
filled once the style has loaded. Sources are immutable, so an update replaces
the object:

```dart
final source = style.sources['points'];

await style.sources.updateGeoJsonData('points', .text(geoJsonString));
await style.sources.updateGeoJsonUrl('points', 'https://example.com/data.geojson');
await style.sources.updateImageCoordinates('radar', coordinates);
await style.sources.updateTiles('roads', ['https://example.com/{z}/{x}/{y}.pbf']);
await style.sources.updateTileJsonUrl('roads', 'https://example.com/tiles.json');
await style.sources.remove('points');
```

See [GeoJSON](geojson.md#update-the-data) and [Tiles](tiles.md) for what the
updates do.

## Source types of your own

`MapLibreRegistry.onBuild` adds source types to the built-in ones, such as a
source whose tiles native code of your app makes instead of a server. It gets
the raw handle of a registry builder of the C library, on which native code
registers its types with `mln_registry_builder_register_source_type`, before
the callback returns. Set it before the first map or `OfflineManager` starts:

```dart
void main() {
  MapLibreRegistry.onBuild = (builder) => registerTileSources(builder);
  runApp(const MyApp());
}
```

It is called once, and every map shares the registry. A style names the type
of a registered source in its `type`, and can give the source fields of its
own, which reach the native code with each tile request:

```json
"sources": {
  "contours": { "type": "my-contours", "unit": "ft" }
}
```

`style.sources` reads such a source as a plain `Source`. When what the native
code answers changes, such as a setting its tiles depend on,
`style.sources.invalidateTiles('contours')` makes the map drop the source's
tiles and ask for them again. Not on web, where the callback is never called
and `invalidateTiles` throws an `UnsupportedError`.
