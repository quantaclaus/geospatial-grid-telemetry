# ⚡ Two Transitions, One Grid Physics: EMEA vs. APAC

> An interactive 3D geospatial energy-transition dashboard comparing EMEA and APAC electricity grids from 2015 to 2026 — built entirely in a single HTML file with no server or build step required.

---

## Screenshot

| Parchment Theme | Twilight Theme |
|---|---|
| Warm archival atlas aesthetic | Dark matter satellite aesthetic |

---

## Overview

This app visualises **grid carbon intensity**, **clean energy share**, and **utility-scale asset deployment** for two regions side-by-side using an executive **3-column triptych** layout:

- **Left column** — EMEA Regional HUD + Country Leaderboard / Country Comparison Pop-up  
- **Centre column** — Stacked 3D maps (EMEA top, APAC bottom) powered by MapLibre GL + Deck.gl  
- **Right column** — APAC Regional HUD + Country Leaderboard / Country Comparison Pop-up  

A timeline scrubber animates the transition year-by-year from **2015 → 2026**, updating every layer, metric, and leaderboard in real time.

---

## Features

### 🗺️ Dual 3D Maps
- **GeoJsonLayer** country fill — colour-ramped by carbon intensity (gCO₂/kWh): deep emerald → slate-blue → terracotta
- **ColumnLayer** 3D needles — utility-scale assets (≥ 10 MW) extruded by capacity (MW), coloured by fuel type:
  - **Cyan** — Clean (Solar, Wind, Hydro, Nuclear, Bioenergy, Geothermal)
  - **Violet** — Clean + Storage
  - **Coral** — Fossil (Coal, Oil/Gas)
- Smooth camera drift during playback; flies to selected country on click

### 📊 Country Leaderboards
- **Major Grids** mode — fixed top-8 large-demand economies per region, sorted descending by clean share %
- **Clean % Leaders** mode — dynamically ranks any country with ≥ 5 TWh demand by highest clean share
- Animated progress bars, tier-coloured intensity pills, Δpp gain since 2015

### 🔎 Country Search Bar
- Instant-filter dropdown across all countries in both regions
- Displays side badge (`← Left` / `Right →`), live clean % and g/kWh
- Selecting a country flies the map and opens the comparison pop-up

### 🪟 Side-by-Side Country Comparison Pop-ups
- Select **one EMEA + one APAC country simultaneously** for a direct comparison
- Each pop-up shows:
  - Clean Share (%) + Δpp since 2015
  - Carbon Intensity tier-coloured pill
  - Demand (TWh) + % growth since 2015
  - Stacked generation mix bar + TWh breakdown (Solar, Wind, Hydro, Nuclear, Other Clean / Coal, Gas, Oil)
  - New capacity added (MW), Clean + Storage project count, Fossil added (MW) — updated live with the scrubber
- Open via search, map polygon click, or leaderboard row click
- Close with ✕; reset map camera with ⌖ Reset

### 🏔️ Bhutan & Nepal Hydro Benchmark Pill
- Always visible in Major Grids mode: `🏔 100% Hydro Benchmarks: Bhutan (100% · 24g) & Nepal (100% · 24g)`
- Clicking the pill toggles the APAC pop-up between BTN and NPL

### ☀ / ☾ Dual Theme System
| Token | Parchment (default) | Twilight |
|---|---|---|
| Basemap | Carto Positron (no labels) | Carto Dark Matter (no labels) |
| Surface | Warm vellum `#FAF7F0` | Deep navy `#0D1326` |
| Country fill low | Sage-Teal | Teal |
| Country fill high | Terracotta-Sienna | Dark Plum |
| Clean needle | Sky Blue | Electric Cyan |
| Fossil needle | Rust | Coral-Amber |

Switching theme updates CSS variables, map basemap, and all Deck.gl layer colours in one step.

### 📐 Aspect Ratio Toggle
- **16:9** — 1280 × 720 px (default, LinkedIn landscape)
- **4:5** — 1080 × 1350 px (LinkedIn portrait / Instagram)

---

## Data Files

The app auto-detects three NDJSON files dropped into the browser or placed in the same directory:

| File | Description |
|---|---|
| `country_blanket.ndjson` | Country-level carbon intensity, clean share %, demand, and generation mix (TWh) by year |
| `regional_hud.ndjson` | Regional summary: weighted gCO₂/kWh, clean share %, total demand TWh by year |
| `asset_spikes.ndjson` | Utility-scale generation assets — lat/lon, capacity MW, fuel type, commissioning year |

### Field Reference

**`country_blanket.ndjson`**
```
iso3, country_name, macro_region, year,
gco2_per_kwh, clean_share_pct, total_demand_twh,
solar_twh, wind_twh, hydro_twh, nuclear_twh, other_clean_twh,
coal_twh, gas_twh, oil_twh
```

**`regional_hud.ndjson`**
```
macro_region, year,
regional_clean_share_pct, weighted_gco2_per_kwh, regional_demand_twh
```

**`asset_spikes.ndjson`**
```
macro_region, country_name, subregion,
energy_type, status, capacity_mw, start_year, retired_year,
associated_storage, lat, lon
```

> **Data sources:** Global Energy Monitor (GEM GIPT) & Ember — licensed CC BY 4.0.  
> **Clean definition:** Solar + Wind + Hydro + Nuclear + Bioenergy + Geothermal.  
> **Intensity methodology:** Demand-weighted grid carbon intensity (gCO₂e/kWh); 2024/2025 values carried forward where 2026 annual data is unavailable.

---

## Getting Started

### Prerequisites
- A modern browser (Chrome 110+, Edge 110+, Firefox 110+)
- A local static-file server (required — browsers block `file://` fetch requests)

### Quick Start

```bash
# Option 1 – Node.js serve
npm install -g serve
cd path/to/solar-experiment
serve .
# → open http://localhost:3000
```

```bash
# Option 2 – Python
cd path/to/solar-experiment
python -m http.server 8080
# → open http://localhost:8080
```

```bash
# Option 3 – VS Code Live Server
# Install the "Live Server" extension, right-click index.html → Open with Live Server
```

### Loading Data
1. Open the app — a **drop zone modal** appears
2. Drag & drop all three NDJSON files at once (or click to browse)
3. The app auto-detects each file type, indexes the data, and starts the 2015 → 2026 animation

The drop modal closes automatically once all three files are recognised.

---

## Controls

| Control | Action |
|---|---|
| **▶ Play / ❚❚ Pause** | Start or pause the 2015–2026 animation |
| **↺ Restart (2015)** | Reset to year 2015 and play |
| **Year scrubber** | Drag to any year; pauses playback |
| **0.5× / 1× / 1.5×** | Playback speed |
| **☀ Parchment / ☾ Twilight** | Switch visual theme |
| **Aspect: 16:9 / 4:5** | Toggle capture stage dimensions |
| **Reload Data** | Clear all datasets and re-open the drop zone |
| **🔍 Search country or ISO3…** | Filter and select any country |
| **Map polygon click** | Select that country and open its comparison pop-up |
| **Leaderboard row click** | Select that country and open its comparison pop-up |
| **🏔 Hydro Benchmark pill** | Toggle APAC pop-up between Bhutan and Nepal |
| **⌖ Reset** (in pop-up) | Fly the map camera back to the regional overview |
| **✕** (in pop-up) | Close the country pop-up |

---

## Architecture

```
index.html   (single file, ~3 400 lines)
├── <style>        CSS variables (Parchment/Twilight themes), layout, components
├── <body>
│   ├── #external-controls   Toolbar (outside capture stage)
│   └── #stage               Capture stage
│       ├── .board-emea      Left column: HUD, popup, leaderboard
│       ├── .center-col      Dual stacked maps (MapLibre + Deck.gl)
│       └── .board-apac      Right column: HUD, popup, leaderboard
└── <script>
    ├── Constants & THEMES object
    ├── Application state (state.*)
    ├── Map & Deck.gl initialisation (createMapAndOverlay)
    ├── Layer builders (GeoJsonLayer + ColumnLayer)
    ├── HUD, leaderboard, popup renderers
    ├── Country search bar & index
    ├── Timeline playback & camera drift (requestAnimationFrame)
    └── NDJSON loader & file classifier
```

### Key Dependencies (CDN, no install)
| Library | Version | Purpose |
|---|---|---|
| [MapLibre GL JS](https://maplibre.org/) | 5.0.0 | WebGL basemaps |
| [Deck.gl](https://deck.gl/) | ^9.0.0 | 3D layers (GeoJsonLayer, ColumnLayer) |
| [Google Fonts](https://fonts.google.com/) | — | Newsreader · Plus Jakarta Sans · JetBrains Mono |
| [Natural Earth 50m GeoJSON](https://github.com/nvkelso/natural-earth-vector) | — | Country polygon boundaries |
| [Carto Basemaps](https://carto.com/basemaps/) | — | Positron & Dark Matter map tiles |

---

## Extending the App

### Add a new country to a leaderboard
Edit the `LEADERBOARD` constant in the `<script>`:
```js
const LEADERBOARD = {
  EMEA: { codes: ['FRA','DNK','ESP','GBR','DEU','NLD','ITA','POL'], ... },
  APAC: { codes: ['PAK','VNM','CHN','KOR','AUS','JPN','IND','IDN'], ... }
};
```

### Change the colour ramp
Edit the `THEMES` object — `ramp.low`, `ramp.mid`, `ramp.high` are RGBA arrays:
```js
const THEMES = {
  parchment: {
    ramp: { low: [15,118,110,145], mid: [217,160,91,125], high: [180,65,50,145] },
    ...
  }
};
```

### Add a new data year
Add rows to your NDJSON files for `year: 2027` and update the scrubber max:
```html
<input ... max="2027.99" ... />
```
And update `MAX_YEAR_END = 2027.99` in the script constants.

---

## Credits & Attribution

| Item | Source | Licence |
|---|---|---|
| Electricity generation & intensity data | [Ember](https://ember-climate.org/) | CC BY 4.0 |
| Utility-scale asset data | [Global Energy Monitor](https://globalenergymonitor.org/) | CC BY 4.0 |
| Country boundaries | Natural Earth 50m via nvkelso/natural-earth-vector | Public Domain |
| Map tiles | Carto (Positron / Dark Matter) | CC BY 3.0 |
| Fonts | Google Fonts | OFL / Apache 2.0 |
| Visualisation engine | Deck.gl (MIT) + MapLibre GL JS (BSD-3) | MIT / BSD |

---

## Licence

MIT — free to use, adapt, and share with attribution.
