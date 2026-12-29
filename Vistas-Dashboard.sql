-- Análisis del alquiler en España (SERPAVI) - SQLite
-- Orden: tabla base, vistas base y vistas del dashboard.

-- 1. Tabla base (solo estructura; los datos se cargan aparte)
CREATE TABLE serpavi_clean(
  provincia,
  COD_POSTAL INT,
  municipio,
  elemento,
  tipo_vivienda,
  tipo_medida,
  anio INT,
  valor NUM
);

-- 2. Vistas base
CREATE VIEW v_base_precio_mediano AS
SELECT provincia, municipio, tipo_vivienda, anio, valor
FROM serpavi_clean
WHERE elemento = 'PRECIO' AND tipo_medida = 'MEDIANA';

-- Municipios con datos en los 14 años (muestra constante)
CREATE VIEW v_municipios_estables AS
SELECT provincia, municipio
FROM v_base_precio_mediano
GROUP BY provincia, municipio
HAVING COUNT(DISTINCT anio) = 14;

CREATE VIEW v_base_estable AS
SELECT b.*
FROM v_base_precio_mediano b
JOIN v_municipios_estables e
  ON b.provincia = e.provincia AND b.municipio = e.municipio;

-- 3. Vistas del dashboard
CREATE VIEW v_kpi_precio AS
SELECT ROUND(AVG(CASE WHEN anio = 2011 THEN valor END), 2) AS precio_2011,
       ROUND(AVG(CASE WHEN anio = 2024 THEN valor END), 2) AS precio_2024,
       ROUND((AVG(CASE WHEN anio = 2024 THEN valor END)
            - AVG(CASE WHEN anio = 2011 THEN valor END)) * 100.0
            / AVG(CASE WHEN anio = 2011 THEN valor END), 1) AS crecimiento_pct
FROM v_base_estable;

CREATE VIEW v_tendencia_nacional AS
SELECT anio, ROUND(AVG(valor), 2) AS precio_medio
FROM v_base_estable
GROUP BY anio;

CREATE VIEW v_crecimiento_tipo_vivienda AS
SELECT tipo_vivienda,
       ROUND(AVG(CASE WHEN anio = 2011 THEN valor END), 2) AS precio_2011,
       ROUND(AVG(CASE WHEN anio = 2024 THEN valor END), 2) AS precio_2024,
       ROUND((AVG(CASE WHEN anio = 2024 THEN valor END)
            - AVG(CASE WHEN anio = 2011 THEN valor END)) * 100.0
            / AVG(CASE WHEN anio = 2011 THEN valor END), 1) AS crecimiento_pct
FROM v_base_estable
GROUP BY tipo_vivienda;

CREATE VIEW v_evolucion_provincia_limpia AS
SELECT anio, provincia, ROUND(AVG(valor), 2) AS precio_medio
FROM v_base_estable
GROUP BY anio, provincia;

CREATE VIEW v_crecimiento_provincia_limpia AS
SELECT provincia,
       ROUND(AVG(CASE WHEN anio = 2011 THEN valor END), 2) AS precio_2011,
       ROUND(AVG(CASE WHEN anio = 2024 THEN valor END), 2) AS precio_2024,
       ROUND((AVG(CASE WHEN anio = 2024 THEN valor END)
            - AVG(CASE WHEN anio = 2011 THEN valor END)) * 100.0
            / AVG(CASE WHEN anio = 2011 THEN valor END), 1) AS crecimiento_pct
FROM v_base_estable
GROUP BY provincia;

-- Ranking 2024: usa todos los municipios para incluir Bizkaia y Gipuzkoa
CREATE VIEW v_5provincias_caras_limpia AS
SELECT provincia, ROUND(AVG(valor), 2) AS precio_medio
FROM v_base_precio_mediano
WHERE anio = 2024
GROUP BY provincia
ORDER BY precio_medio DESC
LIMIT 5;

-- Dispersión 2024: usa todos los municipios, no la muestra constante
CREATE VIEW v_dispersion_provincias AS
SELECT provincia,
       ROUND(AVG(CASE WHEN tipo_medida = 'PERCENT25' THEN valor END), 2) AS p25_medio,
       ROUND(AVG(CASE WHEN tipo_medida = 'PERCENT75' THEN valor END), 2) AS p75_medio,
       ROUND(AVG(CASE WHEN tipo_medida = 'PERCENT75' THEN valor END)
           - AVG(CASE WHEN tipo_medida = 'PERCENT25' THEN valor END), 2) AS diferencia
FROM serpavi_clean
WHERE elemento = 'PRECIO'
  AND tipo_medida IN ('PERCENT25', 'PERCENT75')
  AND anio = 2024
GROUP BY provincia
ORDER BY diferencia DESC;
