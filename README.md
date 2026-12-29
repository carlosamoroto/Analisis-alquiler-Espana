# Análisis del alquiler en España (2011-2024)

Dashboard sobre la evolución del precio del alquiler con datos de SERPAVI.

## Dashboard
![Portada](01-Portada.png)
![Overview](02-Overview.png)
![Análisis por provincia](03-Analisis.png)

## Datos
SERPAVI (Sistema Estatal de Referencia del Precio del Alquiler de Vivienda), Ministerio de Vivienda y Agenda Urbana.

## Herramientas
SQLite, DBeaver y Power BI.

## Proceso
1. Datos en la tabla `serpavi_clean`.
2. Vistas SQL para calcular precios, evolución y crecimiento.
3. Exportación a CSV y visualización en Power BI.

## Conclusiones
- El precio medio del alquiler mensual pasó de 391,15 € en 2011 a 495,85 € en 2024: un 26,8 % más.
- La vivienda unifamiliar subió algo más que la colectiva (27,3 % frente a 25,7 %) y en 2024 es más cara (531,60 € frente a 458,66 €).
- En 2024, las provincias más caras eran Illes Balears (697,73 €), Madrid (679,93 €), Bizkaia (667,29 €), Barcelona (654,84 €) y Gipuzkoa (650,29 €).

## Limitaciones
- Las tarjetas, la evolución y el crecimiento usan una muestra constante de municipios (con datos en los 14 años). El top 5 y la dispersión usan todos los municipios con datos de 2024, por lo que sus cifras pueden no coincidir.
- Las cifras son medias simples de las medianas municipales, sin ponderar por número de viviendas. Los precios son nominales (no descuentan la inflación).

## Archivos
- `vistas_dashboard.sql`: consultas
- Archivos `.csv`: resultados de las vistas
- Archivo `.pbix`: dashboard
