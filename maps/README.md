# Каталог `maps/`

Рабочие геоданные и пилоты оцифровки. Крупные растры в git **не** кладём (см. корневой `.gitignore`).

| Подкаталог | Роль |
|------------|------|
| `rastr/` | Исходные растры листов (локально; в git только `.gitkeep`) |
| `georef/` | Привязка / GeoTIFF; в git — sidecar `.points` / `.xml` / `.prj` |
| `mosaic/` | Мозаики (локально) |
| `pilot/` | Пилоты извлечения (color_mask gpkg, отчёты) |
| `projects/001/` | QGIS-проект пилота железных дорог (`001.qgz`, shapefile, mask gpkg) |

Скрипты пилота: [`scripts/pilot/`](../scripts/pilot/).  
SQL railways: [`scripts/sql/maps/`](../scripts/sql/maps/).  
Цель проекта: [`docs/PROJECT.md`](../docs/PROJECT.md).
