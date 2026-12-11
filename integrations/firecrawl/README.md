# Firecrawl price pilot — «Строй сам»

## Approved pilot parameters
- Market/region: Moscow, Russia (supplier stock and delivery location must be confirmed per product).
- Catalogue size: 50 target materials.
- Refresh cadence: every 24 hours.
- Currency: RUB.
- Firecrawl credentials: server-side only; never expose the API key to browser/mobile code.

## Evidence from the first test (2026-12-12)
- Firecrawl web search: 2 credits; identified Moscow cement catalog pages.
- Direct scrape attempts: Петрович and Лемана ПРО returned access-denied/401/403 responses.
- Кирпич.ру cement category page was accessible and exposed product names, manufacturer/weight, Moscow stock context and prices.
- A bounded crawl of the cement category completed 41 page fetches (41 credits). This is **41 pages, not 41 validated unique materials**. The crawl was confined to cement; it does not yet satisfy the 50-material cross-category target.
- One accessible product page states: Portland cement with pozzolana ЦЕМ II/А-П 42,5Н, 40 kg, ЦЕМРОС, 426.43 RUB per item, pickup warehouse Moscow. Source URL: https://www.kirpich.ru/shop/sukhie_smesi/tsement/portlandtsement_s_putstsolanoy_tsem_ii_a_p_42_5n_gost_31108_2020_tu_tara_40kg_polipropilen/
- Category listings also exposed examples at 435.68, 481.60, 487.00, 538.66, 541.00, 550.13 and 674.00 RUB per item. These are pilot observations, not guaranteed live quotes; re-fetch each product before production use.

## Data quality rules
1. Keep one row per supplier offer, not one row per generic material.
2. Store supplier SKU, canonical material key, pack size, unit, price, stock/availability, Moscow location, source URL and fetched timestamp.
3. Do not compare unlike pack sizes or units. Normalize price per kg/m²/m³/linear metre only when pack dimensions are explicit.
4. Distinguish exact price from "from" price and "price on request".
5. Do not infer stock from a search snippet. Mark unavailable/unknown when the page does not state it.
6. Keep price history append-only; upsert the current offer separately.
7. Respect each retailer's terms, robots/access controls and rate limits. Do not bypass blocks or login walls. Prefer supplier feeds/API/partner export where offered.

## Proposed implementation boundary
The current repository is a local single-file HTML application (main branch contains `index_v34.html`); no deployed backend or database is present in the repository. Do not put Firecrawl calls or secrets into that HTML file. The integration therefore needs a separate server-side service and persistent database before the UI can consume online prices.

Suggested server contract:
- `GET /api/material-offers?region=moscow&materialKey=...`
- `POST /api/admin/price-sync` (protected; scheduler-only)
- daily scheduler invokes a sync job, capped at 50 configured material queries/offers per pilot run.
- API returns source, checkedAt, price, currency, unit, package, stock status and confidence/status flags.

Required environment variables (server only):
- `FIRECRAWL_API_KEY`
- database connection string
- admin/scheduler secret

No credentials, recurring job, database, or live integration are created by this documentation change. The 24-hour cadence is a target configuration; it is not scheduled until a backend host and secrets are configured.
