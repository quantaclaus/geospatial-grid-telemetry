-- ============================================================================
-- 1. COUNTRY-YEAR GRID BLANKET (2015–2026 with Carry-Forward Interpolation)
-- ============================================================================
CREATE OR REPLACE TABLE `madeby-tlj.sustainability_ontology.ontology_country_blanket` AS
WITH region_lookup AS (
  SELECT DISTINCT
    country_area,
    CASE
      WHEN region IN ('Europe', 'Africa') OR subregion = 'Western Asia' THEN 'EMEA'
      WHEN (region = 'Asia' AND subregion != 'Western Asia') OR region = 'Oceania' THEN 'APAC'
      ELSE NULL
    END AS macro_region
  FROM `madeby-tlj.sustainability_ontology.gem_integrated_power_2026_09`
),
raw_ember AS (
  SELECT
    COALESCE(
      r.macro_region,
      CASE
        WHEN c.code IN ('DEU','ESP','FRA','GBR','ITA','NLD','POL','SWE','NOR','FIN','PRT','GRC','ROU','BEL','AUT','CHE','DNK','IRL','CZE','HUN','UKR','SRB','BGR','HRV','SVK','LTU','LVA','EST','SVN','LUX','ISL','SAU','ARE','EGY','MAR','OMN','QAT','KWT','BHR','ISR','JOR','IRQ','IRN','LBN','YEM','SYR','ZAF','NGA','KEN','ETH','GHA','TZA','DZA','TUN','AGO','MOZ','ZMB','ZWE','NAM','BWA','SEN','CIV','CMR','UGA','SDN','TUR') THEN 'EMEA'
        WHEN c.code IN ('CHN','IND','JPN','KOR','AUS','VNM','THA','IDN','MYS','PHL','SGP','PAK','BGD','TWN','NZL','LKA','KHM','LAO','MMR','NPL','MNG','KAZ','UZB','TKM','KGZ','TJK','AFG','PNG','FJI') THEN 'APAC'
        ELSE NULL
      END
    ) AS macro_region,
    c.code AS iso3,
    c.entity AS country_name,
    CAST(c.year AS INT64) AS year,
    c.co2_intensity__gco2_kwh AS gco2_per_kwh,
    d.total_demand__twh AS total_demand_twh,
    COALESCE(g.solar_generation__twh, 0) AS solar_twh,
    COALESCE(g.wind_generation__twh, 0) AS wind_twh,
    COALESCE(g.hydro_generation__twh, 0) AS hydro_twh,
    COALESCE(g.nuclear_generation__twh, 0) AS nuclear_twh,
    COALESCE(g.bioenergy_stacked_generation__twh, 0) + COALESCE(g.other_renewables_generation__twh, 0) AS other_clean_twh,
    COALESCE(g.coal_generation__twh, 0) AS coal_twh,
    COALESCE(g.gas_generation__twh, 0) AS gas_twh,
    COALESCE(g.oil_generation__twh, 0) AS oil_twh
  FROM `madeby-tlj.sustainability_ontology.ember_carbon_intensity` c
  LEFT JOIN `madeby-tlj.sustainability_ontology.ember_total_demand` d
    ON c.code = d.code AND c.year = d.year
  LEFT JOIN `madeby-tlj.sustainability_ontology.ember_generation_wide` g
    ON c.code = g.code AND c.year = g.year
  LEFT JOIN region_lookup r
    ON c.entity = r.country_area
  WHERE c.code IS NOT NULL
    AND LENGTH(c.code) = 3
    AND c.year BETWEEN 2015 AND 2025
),
distinct_countries AS (
  SELECT DISTINCT macro_region, iso3, country_name
  FROM raw_ember
  WHERE macro_region IS NOT NULL
),
year_grid AS (
  SELECT c.macro_region, c.iso3, c.country_name, y AS year
  FROM distinct_countries c
  CROSS JOIN UNNEST(GENERATE_ARRAY(2015, 2026)) AS y
),
filled AS (
  SELECT
    yg.macro_region,
    yg.iso3,
    yg.country_name,
    yg.year,
    e.gco2_per_kwh IS NULL AS is_carried_forward,
    ROUND(LAST_VALUE(e.gco2_per_kwh IGNORE NULLS) OVER (PARTITION BY yg.iso3 ORDER BY yg.year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 1) AS gco2_per_kwh,
    ROUND(LAST_VALUE(e.total_demand_twh IGNORE NULLS) OVER (PARTITION BY yg.iso3 ORDER BY yg.year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS total_demand_twh,
    ROUND(LAST_VALUE(e.solar_twh IGNORE NULLS) OVER (PARTITION BY yg.iso3 ORDER BY yg.year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS solar_twh,
    ROUND(LAST_VALUE(e.wind_twh IGNORE NULLS) OVER (PARTITION BY yg.iso3 ORDER BY yg.year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS wind_twh,
    ROUND(LAST_VALUE(e.hydro_twh IGNORE NULLS) OVER (PARTITION BY yg.iso3 ORDER BY yg.year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS hydro_twh,
    ROUND(LAST_VALUE(e.nuclear_twh IGNORE NULLS) OVER (PARTITION BY yg.iso3 ORDER BY yg.year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS nuclear_twh,
    ROUND(LAST_VALUE(e.other_clean_twh IGNORE NULLS) OVER (PARTITION BY yg.iso3 ORDER BY yg.year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS other_clean_twh,
    ROUND(LAST_VALUE(e.coal_twh IGNORE NULLS) OVER (PARTITION BY yg.iso3 ORDER BY yg.year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS coal_twh,
    ROUND(LAST_VALUE(e.gas_twh IGNORE NULLS) OVER (PARTITION BY yg.iso3 ORDER BY yg.year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS gas_twh,
    ROUND(LAST_VALUE(e.oil_twh IGNORE NULLS) OVER (PARTITION BY yg.iso3 ORDER BY yg.year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS oil_twh
  FROM year_grid yg
  LEFT JOIN raw_ember e
    ON yg.iso3 = e.iso3 AND yg.year = e.year
)
SELECT
  *,
  ROUND(
    SAFE_DIVIDE(
      solar_twh + wind_twh + hydro_twh + nuclear_twh + other_clean_twh,
      NULLIF(solar_twh + wind_twh + hydro_twh + nuclear_twh + other_clean_twh + coal_twh + gas_twh + oil_twh, 0)
    ) * 100,
    1
  ) AS clean_share_pct,
  ROUND(
    SAFE_DIVIDE(
      solar_twh + wind_twh,
      NULLIF(solar_twh + wind_twh + hydro_twh + nuclear_twh + other_clean_twh + coal_twh + gas_twh + oil_twh, 0)
    ) * 100,
    1
  ) AS solar_wind_share_pct
FROM filled
WHERE gco2_per_kwh IS NOT NULL;

-- ============================================================================
-- 2. DEMAND-WEIGHTED REGIONAL HUD ROLLUP (EMEA vs APAC)
-- ============================================================================
CREATE OR REPLACE TABLE `madeby-tlj.sustainability_ontology.ontology_regional_hud` AS
SELECT
  macro_region,
  year,
  COUNT(DISTINCT iso3) AS country_count,
  ROUND(SUM(total_demand_twh), 1) AS regional_demand_twh,
  ROUND(SUM(solar_twh), 1) AS regional_solar_twh,
  ROUND(SUM(wind_twh), 1) AS regional_wind_twh,
  ROUND(SUM(coal_twh + gas_twh + oil_twh), 1) AS regional_fossil_twh,
  -- Demand-weighted carbon intensity prevents tiny grids from skewing regional averages
  ROUND(
    SAFE_DIVIDE(
      SUM(gco2_per_kwh * COALESCE(total_demand_twh, 0)),
      NULLIF(SUM(COALESCE(total_demand_twh, 0)), 0)
    ),
    1
  ) AS weighted_gco2_per_kwh,
  ROUND(
    SAFE_DIVIDE(
      SUM(solar_twh + wind_twh + hydro_twh + nuclear_twh + other_clean_twh),
      NULLIF(SUM(solar_twh + wind_twh + hydro_twh + nuclear_twh + other_clean_twh + coal_twh + gas_twh + oil_twh), 0)
    ) * 100,
    1
  ) AS regional_clean_share_pct
FROM `madeby-tlj.sustainability_ontology.ontology_country_blanket`
GROUP BY 1, 2
ORDER BY 1, 2;

-- ============================================================================
-- 3. CLEAN GEOSPATIAL POWER ASSET SPIKES (60fps WebGL Payload)
-- ============================================================================
CREATE OR REPLACE TABLE `madeby-tlj.sustainability_ontology.ontology_asset_spikes` AS
SELECT
  CASE
    WHEN region IN ('Europe', 'Africa') OR subregion = 'Western Asia' THEN 'EMEA'
    WHEN (region = 'Asia' AND subregion != 'Western Asia') OR region = 'Oceania' THEN 'APAC'
  END AS macro_region,
  country_area AS country_name,
  subregion,
  LOWER(TRIM(type)) AS energy_type,
  LOWER(TRIM(status)) AS status,
  ROUND(capacity_mw, 1) AS capacity_mw,
  -- Assign construction projects without a start_year to 2026; exclude undated operating plants
  CASE
    WHEN start_year IS NOT NULL THEN CAST(start_year AS INT64)
    WHEN LOWER(TRIM(status)) = 'construction' THEN 2026
    ELSE NULL
  END AS start_year,
  CAST(retired_year AS INT64) AS retired_year,
  COALESCE(LOWER(TRIM(associated_storage)), 'no') AS associated_storage,
  ROUND(latitude, 4) AS lat,
  ROUND(longitude, 4) AS lon
FROM `madeby-tlj.sustainability_ontology.gem_integrated_power_2026_09`
WHERE latitude IS NOT NULL
  AND longitude IS NOT NULL
  AND capacity_mw >= 10
  AND LOWER(TRIM(status)) IN ('operating', 'construction', 'retired')
  AND (
    start_year IS NOT NULL
    OR LOWER(TRIM(status)) = 'construction'
  )
  AND (
    region IN ('Europe', 'Africa', 'Oceania')
    OR subregion = 'Western Asia'
    OR region = 'Asia'
  );
