# FindParts - TODO

FindParts lets drivers pick their vehicle, search for a part, and compare price, shipping and stock across stores, then sends them to the store to buy.
It has three repos.
1. `findparts-backend`: serves car part data (every part, which vehicles it fits, and where to buy it), and scrapes stores for products and catalogs each one against the vehicles it belongs to.
2. `findparts-frontend`: a Next.js 16 App Router app converted from a Vite mock (removed after sign-off; it is in the repo's git history).
3. `findparts-scraper`: a stateless HTTP service that reads store sites, feeds and APIs and hands the backend what it finds; it stores nothing (Phase 26).

Every task is built test-first (red, green, refactor).
Bugs are first reproduced end to end, in a browser, the way a shopper would hit them.
Tick items off as they land.
Phases are in the order the work happens, across the repos, from nothing to a complete product.
1. Part 1 (Phases 1 to 13) is built.
2. Part 2 (Phases 14 to 19, and Phases 25 to 26) can be built now, without waiting for anyone.
3. Part 3 (Phases 20 to 24) needs a person, an account or a store's approval, and ends in production.

Production gets every feature in this file; nothing is left for "after launch".

Markers:
- `[backend]`, `[frontend]`, `[scraper]` or `[both]` says which repo the item lives in; file paths in an item are relative to that repo, and links are relative to this file.
- `(human)` means a person needs to decide or do it.
- `(blocked: backend)` means the item waits on the `[backend]` item above it in the same phase.

CI/CD is intentionally not set up in any repo; add it only when explicitly requested.

# Part 1 - Built

## Phase 1 - Done: backend foundations to hardening

<details>
<summary>All backend build work so far (ticked)</summary>

### Decisions
- [x] [backend] Record each decision as an ADR in `docs/adr/`.

### Repo tooling
- [x] [backend] Initialize the project layout (`src/findparts/`, `tests/unit/`, `tests/integration/`, `tests/e2e/`).
- [x] [backend] Set up dependency management and lockfile (uv recommended).
- [x] [backend] Add a linter and formatter (ruff) with strict rules.
- [x] [backend] Add a static type checker (mypy or pyright) in strict mode.
- [x] [backend] Add a test runner (pytest) with coverage reporting.
- [x] [backend] Add pre-commit hooks for lint, format and type checks.
- [x] [backend] Add `.gitignore`, `.editorconfig` and a `.env.example`.
- [x] [backend] Write a README with local setup, run and test instructions.

### Local environment
- [x] [backend] Add a `docker-compose.yml` with Postgres (and any queue dependency).
- [x] [backend] Add a Dockerfile for the API and one for the scraper worker.
- [x] [backend] Add a `Makefile` or task runner with `dev`, `test`, `lint`, `migrate`, `seed` targets.
- [x] [backend] Load configuration from environment variables with typed settings and validation.

### Checks
- [x] [backend] `make check` runs lint, type check and tests (including integration tests against a real Postgres) locally.
- [x] [backend] Fail the test run on coverage below an agreed threshold.

### Domain model
- [x] [backend] `Make` (e.g. Toyota).
- [x] [backend] `Model` (e.g. Corolla), belongs to a Make.
- [x] [backend] `Generation` or year range for a Model (e.g. E210, 2019-2025).
- [x] [backend] `Vehicle` as the fitment unit: Make, Model, Year, Trim, Engine, Drivetrain, Body style.
- [x] [backend] `PartCategory` as a tree (e.g. Brakes > Brake Pads > Front Brake Pads).
- [x] [backend] `Brand` for part manufacturers (e.g. Bosch, Denso, OEM).
- [x] [backend] `Part` as a canonical product: brand, part number, name, category, attributes, images.
- [x] [backend] `PartNumberAlias` for OEM numbers, interchange and cross-reference numbers.
- [x] [backend] `Fitment` linking a Part to Vehicles, with notes (e.g. "front axle only", "with sport package") and source.
- [x] [backend] `Store` with name, base URL, country, currency, adapter key and enabled flag.
- [x] [backend] `Listing` as a store's offer for a Part: URL, price, currency, stock status, shipping info, condition, first_seen_at, last_seen_at.
- [x] [backend] `PriceHistory` recording each observed price change for a Listing.
- [x] [backend] `RawSnapshot` storing the raw scraped payload with fetch time, for reprocessing and debugging.
- [x] [backend] Domain rules covered by unit tests (e.g. year ranges, price must be positive, currency codes valid).

### Database
- [x] [backend] Map the domain model to tables with SQLAlchemy.
- [x] [backend] Create the initial Alembic migration.
- [x] [backend] Add unique constraints (e.g. Brand + part number, Store + listing URL).
- [x] [backend] Add indexes for the main read paths (vehicle lookup, parts by vehicle and category, listings by part).
- [x] [backend] Add full-text and trigram search on part names and part numbers.
- [x] [backend] Seed makes, models and years from a vehicle data source (e.g. NHTSA vPIC for the US).
- [x] [backend] Seed the part category tree.
- [x] [backend] Write repository-layer integration tests against a real Postgres.
- [x] [backend] Make migrations reversible and test upgrade and downgrade in the test suite.

### Read API for the frontend
- [x] [backend] `GET /v1/makes`.
- [x] [backend] `GET /v1/makes/{make}/models`.
- [x] [backend] `GET /v1/models/{model}/years`.
- [x] [backend] `GET /v1/vehicles?make=&model=&year=` returning trims and engines.
- [x] [backend] `GET /v1/vin/{vin}` decoding a VIN to a Vehicle.
- [x] [backend] `GET /v1/categories` returning the category tree.
- [x] [backend] `GET /v1/vehicles/{id}/parts?category=` listing parts that fit a vehicle.
- [x] [backend] `GET /v1/parts/{id}` returning part detail, fitment list and attributes.
- [x] [backend] `GET /v1/parts/{id}/listings` returning where to buy it, sorted by price, with stock and freshness.
- [x] [backend] `GET /v1/parts/{id}/price-history`.
- [x] [backend] `GET /v1/search?q=&vehicle=` searching by name, part number or OEM number.
- [x] [backend] Cursor pagination on every list endpoint.
- [x] [backend] Filtering (brand, price range, in stock, store) and sorting.
- [x] [backend] Consistent error format (RFC 9457 problem details).
- [x] [backend] Generated OpenAPI spec published for the frontend to build a typed client from.
- [x] [backend] CORS configured for the frontend origins.
- [x] [backend] `GET /health` and `GET /ready` endpoints.
- [x] [backend] API contract tests for every endpoint.

### Scraper framework
- [x] [backend] Define a `StoreAdapter` interface: discover product URLs, fetch a page, parse it into a raw product record.
- [x] [backend] Build an HTTP fetcher with timeouts, retries with backoff, and per-store rate limits.
- [x] [backend] Respect `robots.txt` and each store's allowed crawl rate.
- [x] [backend] Use an honest, identifiable user agent.
- [x] [backend] Add a headless browser fetcher (Camoucat, a Firefox-based browser; see ADR 0013) for pages that need JavaScript, used only where required.
- [x] [backend] Store every fetched page as a `RawSnapshot` before parsing.
- [x] [backend] Schedule crawl jobs per store on the job queue.
- [x] [backend] Make jobs idempotent and safe to retry.
- [x] [backend] Track crawl runs: started, finished, pages fetched, errors, items parsed.
- [x] [backend] Add a CLI to run one store or one URL by hand (`findparts scrape --store X --url Y`).
- [x] [backend] Unit test the framework with fake adapters and a fake HTTP transport (no live network in tests).

### Normalization and cataloging
- [x] [backend] Normalize brand names (aliases, casing, punctuation).
- [x] [backend] Normalize part numbers (strip spaces, dashes and prefixes) for matching.
- [x] [backend] Extract attributes from titles and spec tables (position, side, material, dimensions).
- [x] [backend] Classify each product into a `PartCategory`.
- [x] [backend] Parse store fitment tables and "fits these vehicles" sections into Vehicle references.
- [x] [backend] Resolve fitment through OEM and interchange numbers when the store gives no fitment table.
- [x] [backend] Match each scraped product to an existing canonical `Part`, or create a new one.
- [x] [backend] Deduplicate the same part sold by different stores into one Part with many Listings.
- [x] [backend] Give every match a confidence score.
- [x] [backend] Send low-confidence matches to a review queue instead of publishing them.
- [x] [backend] Add admin endpoints to approve, reject or correct a match.
- [x] [backend] Re-run normalization over stored `RawSnapshot`s when parsing rules improve.
- [x] [backend] Build a golden dataset of hand-labelled products and test matching accuracy against it.

### Store adapters
For each store chosen in Phase 3, do all of the following.
Done for the three demo stores (`src/findparts/stores.py`): Store 1 is the JSON-LD website, Store 2 the product feed, Store 3 the partner API.
Repeat the steps for each real store once it is chosen and reviewed.
- [x] [backend] Store 1: record HTML or JSON fixtures of category, listing and product pages.
- [x] [backend] Store 1: write failing parser tests against the fixtures, then the adapter.
- [x] [backend] Store 1: product URL discovery (sitemap, category pages or API).
- [x] [backend] Store 1: end-to-end run into a local database, checked by hand in the API.
- [x] [backend] Store 2: same steps as Store 1.
- [x] [backend] Store 3: same steps as Store 1.
- [x] [backend] Add a fixture-refresh script and a scheduled canary that warns when a store's page layout changes.

### Freshness and data quality
- [x] [backend] Set a re-scrape cadence per store (prices and stock more often than catalog data).
  Done: the cadence lives on the store definition and the store row; `ops/freshness.due_crawls`
  queues what is due. A catalog crawl reads the whole store, so on 2026-12-25 it became monthly
  (720 hours) for every store; prices keep their own daily crawl.
  Corrected 2026-12-27: eBay crawls every 4 hours again, because it has no price crawl and only searches for a few vehicles at a time.
- [x] [backend] Mark listings stale when not seen for a set time, and hide them from the API.
- [x] [backend] Record price changes into `PriceHistory`.
- [x] [backend] Handle removed products and redirects.
- [x] [backend] Add data quality checks: missing prices, absurd prices, parts with no fitment, orphan listings.
- [x] [backend] Expose scraper health metrics (success rate, parse failures, items per run, run duration) per store.
- [x] [backend] Alert when a store's success rate drops or a run fails.
- [x] [backend] A deals crawl per store: read the store's promotion page for the latest deals,
  and skip the stores that have no deals page.
  Done: `CrawlKind.DEALS` reads the store's promotion page every eleven hours (`deals_interval_hours`) and
  skips the stores whose profile names no `deals_pages`; its finds land in a `store_deal` row per
  store and product URL with the deal and struck-through price, linked to the part when a listing
  shares the URL, and a deal the page stops showing gets `gone_at`. Which stores have a deals page
  is probed and recorded in `docs/scrapers.md` under "Deals pages": eBay not read (its robots.txt bars crawlers), CARiD unverified
  behind its rate limits, PartsGeek and Detroit Axle none.

### Hardening
- [x] [backend] Cache hot read endpoints (HTTP caching headers plus an application cache if needed).
- [x] [backend] Rate limit the public API.
- [x] [backend] Authenticate admin and review endpoints.
- [x] [backend] Structured JSON logging with request IDs.
- [x] [backend] Tracing and metrics (OpenTelemetry).
- [x] [backend] Error reporting (e.g. Sentry).
- [x] [backend] Load test the main read paths and fix slow queries.
- [x] [backend] Dependency and security scanning (`make audit`).
- [x] [backend] E2E tests running the API, worker and a real database together, from a vehicle pick to a buy link.

### Operations groundwork
- [x] [backend] Manage secrets outside the repo.
- [x] [backend] Write a runbook: deploys, rollbacks, adding a store, fixing a broken adapter, re-running a crawl.

</details>

## Phase 2 - Done: convert the frontend mock to Next.js

<details>
<summary>All frontend conversion work (ticked)</summary>

- [x] [frontend] Scaffold Next.js 16 (App Router, TypeScript strict, Turbopack, Cache Components, Partial Prefetching).
- [x] [frontend] Move Tailwind from v3 to v4 with the official upgrade tool, keeping the mock's OKLCH design tokens as a `@theme`.
- [x] [frontend] Keep the v3 responsive line-height behaviour the mock's layout relied on, so every page matches the mock to the pixel (page heights identical at 1440px and 390px).
- [x] [frontend] Self-host the fonts with `next/font` and the icons from the `remixicon` package instead of CDNs.
- [x] [frontend] Serve images through `next/image`.
- [x] [frontend] Drop unused mock dependencies: Firebase, Supabase, Stripe, Recharts, i18next and React Router.
- [x] [frontend] Put all data access behind one async module, `src/lib/catalog`, shaped like the backend's read API.
- [x] [frontend] Home page as a static prerender, with only the hero search and FAQ as client components.
- [x] [frontend] Search page with all state in the URL (query, vehicle, category, sort, stores, brands, shipping, price, rating), rendered on the server behind a static shell.
- [x] [frontend] Optimistic filter controls, so checkboxes respond before the new results arrive.
- [x] [frontend] Maintenance schedule page.
- [x] [frontend] Branded 404 page in place of the mock's generator placeholder.
- [x] [frontend] Accessibility fixes found on the way: labelled landmarks, `aria-current`, `aria-expanded`, a real dialog for the mobile filter drawer (Escape closes it, focus returns), radio and checkbox roles, and readable names for icon buttons.
- [x] [frontend] Unit tests with Vitest and Testing Library (73 tests).
- [x] [frontend] End-to-end tests with Playwright against a production build, on desktop and mobile (36 tests, checked stable over 3 repeated runs).
- [x] [frontend] `npm run check` runs lint, type check and unit tests.

</details>

## Phase 3 - Decisions (the open ones are in Phase 20)

### Stores
- [x] [backend] (human) Pick the first stores to support.
  Picked: eBay Motors, Advance Auto Parts, ToyotaPartsDeal and Tire Rack, each once its access is approved (Phase 20).
  Each store gets its own scraper instead of sharing a general adapter (Phase 9).

### Product and content
- [x] [frontend] (human) Replace or substantiate every marketing claim: "8 stores", "2.4M parts compared daily", "$47 avg. savings per order", "3x daily price refresh", the review summary and the store ratings.
  Either they come from a backend stats endpoint or they are removed.
  Done: the home figures come from `/v1/stats`; the review summary and store ratings were removed with ratings for launch. Nothing is hard-coded.

## Phase 4 - Frontend production foundations

- [x] [frontend] Add typed, validated environment variables (`src/lib/env.ts`) that fail the build when a required value is missing.
- [x] [frontend] Mark data modules `server-only` so catalog and API code can never be bundled for the browser.
- [x] [frontend] Add `error.tsx` and `global-error.tsx` with branded error pages, and a test for each.
- [x] [frontend] Turn on `noUncheckedIndexedAccess` and fix what it finds.
- [x] [frontend] Add Prettier and pre-commit hooks for lint, format, type check and unit tests, matching the backend's pre-commit setup.
- [x] [frontend] Add automated accessibility checks (axe) to the Playwright suite, failing on any serious or critical issue.
- [x] [frontend] Add Playwright visual snapshots (`toHaveScreenshot`) for each page at desktop and mobile, to keep the pixel parity reached in Phase 2.
- [x] [frontend] Replace the Remix Icon web font with tree-shaken SVG icons.
  Pages loaded the whole set (a 189 KB font and 157 KB of CSS) to draw 52 icons; now only those 52 ship as SVG, and the site's CSS is 47 KB in total.
- [x] [frontend] Delete `mock proj/` once the conversion is signed off.

## Phase 5 - Close the API gaps and wire the frontend to the backend

The backend gaps were found by checking the converted frontend against `findparts-backend/openapi/openapi.json`.
Each backend item sits directly above the frontend item it unblocks.
Every backend change keeps the API conventions in [ADR 0008](findparts-backend/docs/adr/0008-api-conventions.md) and regenerates the spec.

### Typed client and data layer
- [x] [frontend] Generate a typed client from `../findparts-backend/openapi/openapi.json` (`openapi-typescript` and `openapi-fetch`), with an `npm run api:types` script and a test that fails when the generated types drift from the spec.
- [x] [frontend] Add a server-only API client with the base URL from the environment, timeouts, retries on `5xx` and `429` honouring `Retry-After`, `X-Request-ID` forwarding, and RFC 9457 problem details mapped to typed errors.
- [x] [backend] Record breaking API changes in the ADRs and keep recorded example responses in `tests/fixtures/api/`, so the frontend can test its mapping against the same data.
- [x] [frontend] Swap `src/lib/catalog` from the demo data to the API behind the same functions, with mapping functions unit-tested against recorded API responses.
- [x] [frontend] Make a production build refuse to start on demo data, and show a "demo data" banner in every other environment that uses it.
- [x] [both] Decide how the frontend learns that data changed: either a signed webhook to a Next.js revalidation route after crawls and match approvals, or a documented rule that the 1-minute cache lifetime is the freshness guarantee.
  Decided: the documented rule. The `cacheLife` profiles in `next.config.ts` mirror the API's `Cache-Control`, and `src/lib/catalog/api.ts` says so; no webhook until freshness demands one.
- [x] [frontend] Cache API reads with `use cache` and `cacheLife` matching the API's `Cache-Control` (reference data 1 hour, part detail 5 minutes, search and listings 1 minute), with `cacheTag` per part.
- [x] [both] Let the frontend's server call the API without every shopper sharing one rate-limit bucket, and identify the frontend server to the API.
  The frontend renders on the server, so all its requests come from a few addresses.
  Recommendation: a frontend service key with its own higher limit, plus trusting that caller's `X-Forwarded-For` so each shopper is still limited.
  Built: `FINDPARTS_SERVICE_KEY` plus a per-shopper fetch that forwards the incoming address on the uncached search path (`src/lib/api/client.ts`).

### Vehicle selection
- [x] [backend] Add year-first vehicle lookups (years, then makes for a year, then models for a make and year), if the product keeps the mock's Year, Make, Model picker order.
  Not needed if the frontend switches to Make, Model, Year (decision in Phase 20).
  Not needed: the frontend ships the Make, Model, Year order the API is built on.
- [x] [frontend] Vehicle selection from `/v1/makes`, `/v1/makes/{make}/models`, `/v1/models/{model}/years` and `/v1/vehicles`, including trim and engine when a model year has several.
- [x] [frontend] Carry the vehicle id in the URL with its label for display, and remember the chosen vehicle in a cookie.
- [x] [frontend] VIN entry using `/v1/vin/{vin}`.

### Categories, search and browse
- [x] [frontend] Categories from `/v1/categories`, with icons mapped by slug and a fallback icon.
- [x] [backend] Add published part counts to each node of `GET /v1/categories`, including sub-categories.
- [x] [frontend] Category part counts on the home tiles (blocked: backend), hidden until available.
- [x] [frontend] Map search criteria onto `/v1/search` (`store` keys instead of store names, `category` slug, `min_price`, `max_price`, repeated `brand` and `store`).
- [x] [backend] Make `q` optional on `GET /v1/search`.
  It is required today (`minLength: 1`), so the home page's category tiles and the plain "browse all parts" page have no endpoint to call.
- [x] [frontend] Browsing a category or all parts without a text query (blocked: backend).
- [x] [frontend] Cursor pagination on search results with a "Load more" button that keeps earlier results.
- [x] [backend] Add `sort` to `GET /v1/search`: relevance (default), price low to high, price high to low, biggest saving and fastest shipping, with cursors that stay stable for each sort.
  Only `GET /v1/vehicles/{id}/parts` sorts today, and only by name and price.
- [x] [frontend] Sort options backed by the API (blocked: backend); show only the sorts the API supports.
- [x] [backend] Return facet counts with a search: how many matching parts each store and brand has, counted before the store and brand filters are applied, so a shopper can see what a filter would leave.
- [x] [frontend] Facet counts for stores and brands (blocked: backend); until then show the filter lists without counts.
- [x] [backend] Include the cheapest three listings on each `PartSummaryOut` (store, price, shipping, stock, URL) and the highest price, so a results page is one request instead of one per card and the "save $X" badge can be computed.
- [x] [frontend] Top offers on each search result without one request per card (blocked: backend).
- [x] [backend] Add a short fitment summary to `PartSummaryOut` (for example "2018-2024 Toyota Camry"), and say whether the part fits when `vehicle` is given.

### Listings, shipping and buying
- [x] [backend] Structure shipping on listings: shipping cost, free shipping, delivery days (minimum and maximum) and store pickup, parsed by each adapter, keeping `shipping_info` as display text.
- [x] [backend] Add free-shipping, fast-delivery and store-pickup filters to search once shipping is structured.
- [x] [frontend] Shipping filters and shipping text from structured shipping data (blocked: backend); hide the shipping filter until then.
- [x] [frontend] An in-stock filter and stock badges from `stock_status`.
- [x] [frontend] Show price freshness ("price checked 12 minutes ago") from `last_seen_at`, and condition when it is not new.
- [x] [frontend] Parse money from decimal strings and format with the listing's currency.
- [x] [backend] Add a click-out endpoint, `GET /v1/go/{listing}`, that records the click, adds the store's affiliate parameters and redirects (302) to the listing.
  It must only redirect to the listing's own `http(s)` URL, never be cached, be rate limited, and carry `X-Robots-Tag: noindex`.
- [x] [frontend] Send buy clicks through the backend's click-out redirect so referrals are tracked and only safe `http(s)` URLs are followed (blocked: backend).

### Home page and reference data
- [x] [backend] Add `GET /v1/stats` with the site-wide figures the home page shows (enabled stores, parts tracked, listings refreshed in the last 24 hours), so no marketing number is hard-coded.
- [x] [backend] Add `GET /v1/deals`: parts with the largest price spread across fresh, in-stock listings, for the home page's "Top price comparisons today".
- [x] [frontend] Home "Top price comparisons today" from a deals endpoint (blocked: backend).
- [x] [backend] Add a public `GET /v1/stores` listing enabled stores (key, name, country, logo URL) for the home page and the stores directory.
- [x] [frontend] Partner stores section from a public stores endpoint (blocked: backend).
- [x] [backend] Serve part images from one host we control (our own storage and CDN, or an image proxy) instead of hot-linking store images, within each store's agreement.
  The frontend can then allow a single image host.
- [x] [frontend] Allow the backend's image hosts in `next.config.ts` `images.remotePatterns`, with a fallback image for missing or broken part images.
- [x] [frontend] Remove or wire ratings and reviews per the Phase 3 decision.
  Removed for launch: the mock's fabricated reviews are gone; ratings return if the Phase 20 decision keeps them.

### End to end
- [x] [frontend] End-to-end tests against the real backend started with `docker compose --profile app up` and `make seed-sample`, from vehicle pick to buy link.
  `e2e/stack/api-backed.spec.ts`, run by `npm run test:e2e:api`, which starts an API and a database of its own.

## Phase 6 - Pages still to build

- [x] [frontend] Part detail page `/part/[id]`: full store-by-store comparison from `/v1/parts/{id}/listings`, price history from `/v1/parts/{id}/price-history`, fitment list, attributes, OEM and interchange numbers, and per-part metadata.
- [x] [frontend] Link every search result and deal card to its part page.
- [x] [frontend] Stores directory page `/stores`.
- [x] [frontend] Legal and trust pages: privacy policy, terms of use, affiliate disclosure, about and contact (human: the content).
  The pages and their layout are built; the copy is placeholder until a human signs it off.
- [x] [frontend] Loading and API-error states for every page, tested by stubbing a failing API in Playwright.
  `src/app/e2e/api-error` and `e2e/errors.spec.ts` cover the failing-API path; loading shells exist for part, stores and maintenance.

## Phase 7 - SEO, performance, security and observability

### SEO and performance
- [x] [frontend] `sitemap.ts` and `robots.ts`, with part pages in the sitemap.
- [x] [frontend] Canonical URLs, and `noindex` on filtered and sorted search URLs.
- [x] [frontend] Product and Offer structured data (JSON-LD) on part pages, with ratings only if real ratings exist.
  Ratings do not exist for launch, so the JSON-LD carries offers only.
- [x] [frontend] Open Graph images for home, search and part pages.
  `src/app/opengraph-image.tsx` is the site-wide card; part pages use the part's own photo.
- [x] [frontend] Set a performance budget (LCP under 2.5 s, CLS under 0.1, INP under 200 ms on a mid-range phone) and check it with Lighthouse against a production build.
  Budget and Lighthouse numbers are in `docs/performance.md`; LCP misses while the placeholder images come from a remote host.
- [x] [frontend] Analyse the bundle and keep client JavaScript per page within the budget.
  Measured per page in `docs/performance.md`; every page is inside the JavaScript budget.

### Security and privacy
- [x] [frontend] Security headers: Content-Security-Policy, `Strict-Transport-Security`, `X-Content-Type-Options`, `Referrer-Policy` and `Permissions-Policy`, each covered by a test.
  `src/proxy.ts` sets them; `e2e/security.spec.ts` covers each header.
  Changed on 2027-01-01: no nonce, because cached pages cannot carry one and the live site's scripts were blocked (the frontend's runbook, "Known limits").
- [x] [frontend] Never render a store URL that is not `http(s)`.
  Buy links go through `GET /v1/go/{listing}`, which only follows the listing's own `http(s)` URL.
- [x] [frontend] `npm audit` in `npm run check`, failing on high-severity issues.

### Observability
- [x] [frontend] OpenTelemetry through `instrumentation.ts`, with traces joined to the API's by request ID.
  `src/instrumentation.ts` registers an OTLP exporter when `OTEL_EXPORTER_OTLP_ENDPOINT` is set (the same env the backend reads); the API client wraps every call in a span and propagates `traceparent`, and forwards `x-request-id`, so both services join by trace and request id.
- [x] [frontend] Report Core Web Vitals from real users.
  Action: LCP, CLS and INP are sent to our own `/api/vitals` and written as one log line each; the runbook has the command for the 75th percentile.
  Decision: no analytics vendor, no cookie and nothing about the shopper, only the path without its query.
  Changed on 2027-01-01: visits are also counted by Vercel Web Analytics (owner's decision), with no cookie, no queries and no admin pages.
- [x] [frontend] Structured server logs with request IDs.
  `src/proxy.ts` logs one JSON line per request, keyed by the request id it also forwards to the API.

## Phase 8 - Store access and decisions

Phases 8 to 13, 21 and 22 replace the demo stores with real ones, give every store its own scraper, and tie every part to the vehicles it fits.
Every store in [scrapers.md](findparts-backend/docs/scrapers.md) stays in the plan, and each reads from the best source it allows: an official API, then a product feed, then an agreement, then crawling where the terms and robots.txt allow it.
Scrapers identify themselves honestly and never work around a store's block; a store that blocks or bans crawling is read through an API, a feed or access it granted.

### Terms of each store
- [x] [backend] Add the terms findings of 2026-12-23 to `docs/scrapers.md`, and update each store's "Try first" to match.
  FCP Euro, Detroit Axle and CarParts.com ban automated access.
  Pelican Parts bans it according to a search summary; the page itself still needs reading.
  1A Auto allows only personal, non-commercial use of its content; no robot clause was found.
  No terms page was found for ToyotaPartsDeal.
  Done: new "Terms of service findings" section, and FCP Euro, Detroit Axle, Pelican Parts and 1A Auto moved from "feed, jsonld" to "feed, agreement".
  Decision: ToyotaPartsDeal keeps "feed, jsonld" because nothing was found against it, with a note to ask first.

### Safeguards
- [x] [backend] Treat a robots.txt answer of 401 or 403, or one that is a web page instead of rules, as "not allowed" until a person has reviewed the store.
  Today both count as "everything allowed" (`RobotsPolicy` in `src/findparts/scraping/fetcher.py`); Tire Rack returns a web page.
  Done: `RobotsPolicy` now blocks the store on 401, 403, an HTML content type or a body that starts with `<`; other 4xx answers still mean "no rules", as RFC 9309 says.
  Also started the separate fragile suite: `tests/live` (`make test-live`) reads real data over the network and never runs in `make check`; its first test reads Tire Rack's real robots.txt.

## Phase 9 - One scraper per store

Every store has its own scraper, which is always tried first.
The general scraper stays as a backup for when a store's own scraper cannot read a page.
The crawl runner, fetcher, canary checks and fixture recorder stay as they are, shared by every store.

### Plug-in structure
- [x] [backend] Turn `src/findparts/stores.py` into a `stores/` package with one file per store, such as `stores/ebay_motors.py`, holding that store's definition and its own scraper class.
  Done: the package exists and is empty on purpose, because no real store is approved yet; the three demo stores show the format.
- [x] [backend] Find store files automatically, so adding a store means adding one file and its tests, with no central list to edit.
  A duplicate key or a file without a scraper fails at start-up with a clear message.
  Done: `scraping/discovery.py`; the API, worker and CLI all load it at start-up.
- [x] [backend] Define the scraper contract:
  - `discover` lists what to crawl.
  - `fetch` gets one page, feed or API response.
  - `parse` turns it into products.
  - `price_urls` says what to re-read to refresh prices.
  - `search(query, vehicle)` is optional, for stores that can be searched (used in Phase 13).
  - `profile` describes the store, as set out below.
  Decision: kept the existing name `StoreAdapter`; `search` builds the address of a results page, which is then fetched and parsed like any other.
- [x] [backend] Keep one output for all scrapers, the existing `RawProduct`, so a new store never needs changes in the catalog, API or frontend.
  Data only one store has goes in `specs`.
- [x] [backend] Turn the parsing code in the `jsonld`, `feed` and `partner-api` adapters into shared helpers that a store's scraper and the backup scraper both call.
  Done: `read_product_page` and `read_feed`; the JSON API reader stays in its base class because a private API has no backup.
- [x] [backend] Prove that one store's failure never stops another store's crawl, with a test where one scraper crashes.
  Done: `test_one_stores_crash_never_stops_another`.

### What each scraper knows about its store
Each store file carries a profile with three parts, so nothing about a store is guessed or kept elsewhere.
- [x] [backend] Where to look: the source (API, feed or pages), its addresses, sitemaps, category pages mapped to our categories, what a product link looks like, and paths to stay out of.
  Done: the crawl now also stays out of the paths a profile lists under `avoid`.
- [x] [backend] How to search: whether the store can be searched by text, part number, vehicle or tire size, how each search is built, how results are paged, and how the store names makes, models and categories.
  A store whose rules block its search pages is marked "not searchable" and is only crawled.
  Decision: one address template per search type; no templates means "not searchable".
- [x] [backend] What the store provides: the part types and makes it sells, new or used, and which details it gives (part number, brand, OEM numbers, fitment, specs, stock, shipping, images).
- [x] [backend] Use the profile to choose stores, so a Honda tire search never goes to a store that sells only Toyota parts.
  Done: `stores_selling()`; Phase 13 is its first caller.
- [x] [backend] List every store's profile with `findparts stores`, so gaps are easy to see.
  Done: also lists the details each store lacks.

### Backup scraper
- [x] [backend] Build one general scraper from the shared helpers, which reads standard product data (schema.org pages and Google Merchant feeds) without knowing the store.
  It cannot read a store's private API format, so API stores have no backup.
  Done: `scraping/backup.py`.
- [x] [backend] Use it when a store's own scraper fails on a page or misses the title or price, reading the page already fetched instead of requesting it again.
  Decision: it fills only the details the own scraper missed.
- [x] [backend] Never use it to get past a refusal: a robots.txt rule, a block or a store that is not approved stops both scrapers.
  Done: it has no way to make a request, and only sees pages answered with success.
- [x] [backend] Mark what it finds as "read by backup", and never let it overwrite good details with missing ones or withdraw fitment.
  Decision: a price it cannot confirm is kept but not refreshed, so the listing still goes stale on time.
- [x] [backend] Alert when a store starts relying on the backup, and report how often each store does.
  The canary must test the store's own scraper alone, so the backup never hides that it is broken.
  Done: one alert when it starts, and `backup_share` in the scraper health endpoint.
- [x] [backend] When both scrapers fail on a page, or one crashes, record the error, skip the page and carry on.
  Today an unexpected crash ends that store's whole crawl.
  Done: also for a product the catalog refuses, which used to end the crawl.

### Tests every store gets for free
- [x] [backend] Write one contract test suite that runs against every store file automatically: title, price, currency, brand, part number, links on the store's own site, fitment rows, and a clear error for a broken page.
  Done: `tests/unit/stores/test_contract.py`.
- [x] [backend] Fail the suite when a store has no recorded fixtures or no canary pages.
- [x] [backend] Check each profile against the fixtures: every detail the store is said to provide is really found, and every search type it lists builds a valid request.

### Moving over
- [x] [backend] Drop the `adapter_key` and `adapter_config` columns with an expand/contract migration, once the store's file holds those settings.
  Decision: one migration (0004) that drops them, because no release that reads them was ever deployed.
- [x] [backend] Update everything that reads them: the CLI, the canary, `scripts/refresh_fixtures.py`, `seed/fixtures.py` and the test factories.
- [x] [backend] Move the three demo stores out of the real store list, keeping them only for tests and `findparts seed demo`.
  Done: `src/findparts/seed/demo_stores/`.
- [x] [backend] Delete existing `demo-*` stores and their listings from any shared database, and test that `findparts seed stores` creates only real stores.
  Done: `findparts seed demo --remove`, which keeps parts another store also sells.
  No shared database exists yet, so it has only run in tests; the local development data was left alone.

### Large catalogs
- [x] [backend] Save a crawl's position so the next run continues from it.
  Today a run stops at 50,000 pages and the next starts again from the beginning, so a larger catalog never finishes.
  Done 2026-12-23: chose to remember pages rather than a cursor, because it works for every kind of store: a catalog round stays open until it ends, and each run skips the pages already processed in it. Prices that fall due during a long round go first.
- [x] [backend] Share each store's rate limit and daily API budget across jobs through Postgres.
  Today the limit lives in memory per crawl, so two jobs could go twice as fast as agreed.
  Done 2026-12-23: one row per store in `store_usage` hands out request slots atomically. Crawls may use 80% of `daily_request_limit`; the rest is reserved for shoppers' searches (Phase 13).
- [x] [backend] Read `.xml.gz` sitemaps.
  Done 2026-12-23: the fetcher unpacks them for every adapter, up to 200 MB; damaged files are reported as failures.
- [x] [backend] Add a `--max-products` option to `findparts scrape` for trial crawls.
  Done 2026-12-23: a trial crawl leaves the store's schedule alone, and cannot be combined with `--queue`.
- [x] [backend] Rewrite "adding a store" in the [runbook](findparts-backend/docs/runbook.md#adding-a-store) and the [store checklist](findparts-backend/docs/store-checklist.md) for one file per store.

## Phase 10 - Every make, model and year

Fitment is only as good as the vehicle list, so this comes before any real store.

- [x] [backend] Confirm which model years the vPIC API supports.
  Its docs appear to accept only years after 1995, while the seed starts at 1990.
  Checked against the live API on 2026-12-23: it answers for 1981 on and returned nothing for 1980.
- [x] [backend] Load earlier years from the downloadable vPIC database if it covers them, and otherwise from the EPA dataset below.
  The seed now starts at 1981, which the vPIC API itself covers, so the downloadable database is not needed.
  Nothing before 1981 is loaded, and EPA starts in 1984, so it cannot fill that gap.
- [x] [backend] Make vehicle seeding resumable: save after each make, retry failed requests, and slow down when vPIC asks.
  Today it is thousands of requests in one transaction, so one failure loses everything.
  It saves after every model year, reuses the crawler fetcher (retries, Retry-After, two requests a second) and remembers finished years, so a rerun continues.
  A make that fails no longer stops the others; the command exits 1 and names it.
- [x] [backend] Extend the 34 makes in `US_MAKES` with:
  - discontinued makes: Pontiac, Saturn, Mercury, Oldsmobile, Plymouth, Scion, Saab, Suzuki, Isuzu, Hummer, Geo, Eagle, Daewoo and Smart;
  - newer makes: Rivian, Lucid and Polestar;
  - luxury and exotic makes: Bentley, Rolls-Royce, Maserati, Ferrari, Lamborghini, Aston Martin, Lotus and McLaren.
  Now 59 makes. The live check found that vPIC files Scion under Toyota as "Scion tC", so those are listed under Scion, for VINs too.
  It also found that asking for GMC returned WHITEGMC heavy trucks; these are now left out.
  Known limit: vPIC lists many heavy trucks for Ford in the 1980s, and they do appear in the picker.
- [x] [backend] Add engines, drivetrains and transmissions from the EPA fuel economy dataset, which covers 1984 onward.
  Check its column names and license first.
  Run `findparts seed engines`. Columns were checked against an archived 2016 copy, and EPA data is in the public domain.
  In a trial with 16 makes and 6 model years of real data, 92.5% of EPA rows matched a vPIC model; the rest are reported, mostly 1980s vans and pickups.
  NOT yet run against the current file: fueleconomy.gov was down (HTTP 503) on 2026-12-23. `make test-live` fails on that one test until it is back.
  EPA does not give the cylinder layout, so engines read "5.3L 8-cyl" and are compared with "5.3L V8" by their parts.
- [x] [backend] Add make and model aliases, so "Chevy", "F150" and "328i" resolve to Chevrolet, F-150 and 3 Series for every scraper.
  vPIC is the opposite of what this item assumed: it lists "328i" and has no "3 Series". So "3 Series" now means every 3xx model, and "328i" is found directly.
  Also handles F150, CRV, C300, IS250, C1500, Miata and MINI Cooper; see `catalog/vehicle_names.py`.
- [x] [backend] Load new model years on a schedule.
  Monthly job `load_model_years`: current and next model years from vPIC, then their engines from EPA.
- [x] [backend] Add a coverage report: models and years per make, and how many have a known engine.
  Run `findparts coverage`.

## Phase 11 - Fitment for every part type

Parts fit in three different ways, and today only the first exists:

| Rule | Examples | How we know it fits |
|---|---|---|
| Vehicle | Oil filters, brake pads, alternators | The store or a matching part number lists the vehicle |
| Spec | Engine oil, tires, batteries, bulbs, wiper blades | The product's spec matches what the vehicle needs |
| Universal | Cleaners, tools, floor jacks | It does not depend on the vehicle |

### Categories
- [x] [backend] Add a fitment rule to every category.
  `PartCategory.fitment_rule`, seeded with the tree. Spec: tires, oils and fluids, brake fluid, batteries, headlight bulbs, wipers. Universal: only Tools and Cleaners.
- [x] [backend] Add the missing categories: Tires, Wheels, Engine Oil, Transmission Fluid, Coolant, Exhaust, Engine, Drivetrain and Transmission, Fuel System, Air Conditioning, Body, Interior, and Tools and Cleaners.
  Engine Oil, Transmission Fluid and Coolant sit under a new "Oils and Fluids"; the others are top level.
  The keywords are tested on 33 realistic titles, such as "Engine Oil Pan" and "Tire Pressure Gauge", in both category orders.

### What each vehicle needs
- [x] [backend] Add a `VehicleSpec` table for oil viscosity, oil standard, oil capacity, front and rear tire size, battery group, bulb sizes and wiper lengths.
  Every value keeps its source and the date it was checked.
  Loaded from a CSV file with `findparts seed specs FILE`; the format is in `docs/specs.md`. A file with any wrong line saves nothing and lists every problem.
- [x] [backend] Allow several values per vehicle, because engine and trim change them.
  Each value has a note saying when it applies ("17-inch wheels"), or is saved on the engine it belongs to. When the values disagree the answer is "depends", never "fits".
- [x] [backend] Rank the vehicles shoppers pick most that have no specs, so the next ones entered matter most.
  `findparts spec-demand`. Every new search for a vehicle counts as one pick; only a total per vehicle is stored, nothing about the shopper.

### Reading and matching specs
- [x] [backend] Read specs from products into structured fields:
  - oil: `5W-30`, `API SP`, `dexos1`, bottle size;
  - tires: `225/45R17 94W`, season, run-flat;
  - batteries: `Group 35`, cold cranking amps;
  - bulbs: `H11`;
  - wipers: `26 in`.
  `catalog/specs.py`, read for the category the product is in. The spec table wins over the title, and unparsed store text never lands in these fields.
- [x] [backend] Match by rule and never by title.
  A tire must match the size and meet the vehicle's load index and speed rating; an oil must match the viscosity and meet the standard.
  Also: newer oil standards replace older ones (API SP covers SN), European battery and bulb names are the same as ours (H6 = 48, HB3 = 9005), and missing data gives "unknown".
- [x] [backend] Include spec matches and universal parts when searching for a vehicle; today only listed vehicles are returned.
  Done: search and `/v1/vehicles/{id}/parts` return listed parts, spec matches (also those right for only some versions) and universal parts, which come last when browsing. Parts known not to fit are left out, and so are spec parts we know nothing about, or every tire would be listed.

### Trustworthy fitment
- [x] [backend] Keep each store's fitment claim separately.
  Today the last store overwrites the source of the one before.
  Done: one `fitment` row per listing, vehicle and source (migration 0010). Part detail lists a vehicle once, with `sources` and `inferred`.
- [x] [backend] Withdraw a claim when the store stops making it, and send claims that disagree to review.
  Done: a full page reading replaces the listing's earlier claims; price-only pages and backup readings withdraw nothing.
  Stores that share no model year at all send the new listing to review with the reason `fitment_disagrees`. Partly different lists are normal and both are kept.
- [x] [backend] Save fitment rows that match no vehicle, with a report of the most common ones.
  Today they are counted and then dropped, so gaps in models and aliases stay hidden.
  Done: `unmatched_fitment` table and `findparts unmatched-fitment`.
- [x] [backend] Mark fitment borrowed through an interchange number as inferred, not as confirmed by a store.
  Done: `inferred` on the row. It is borrowed only from store-confirmed fitment, refreshed on each crawl and dropped once a store confirms one.
- [x] [backend] Change the `parts_without_fitment` quality check to ignore universal parts.
  Done: it ignores spec parts too, since those are not matched by a list of vehicles.
- [x] [backend] Build a hand-labelled fitment dataset covering filters, oil, tires, brakes and batteries, and require every "fits" answer in it to be right.
  Done: `tests/fixtures/golden/fitment.jsonl`, 30 products with over 100 answers. The test allows no wrong answer at all. The products and vehicle needs are illustrative, not taken from manuals; add real ones as they turn up.

### Showing it
- [x] [backend] Return one of four answers with its reason for a chosen vehicle: fits, does not fit, universal or unknown.
  Done: `catalog/fit.py`, returned as `fit` (`answer`, `reason`, `depends_on`) in search, vehicle parts and `/v1/parts/{id}?vehicle=`. A condition in a store note ("except Type R"), inferred fitment and unidentified vehicles give "unknown". The older `fits_vehicle` field stays, null when unknown.
- [x] [frontend] Show the answer and its reason on search results and part pages, with "check your owner's manual" when unknown (blocked: backend).
  Done: a fit note on each result card and on the part page, with the API's reason; "unknown" adds "Check your owner's manual". Checked in a browser against the real API with the demo stores.
  Fixed on the way: store text could close the JSON-LD script tag (HTML injection), the price chart joined different stores into one line, raw feed shipping text ("US:::5.99 USD") reached shoppers, broken category links, stale "Load more" pages.
- [x] [frontend] Ask for the engine or trim when it changes the answer (blocked: backend).
  Done: search and part pages ask only when the answer depends on it, and list the exact versions; the choice is saved and kept in the URL.
  Decision: the question names every fact that decides (engine, trim, drivetrain, body style), since the catalog can depend on any of them.
- [x] [both] Let shoppers filter tires by size and oil by viscosity.
  Done: the API returns the sizes and viscosities found with counts, and the filter panel shows the two groups only when there is something to choose.
  Not seen with real products yet: no approved store sells tires or oil, so it is tested with mock data only.

## Phase 12 - The first four stores

### Checklist for every store
Copy this under a store when its work starts, in Phases 21 and 22.

1. Access approved and recorded in ADR 0005, with the agreed crawl rate.
2. Profile filled in: where to look, how to search and what the store provides.
3. Real pages, feed rows or API responses recorded as fixtures, trimmed to what the tests need, with no keys in them.
4. Failing tests written, then the store's own file in `stores/`.
5. Contract tests pass, and the backup scraper is tried on the same fixtures where it applies.
6. Trial crawl of 100 products.
7. 20 of them checked by hand against the store for price, stock, part number and fitment.
8. Real products added to the golden dataset.
9. Canary pages set and passing.
10. A person enables the store.

### eBay Motors (official API)
- [x] [backend] Get and renew an access token.
  The fetcher only sends GET requests today, and a token needs a POST; tokens must never reach logs or snapshots.
  Done: `adapters/oauth.py` posts the client credentials, keeps the token in memory and renews it 5 minutes before it expires; a form is never sent on to another address.
  Tests check that neither the token nor the secret appears in logs, errors, snapshots or printed objects.
  Also fixed: crash reports to Sentry held addresses, cookies, request contents and local variables by default; all are off now.
  Not tried against eBay itself: that needs a developer key set (human).
- [x] [backend] Search by category and vehicle with the Browse API's `compatibility_filter`.
  Done: `stores/ebay.py`; only exact matches count as fitting, and ten categories whose eBay ids could be confirmed are crawled; others are searched by words.
  Search results lack brand and part number, so a new item is read once in full and later refreshed from the results alone.
  Tested on answers written from eBay's documentation, not recordings; `tests/live/test_ebay_live.py` checks the real API and skips until there is a key set.
- [x] [backend] Spend the 5,000 calls a day on vehicles shoppers asked for first, then popular ones.
  Done: `scraping/vehicles.py` lists the model years shoppers picked most, then 20 best-selling models aged 6 to 14 years.
  Decision: every 4 hours 30 vehicles in 10 categories plus up to 300 new items, 3,600 calls a day; the rest is kept for shoppers' searches.
- [x] [backend] Handle used and remanufactured condition, ended listings and missing part numbers.
  Done: eBay's condition ids map to ours, and "for parts or not working" is left out.
  Ended and sold-out items are not listed; one that disappears from the results goes stale after 5 hours.
  Items without a part number, or with "Does Not Apply", wait for a person in the review queue.
- [x] [backend] Label fitment as supplied by the seller.
  Done: a store file can say `marketplace=True`; the fit answer then ends in "as stated by the seller", and the part page says "As stated by the seller on eBay Motors".
  The label is left out as soon as a store that is not a marketplace says the same.
- [x] [backend] Remove or refresh stored listings within the time the license allows.
  Done: prices are refreshed every 4 hours, unseen listings are hidden after 5 to 6 hours, and listings and stored answers are deleted after 23 to 24 (`delete_after_hours`).
  Assumption: the license could not be read, so 6 hours for showing and 24 for keeping are from memory; a person must confirm them before enabling the store.
  Deleting a listing also deletes its price history, reviews and clicks.

### Advance Auto Parts (feed)
- [x] [backend] Take fitment from the feed, or through matching part numbers when the feed has none.
  Done for any feed: a `fitment` column is read, and a product without one gets the vehicles other stores list for the same brand and part number, or for the same OEM number (shown as not confirmed).
  Tests: `tests/integration/scraping/test_feed_fitment.py`. If Advance's feed names its columns differently, its store file maps them.

### Tire Rack (feed)
- [x] [backend] Fit tires to vehicles through each vehicle's tire sizes from Phase 11.
  Done: a tire from a feed is compared with the front and rear size, load index and speed rating; when one of the two sizes is unknown the answer stays "unknown", never "does not fit".
  Tested on made-up tires; needs vehicle tire sizes loaded with `findparts seed specs`.

### All four together
- [x] [backend] Test that the same part from two stores becomes one part with two offers.
  Done: `test_same_part_from_two_stores_is_one_part` and the feed test above, with different spellings of brand and number.
- [x] [frontend] Replace the invented prices shown under real store names in `src/lib/catalog/mock/` with recorded API data.
  Done differently: there are no recorded prices of real stores until access is approved, so the demo catalog now uses invented stores ("Demo Parts Depot") with `.example` addresses, and a test keeps it so.
  The real API data is what the site shows as soon as `FINDPARTS_API_URL` is set.

## Phase 13 - Searching stores on demand

A shopper sees what the database has at once, while the stores are searched in the background.

- [x] [backend] Add a `store_search` job that runs one query and vehicle against one enabled store, using its `search`.
  Done: `store_search` job and table (migration 0012); it runs `search` for one enabled store and reads at most 11 pages (one page of results and ten products).
  Decision: it is not retried, because the shopper is waiting; the next shopper to ask starts it again.
- [x] [backend] Start it when the database has few results or old prices, for enabled stores whose profile says they can be searched and sell that part type and make.
  Done: `POST /v1/store-searches` starts it when fewer than 10 matching parts have an offer seen in the last 48 hours, for enabled stores whose profile sells the part type and make.
  Decision: the store is asked in the way that answers best (tire size, then part number, then vehicle, then words), within the nearest category it has.
  Decision: the page itself never starts a search; the browser asks after it has rendered.
- [x] [backend] Combine identical searches, and remember "nothing found" for a while so it is not repeated.
  Done: searches that lead to the same store address share one `store_search` row, claimed in one atomic statement.
  Decision: found results are remembered for 6 hours, "nothing found" for 24 hours, a failure for 15 minutes; rows are deleted after 2 days.
- [x] [backend] Use a separate lock from full crawls, so a long crawl never holds up a search, and keep both within the shared rate limit and budget from Phase 9.
  Done: own `search` queue and `search:<store>` lock, and the worker keeps capacity for searches that crawls cannot take; both wait on the same per-store rate limit row.
- [x] [backend] Reserve part of each store's daily budget for searches.
  Done: crawls stop at 80% of the daily limit, and only the search runner may use the rest.
- [x] [backend] Send results through the same matching, fitment and review as crawled products.
  Done: searches use the crawl runner, so matching, fitment, review and expiry apply; only offers a shopper can see are counted as found.
- [x] [backend] Limit how many searches one shopper can trigger, so nobody can use up a store's budget.
  Done: 10 an hour per shopper address (an IPv6 home network counts as one), set by `FINDPARTS_STORE_SEARCHES_PER_SHOPPER_PER_HOUR`; repeating a recent search is free.
  Known limit: counted per API process.
- [x] [backend] Report each store's search progress through the API: searching, done, failed or not supported.
  Done: `GET /v1/store-searches` gives searching, done, failed or not_supported per store, and how many offers were found; a search the worker never finished counts as failed after 10 minutes.
- [x] [frontend] Show the current results at once, then offer new ones without moving what the shopper is reading (blocked: backend).
  Action: the results page renders from our own data, then the browser asks `/api/store-search` and polls every 3 s, for at most 2 minutes.
  Decision: what arrived is offered in a bar at the bottom of the window with a "Show updated results" button; nothing on the page changes until it is pressed.
  Decision: a failed request says nothing, since the shopper already has our own results.
  Also fixed: an empty result with no filter set no longer blames filters.
- [x] [frontend] Say which stores are still being searched, announced to screen readers (blocked: backend).
  Action: the bar is a status region that names the stores being searched and those whose offers arrived; focus moves to it when the button that was pressed disappears.
  Only searches running during this visit are mentioned, because the page already has the results of earlier ones.
- [x] [both] Test that a slow or failing store never delays the page.
  Action: browser tests in `e2e/search.spec.ts` show the results while a store search hangs or fails, and check that a result does not move when offers arrive.
  Action: the backend tests cover that the API answers before any store is asked, and that a failed store search ends as failed.
- [x] [both] End-to-end test: pick a vehicle, search for a part not in the database, see it arrive, and follow the buy link.
  Action: `make store-search-stack` (backend) serves the real API and worker over a throwaway database, and `npm run test:e2e:store-search` (frontend) drives a browser through it; the backend has the same path in `tests/e2e/test_search_to_buy_link.py`.
  Decision: eBay is played by answers in its documented form, because a real key needs a person; the redirect to the store is checked but not followed.

# Part 2 - Build now, nothing needed from a person

Everything here is built and tested on local services and stand-ins, so no account, key or approval holds it up.
Tests use mock data; the separate live suite uses the real service and skips until its key exists.

## Phase 14 - Analytics for every scrape

Every scrape leaves a record when it ends, whether it worked or not: how it went, what failed and where.
Today `crawl_run` keeps totals and up to 20 error texts per run, which `findparts` health checks and alerts read.
It does not say at which step something failed, and errors after the twentieth are only counted.
This belongs before the first real store, so its trial crawl is already measured.

- [x] [backend] Always finish the record, also when a scrape crashes.
  Today a database error or a stopped worker leaves the run "running" for ever, with no counts.
  Close such runs as failed with the reason, and clean up runs left open by a worker that died.
- [x] [backend] Give each run an honest result: succeeded, partly failed, failed or paused (budget or page limit reached).
  Today a run counts as succeeded as soon as one page was fetched, even when no product could be read from any page.
- [x] [backend] Record every failure by where it happened:
  - the step: finding pages, robots.txt, signing in, fetching, parsing, matching or saving;
  - the kind: for example blocked, timeout, HTTP status, missing title or price, or a crash;
  - the place: the page address, the product and field when known, and the snapshot to look at;
  - how often: a count for each step and kind, with a few examples, so a broken store cannot fill the database.
- [x] [backend] Record what a run achieved: products found, new, updated, price changes, removed, sent to review and read by the backup scraper, plus requests used, time taken and what started it (schedule, person or shopper search).
- [x] [backend] Keep each attempt of a retried run.
  Today a retry sets the counts of the failed attempt back to zero, so what went wrong is lost.
- [x] [backend] Keep secrets and shoppers out of it: no tokens, keys or feed logins in addresses or error texts, and no search words from shopper searches.
- [x] [backend] Write one structured log line when a run ends, with the run id, store, result and main failure.
- [x] [backend] Show it: `findparts runs` lists recent runs and `findparts runs ID` shows one with its failures by step; the same through the admin API.
- [x] [backend] Report trends per store over 7 and 30 days: success rate, products per run, most common failures and where they happen, compared with the period before.
- [x] [backend] Alert when a kind of failure is new for a store, or when a run finds far fewer products than usual, even if it succeeded.
  Alerts for failed runs, a low success rate and use of the backup scraper already exist; add the step and kind to them.
- [x] [backend] Delete failure details after 90 days and keep the totals, so trends stay visible.
  Assumption: 90 days is a starting point; snapshots may be deleted sooner under a store's license, so a record must stay readable without its snapshot.
- [x] [backend] Test each step failing with mock data, and check one real run in the live suite against a source we may read.

### Ready for store answers
- [x] [backend] Add an access table to `docs/scrapers.md` with, for each store, the route tried, the date asked, the answer, its date and when to ask again.

## Phase 15 - Sign-in

One library, [Better Auth](https://www.better-auth.com/docs), used as two separate sign-ins: one for admins and one for shoppers.
They are separate because the library does not ask for a second factor on emailed links, so a shared sign-in would let an admin's inbox alone open the admin pages.
The backend's sign-in service, a small Node service beside the API, handles sign-in and the site passes calls to it ([ADR 0016](findparts-backend/docs/adr/0016-sign-in-beside-the-api.md), 2026-12-31); FastAPI checks a short-lived signed token on each call and stays the only owner of car part data.

- [x] [both] Record the design in an ADR: the library, the two sign-ins, and that the site now needs its own database access.
- [x] [both] Give each sign-in its own Postgres schema, with a database user that cannot touch the catalog, and run its migrations on deploy next to Alembic's.
- [x] [backend] Accept signed tokens: check signature, issuer, audience and expiry against the published keys, and never accept a shopper's token on an admin address.
  The admin API keys stay for scripts and the command line.
- [x] [both] Add a local mail catcher to `docker compose`, and one small mail sender that every email goes through.
  It speaks SMTP, which both the mail catcher and Amazon SES accept, so going live changes settings and not code.
- [x] [frontend] Take a visitor's IP address only from the hosting proxy we trust, because the header can be faked.
- [x] [frontend] Limit sign-in attempts, with the counts kept in Postgres so they hold across servers.

### Admin sign-in
- [x] [both] Sign in with a password plus an authenticator app or a backup code.
  Done in e2e with a real TOTP generator and a backup code. Passkeys were removed on 2026-12-31 (owner's decision, ADR 0016).
- [x] [frontend] No sign-up: `create-admin` on the command line makes an admin, and the last admin cannot be removed.
  Done in e2e by making admins with the sign-in service's `create-admin` command and asserting a self-removal is refused.
- [x] [frontend] Sessions end after 12 hours, or 30 minutes unused.
  The idle window is better-auth's `expiresIn` refreshed on every request; a before-hook ends sessions past 12 hours, which better-auth does not model. Unit tests with a fake clock cover both.
  Fixed on 2026-12-31: the browser's cookie ended 30 minutes after signing in even for an admin at work; it now lasts the 12 hours and the service alone counts the unused time.
- [x] [both] Log every sign-in, failed attempt, sign-out and change to an admin account, with time, IP address, browser and result; records can be added but not changed or deleted by the site.
  An Alembic migration adds an append-only `auth_admin.audit_log` table granting `findparts_auth` INSERT and SELECT only, and Better Auth database hooks plus a failed-sign-in hook write each event with its IP address, browser and result; four unit tests cover the events.
- [x] [both] Email every admin when someone signs in from an address that admin has not used before, or when the address changes during a session, with a link that ends that session.
  Phones and home connections change address often, so some of these emails will be harmless.
  Done: the sign-in and session hooks compare the address with the audit log and email every admin through the backend's one mail sender; the link ends that session at once. Unit tests cover a new address, a known one, a moved session and a still one.

### Shopper sign-in
- [x] [frontend] Sign in with an emailed link that works once and expires after 5 minutes; no password to store or leak.
  Done: Better Auth's magic-link plugin on the shopper sign-in, with the link emailed through the backend's one mail sender; the plugin consumes each token on first use and expires it after 5 minutes. Unit tests cover the email and the verify flow.
- [x] [both] Ask for a username when signing up, because it is shown publicly next to the shopper's posts.
  It is unique whatever the capitals, and never the email address.
  Done: the sign-in page emails a one-time link, and a new shopper lands on a page to pick a username.
  The plugin stores it unique whatever the capitals, and separate from the email; an end-to-end test walks the whole flow.
- [x] [backend] Check the username before it is accepted: length and characters, reserved names (admin, support, FindParts, store names), and a list of blocked words that also catches spellings such as "4" for "a".
  A small model then checks what a list misses, through the same small interface as the post check (Phase 19): offensive, sexual, hateful, or posing as someone else.
  Clear names pass, clearly unsuitable ones are refused with a request to pick another, and unsure ones go to the admin queue.
  Done: `usernames.py` folds spellings such as "4" for "a" and refuses reserved names, store names, blocked words and wrong length or characters;
  the small model behind the shared interface refuses what it finds unsuitable, and everything else waits in `username_review`,
  the admin queue, behind endpoints to check, list and decide.
- [x] [both] While a username waits for an admin, or the model is down, the account works but cannot post and the name is not shown.
  Done: the username form sends the name to the backend check first; a refused name shows its reason and stays put,
  and a waiting one shows a "Waiting for a look" panel while the account already works and the name, saved but
  not shown, waits in the admin queue. The gate on posts and on showing the name arrives with the posts in Phase 19.
- [x] [both] Run the same check when a username is changed, and let an admin make a shopper pick a new one.
  Done: every set or change of a name goes through the one check at `/api/usernames`, so a changed name is
  checked the same way; an admin clears a shopper's name at `/api/admin/usernames/reset` and the next pick
  is checked again. The admin queue page that clicks it arrives with Phase 16.
- [x] [frontend] Give the same answer whether or not an address has an account.
  Done: an e2e test compares the whole text of the search results between a signed-out visitor and a signed-in
  shopper, and it is identical; the catalog answer depends on the account only once accounts save things.
- [x] [frontend] Searching, comparing and buying keep working without an account.
  Done: an e2e test searches, opens a part and finds the "Where to buy" comparison and its sponsored buy link
  with no account anywhere; the API-backed suite already walks the buy click-out against the real backend.

## Phase 16 - Admin site

- [x] [frontend] Admin pages at an address nobody links to, kept out of search engines, the sitemap and `robots.txt`; the sign-in protects them, not the address.
  Done: an admin layout carries one noindex rule for every admin page, robots.txt disallows /admin/ and the
  sitemap lists none of it; an e2e test checks all three, and nothing in the public UI links to the address.
- [x] [frontend] Scrape analytics: every run with its result, what failed and where, and trends per store (Phase 14).
  Done: /admin/runs lists every run in the last 7 days with its result and links each to a page with its
  attempts and failures by step and kind, with trends per store against the period before below; the sign-in
  protects the address, and e2e tests walk it signed out, signed in, and into a run.
- [x] [frontend] Store overview: enabled or not, last run, health, access status and how many products wait for review.
  Done: /admin/stores shows one row per store with its enabled flag, access status (robots said no, or readable),
  last run and health over seven days, and the products waiting for review; the scraper health endpoint now
  counts blocked access and waiting products per store, and e2e walks the page signed out and signed in.
- [x] [frontend] Product match queue: approve, reject or correct (the API exists).
  Done: /admin/reviews lists every product waiting for a match, newest first, with the store, the cataloger's
  best guess and how sure it is; Approve and Reject decide at once, and Correct searches the catalog and
  matches the product to a part the admin picks; unit tests cover the controls and the route, and an e2e test
  walks all three decisions against the real backend.
- [x] [frontend] Queue of shopper posts the check could not decide, oldest first, showing how many later posts of the same deal wait behind each (Phase 19).
  Done: `/admin/post-queue` lists the posts the check could not decide, oldest first, with how many later
  posts of the same deal wait behind each; an admin approves or refuses and the queue refreshes.
- [x] [frontend] Queue of usernames the check could not decide (Phase 15).
  Done: /admin/usernames lists every waiting name, oldest first, with the shopper, when it was asked and why
  it waits; Accept and Refuse decide, and "Make pick a new name" clears the name so the shopper picks again;
  unit tests cover the controls and the route, and e2e walks the page and an acceptance against the real backend.
- [x] [frontend] Post analytics over 7 and 30 days, each number leading to the posts behind it (Phase 19):
  Done: `/admin/post-analytics` shows both windows side by side, with the totals, the shoppers, the sites
  and the deals posted again, each from the same endpoint the backend records for.
  - totals: posted, approved, refused, waiting, and how long a decision takes;
  - shoppers: who has posts refused or hits the daily limit, how often and why;
  - sites: which are blocked or cannot be read, how often they are posted, and why;
  - duplicates: which deals are posted again, how often, by whom, and who was first.
- [x] [frontend] Sign-in log with filters, and a list of open sessions that can be ended.
  Done: /admin/sign-in-log reads the append-only audit log newest first and filters it by event and by address
  or IP; below it, every session still open with its address, times and IP, each with an End link that ends it
  at once; unit tests cover the reads and e2e walks the page, the sessions and a filter.
- [x] [both] Log every admin action with who did it, when, and the value before and after.
  Done: a migration adds the append-only auth_admin.admin_action table, and every decision the admin site
  makes writes who did it, when and the value before and after: a match-queue decision, a username decision,
  a cleared username and an ended session; unit tests cover the write and each route.
- [x] [both] Test that signed-out visitors and shoppers get nothing from any admin page or address.
  Done: e2e/admin-guards walks all five admin pages signed out and signed in as a shopper: every page sends
  them to the sign-in, and the admin route handlers answer 401 to both strangers.

## Phase 17 - Shopper accounts

- [x] [both] Save vehicles to the account, and bring over the one already remembered in the browser.
  Done: the picker saves a chosen vehicle to the shopper's account through /api/shopper/vehicles, and the
  backend keeps one saved_vehicle row per vehicle, a re-save updating its label; when a signed-in shopper's
  account is first asked for its list, the vehicle the browser cookie remembers is brought over into it, and a
  signed-out visitor's choice stays in the browser; e2e walks all three.
- [x] [both] Save parts and searches a shopper is interested in, from the results and the part page.
  Done: the part page carries "Save this part" and the results page "Save this search"; both post to
  /api/shopper/saved-parts and /api/shopper/saved-searches, which save one row per choice to the signed-in
  shopper's account (a visitor is asked to sign in instead); integration and e2e tests walk both flows.
- [x] [frontend] Account page: saved vehicles, saved parts, posts, email choices and sessions.
  Done: /account lists the saved vehicles, parts and searches with a forget button for each, an email
  choices form for the two deal-email channels (both off until turned on), and the open sessions with an
  end button; the posts section states plainly that nothing is posted yet until posts arrive in Phase 19.
  The navbar's sign-in link becomes an account link once a shopper is signed in.
- [x] [both] Download my data, and delete my account with everything tied to it.
  Done: the account page offers "Download my data" as one named JSON file of everything the account holds,
  and "Delete my account" asks first, then takes the sign-in, the saved rows and the review rows with it;
  e2e downloads, deletes and checks the account is gone.
- [x] [frontend] Update the privacy page and terms for accounts, emails and posts, for a person to approve in Phase 20.
  Done: the privacy page now covers what an account holds, the sign-in and session cookies, the deal emails and
  flyers (off until turned on, Amazon delivers and may store and scan them), and the public username and posts with
  their outside check; the terms cover accounts and names, posts, and the emails a shopper asked for.
- [x] [frontend] Keyboard, axe and visual tests for every new page.
  Done: the sign-in, account and five admin pages now join the axe sweep, the visual snapshots, and the
  keyboard sweep (signing in with the keyboard alone, and every stop on the account page showing its
  focus); the sign-in pages' eyebrow text darkened to meet the contrast axe asked for.

## Phase 18 - Deal emails and flyers

Emails go out through Amazon SES, whose [terms](https://aws.amazon.com/service-terms/) (section 15) and [sending rules](https://docs.aws.amazon.com/ses/latest/dg/faqs-enforcement.html) shape this phase.
Until Phase 23 connects it, everything is built and tested with the local mail catcher.

- [x] [backend] After each price refresh, find saved parts that got cheaper, are cheaper at another store, or are back in stock; compare price plus shipping, and only offers that fit the saved vehicle.
  Done: every crawl that refreshed prices scans the saved parts through deals.py, which weighs each
  part's best offer by price plus shipping, keeps only offers that fit a saved vehicle, and names the
  news as cheaper, cheaper at another store or back in stock; five integration tests walk each kind.
- [x] [backend] Remember the price last mentioned to each shopper, so the same news is never sent twice.
  Done: the deal_state row is exactly this memory - one row per shopper and saved part holding the price,
  the store and the stock last mentioned, updated only when news is named; the tests assert a second scan
  of the same offer names nothing.
- [x] [backend] Check the offer again just before sending, so an ended deal is not announced.
  Done: send_deal_emails weighs the part's best offer again at the moment the mail goes; if the offer that
  made the news is gone or moved, the email is skipped and the news stays due for the next run.
- [x] [backend] Let shoppers choose at once, daily, weekly or off, and a target price; daily is the default, and at most one email a day unless they chose "at once".
  Done: the email choices form carries the frequency choice (at once, daily or weekly, daily the default)
  and the saved parts row carries the target price; the sender holds a shopper to their frequency and to
  one email a day unless they chose at once, and integration tests walk the cap and the next-day news.
- [x] [backend] Unsubscribe with one click and without signing in, in every email.
  Done: every deal email carries its own unsubscribe token linking to /unsubscribe, which needs no sign-in
  and turns the deal emails off; the token is minted with the shopper's choice row.
- [x] [backend] Leave out stores whose license does not allow their prices in emails; a store's profile says so, and "not allowed" is the default.
  Done: the store row carries email_prices_allowed, false by default, and deals.py weighs only the stores
  whose profile allows it; the seed turns it on for the demo stores, which say so in their profiles.
- [x] [backend] Retry failed emails and never send one twice; keep our own record of what was sent, because the SES pages we read mention no protection against duplicates.
  Done: deal_email is the record - written before the mail leaves and stamped after, so a retry resends the
  unsent row instead of sending twice, and the news stays due until it is sent and remembered.
- [x] [backend] Read the bounce and complaint notices from SES, check that they really come from Amazon, and stop writing to those addresses.
  Tested with written notices; a real one is checked in Phase 23.
  Done: `ops/sns.py` checks Amazon's signature and our own topic before mail_health keeps a notice, and the addresses it names are
  left alone by the deal emails and the flyers; the notices arrive through POST /v1/mail/notices.
- [x] [backend] Alert the admins well before Amazon's limits, at 1% bounces or 0.05% complaints, and pause deal emails and flyers at 2% or 0.1%, so sign-in emails keep working.
  Done: mail_limits weighs the notices against the sent count, check_mail_limits alerts once per level per
  day, and the pause holds the deal emails and the flyers while sign-in mail keeps going; the tests walk the
  alert limit, the pause and the once-a-day alert.
- [x] [both] Ask for deal emails and flyers separately, both off until the shopper turns them on, and record when and where they agreed.
  Done: the account page's form asks for the two channels apart, both off until turned on, and the choice row
  keeps each agreement moment and where it was given; the tests assert the moments survive off-on-off.
  Amazon allows only emails people explicitly asked for, and someone who wants price alerts has not asked for flyers.
- [x] [both] Flyers: an admin writes one, previews it, sends a test to themselves, and then sends it to the shoppers who asked for flyers.
  Done: /admin/flyers carries the form with the preview beside it; keeping the draft is what the test send
  and the send act on, the test goes to the signed-in admin and is read in the mail catcher by the e2e test,
  and the send reaches the shoppers whose choice asked for flyers while flyer_send keeps it from going twice.
- [x] [backend] Send sign-in emails from one subdomain, and deal emails and flyers from another, so complaints about flyers are less likely to hurt sign-in.
  Done: send_mail takes the sender it is asked for, and the settings carry a second address (deals@) that the
  deal emails and flyers go from while sign-in mail keeps the no-reply one.
- [x] [backend] Put full links to our own site in emails, never shortened ones, and show our postal address in every deal email and flyer.
  Done: deal emails carry the full https link to the part and to the unsubscribe page, and close with the
  postal address from the settings; the body is built and asserted in the integration tests.
- [x] [both] End-to-end test: save a part, lower its price, read the email in the mail catcher, follow it to the deal, unsubscribe.
  Done: e2e/deal-emails signs in, saves a part, turns the deal emails on at once, drops the price through the
  database, runs the deals command, reads the mail in Mailpit, follows its link to the part page and leaves
  through the unsubscribe link; the account page then shows the deal emails off.

## Phase 19 - Deals posted by shoppers

Only a registered shopper with an accepted username can post: a link, or a store and a part name in any order.
Nothing is shown before it passes the check.

- [x] [both] A post form with one box that takes a link or free text, and shows what was understood before sending.
  Done: the part page carries one box; under it, what was understood - the link and its site, or words only -
  updates as the shopper types, and the post waits for the check before anything is shown.
- [x] [backend] Cheap rules first: a limit per shopper and day, blocked sites, and links that are not plain web addresses.
  Done: `cheap_refusal()` in `posts.py` refuses on the daily limit, a blocked site or a link that is not a plain
  web address, before the model is called; the tests refuse without any model at all.
- [x] [backend] First in, first out: posts are checked in the order the server received them, and the first good post of a deal gets the credit.
  Done: `check_waiting_posts()` works oldest first and `first_post_of()` gives the credit to the first approved
  post of a deal; the later ones are refused as duplicates and point at the post that came first.
  - Two posts are the same deal when they lead to the same product at the same store, also when the links differ in tracking tags or redirects, or one is a link and the other a store and part name.
  - A later post of the same deal waits until the earlier one is decided, also when that one is in the admin queue.
  - If the earlier post is approved, the later ones are refused as duplicates; if it is refused, the next in line is checked.
  - A post waiting for an admin holds up only posts of the same deal, not everyone else's.
  - Once a deal has ended, it can be posted again and the new poster gets the credit.
- [x] [backend] Test the order with two posts of one deal arriving at the same moment, and with several workers running: exactly one is approved, and it is the first.
  Done: two workers check the same queue at the same moment in the integration tests; the first post is approved
  once and the second refused, because a post is never a duplicate of its own work.
- [x] [backend] Open a posted page safely: only public addresses, also after redirects, with limits on size and time.
  Done: `open_page()` follows redirects at most five times, opens only public addresses, stops at the size and
  time limits, and asks robots.txt first - an unreadable file says yes, a refused one sends it to a person.
  It is opened only when robots.txt allows it and the store has not refused or banned automated access; otherwise a person decides.
- [x] [backend] For a post without a link, look for the store and part in our own catalog; if it is not there, a person decides.
  Done: `catalog_part_by_text()` matches the words against our own catalog; a match still goes to the model, a miss waits in
  the admin queue.
- [x] [backend] Check the post and page text with a small model, returning a fixed set of answers:
  Done: `post_check_prompt()` and `POST_CHECK_SCHEMA` ask Claude Haiku 5.5 through the shared `StructuredModel`
  interface; the unit tests run a stand-in model and the live suite the real one.
  - is it a car part, tool or fluid someone can buy;
  - is it free of sexual, hateful, illegal and scam content;
  - do the part, price, currency and stock on the page match the post;
  - how sure it is, with a short reason.
  Model: Claude Haiku 5.5 with structured outputs, behind one small interface so it can be swapped.
- [x] [backend] Treat the post and page as untrusted text: the model gets no tools and can take no action, and it is never told who posted.
  Done: the model answers one fixed JSON object and nothing else; the prompt carries the words and the page,
  never the shopper.
- [x] [backend] Let code, not the model, make the decision: approve when every answer is clear, reject when the content is clearly unsuitable or not about car parts, and send everything else to the admin queue.
  Done: `decide()` makes that choice from the fixed answers; a page that could not be read is never approved.
  A deal whose page could not be read is never approved automatically.
- [x] [backend] Keep the answer, reason, model and decision for each post, and let an admin overrule it.
  Done: every post keeps its answer, reason, model and decision; `/admin/post-queue` lets a person approve or
  refuse over the top.
- [x] [backend] Record every refusal for the analytics in Phase 16: the shopper, the site, the reason, and for a duplicate the post that came first.
  Done: the post row carries shopper, host, reason and duplicate_of; the analytics page reads them.
- [x] [backend] Set a daily spending limit; when it is reached or the model is down, posts wait and nothing is let through.
  Done: `moderation_daily_limit` counts the day's checks; at the limit or with the model down, posts stay
  waiting and the queue keeps its order.
- [x] [both] Show approved posts as "Found by USERNAME" with the date checked, apart from store offers and never as "best price"; fit stays "unknown" unless our own data knows it.
  Done: the part page shows approved posts under "Deals shoppers found", each with the username of whoever
  found it and the date checked, apart from the store offers above.
- [x] [both] When an account is deleted, its posts are deleted too, so no username stays behind.
  Done: deleting an account deletes its posts, reports and the name with them.
- [x] [backend] Check approved posts again every day, and hide those that ended, changed price or can no longer be read.
  Done: `recheck_posts` runs each night: a post whose deal ended, whose offer changed or whose page cannot be
  read is hidden.
- [x] [both] Tell the shopper the outcome with the reason, such as "someone posted this deal before you", let them delete a post, and let anyone report one; reports go to the admin queue.
  Done: the account page lists every post with its status and reason, with delete and report buttons; the
  reports land in the admin review queue.
- [x] [backend] Build a labelled set of at least 100 made-up posts (good, unrelated, unsuitable, scams, and pages that try to give the model orders).
  Done: `tests/support/labelled_posts.py` holds 125 made-up posts in five kinds with the fate each promises;
  the unit tests run them through the code with a stand-in model and the live suite through the real one.
  The unit tests use a stand-in model; the live suite runs the set against the real one, and no unsuitable post may be approved.
- [x] [both] End-to-end test: post a link, see it shown with the username, see a second shopper refused as a duplicate, and see an unsuitable one refused.
  Done: `e2e/post-flow.spec.ts` posts a link against a stub model, sees it shown with the username, a second
  shopper refused as a duplicate, an odd page overruled from the admin queue and an unsuitable one refused.

## Phase 25 - Saved search alerts: the third scrape flow

The third scrape flow: a search a shopper saved is refreshed, and its news announced.
It is numbered after Part 3's phases because it was planned after them, but it is Part 2 work: it needs nothing from a person.
The design is [ADR 0014](findparts-backend/docs/adr/0014-saved-search-alerts.md).

- [x] [backend] Record the design as an ADR: the refresh trigger, the diff rule and the email channel.
  Done: ADR 0014. A saved search is refreshed after every crawl that refreshed prices and when a shopper saves or opens one;
  the diff compares the best offer (price plus shipping) across the whole result set against the best offer last shown;
  the email goes through its own `search_emails` channel, separate from deal emails.
- [x] [backend] Remember what was last shown: a `saved_search_state` row per shopper and saved search,
  holding the best offer last mentioned, so the same news never arrives twice; and a `search_email` record row
  so a retry never sends twice. One migration adds both plus the `search_emails` and `search_frequency` columns
  on the email choices. Tests first.
  Done: migration 0030 plus `SavedSearchState` and `SearchEmail` in `db/models.py`; `ops/saved_searches.py` tests.
- [x] [backend] The service `ops/saved_searches.py`: the best offer across a saved search's whole result set
  (only offers that fit a saved vehicle, only stores whose license allows their prices in emails), the news
  (cheaper, cheaper at another store, back in stock), the sender with its frequency cap and unsubscribe, and
  the refresh that re-queues the store searches through the on-demand path. Tests first, one per news kind.
  Done: 13 tests in `tests/integration/test_saved_searches.py`, one per news kind and per cap.
- [x] [backend] Wire the refresh and the news into the crawl tasks, so every crawl that refreshed prices
  refreshes the saved searches and sends their due emails; a failing refresh never fails the crawl.
  Done: `crawl_store` and `crawl_url` call the refresh and the send after the deal scan, each swallowing its own failure.
- [x] [backend] API surface: an endpoint that refreshes one shopper's saved searches (sweep the news on
  current data, queue the store searches) and returns each search's news; saving a search queues its first
  refresh. Regenerate the OpenAPI spec and cover both with contract tests.
  Done: `POST /v1/shoppers/{shopper_id}/saved-searches/refresh`; the save queues too; the spec and the
  frontend types are regenerated and contract-tested.
- [x] [frontend] Account page: each saved search shows its latest news, a refresh button, and the new email
  channel in the choices form (off until turned on); the privacy and terms copy names the channel.
  Done: the news badge, `RefreshSearchesButton`, the `Search updates` channel and its frequency, and the copy.
- [x] [frontend] Save moment: saving a search queues its first refresh, so the shopper hears back without waiting for the next crawl.
  Done: `save_search` queues the first refresh; the account page also refreshes when it loads.
- [x] [both] End-to-end test: sign in, save a tire search, drop a price, run the refresh, see the news on the
  account page and the email in the mail catcher, follow its link, unsubscribe.
  Done: `e2e/search-alerts.spec.ts`, two tests: the email end to end, and the news badge with its refresh button.
- [x] [backend] Docs: the flow in the runbook, and `shortcut:` comments wherever the code defers.
  Done: the runbook's "Saved search alerts" section and the shortcut comments in the tasks and the button.

## Phase 26 - The scraper repo: a stateless service that reads stores

The scraping library moves out of the backend into a third repo, `findparts-scraper`, a stateless HTTP service with no database: the backend asks it to scrape a store, it crawls the store and hands back products, deals and raw pages, and keeps nothing; the backend stores and serves the results.
It is numbered after Part 3's phases because it was planned after them, but it is Part 2 work: it needs nothing from a person.
Each repo tests as if the other does not exist: the scraper against its own copies of the domain vocabulary and the category tree, the backend against its own copies of the store files until the rewiring lands.

- [x] [scraper] Repo skeleton and the moved library: the fetcher, the browser fetching, per-store rate limiting, the `StoreAdapter` contract and store profiles, the four store files and the demo stores, the shared readers (schema.org, feeds, JSON APIs, deals), the backup scraper, shipping and the wire types, with the recorded fixtures and the contract tests.
  Done: `findparts-scraper` at `github.com/mkamran67/findparts-scraper`, 241 tests green, ruff and mypy strict clean; the backend keeps its copy of the library until the rewiring, then drops it.
- [x] [scraper] The crawl loop and the server: the crawl loop (discovery, fetch, follow links, parse, detail pages) with no database writes; a FastAPI service with `POST /scrapes` (start a crawl, get an id), `GET /scrapes/{id}` (status), `GET /scrapes/{id}/result` (serve the payload and drop it from memory), `POST /parse` (re-parse a stored page), `GET /stores` (store definitions and profiles for seeding and affiliate parameters) and `GET /health`.
  Done: `crawl.py` and `server.py`; the backend passes the context only it has (known listings, resolved vehicles, a paused round's pages) and the store's remaining daily budget; results live in memory, are cleaned after the backend pulls them, and are capped so an abandoned scrape cannot leak; 282 tests green, 95% coverage.
- [x] [backend] Rewire the backend onto the service: an env var for the scraper URL (`FINDPARTS_SCRAPER_URL`); `CrawlRunner` becomes a client that gathers context from the database, calls the scraper and stores what comes back; store definitions, profiles and affiliate parameters come from `GET /stores`; `RawSnapshot` storage, cataloging, `CrawlRun` and the scheduling stay.
  Done: `FINDPARTS_SCRAPER_URL` in the settings and `.env.example`; the runner sends one crawl request per crawl and stores what the service read, and the tests crawl through an in-process copy of the service so they keep their fetchers.
  `StoreRegistry` reads the store definitions from `GET /stores`, with the backend's own copy of the store files underneath it, so a worker or an API that starts before the service still works; the canary reads its pages through the service as a crawl does, and reprocessing re-parses through `POST /parse`.
  1456 tests green, ruff and mypy strict clean.
- [x] [both] Deployment: the scraper gets its own image, with the headless browser in it (which the worker image then loses), and joins the compose file and `setup.sh`; the backend's worker keeps its jobs but no longer fetches.
  Done: `docker/scraper.Dockerfile` in the scraper repo carries Camoucat and the browser's system libraries; the worker image loses both. Compose builds the scraper from the sibling repo and publishes it on host port 8010, because the API owns 8000; `setup.sh` clones the scraper repo when missing and starts it beside the rest. On the host, `FINDPARTS_SCRAPER_URL` now points at 8010.
  Proven on the running stack: a real carid price crawl went worker -> scraper -> browser -> carid.com and cataloged two products, and the canary read a store page through the service. The worker now registers the demo store files too, so a seeded demo store is no longer "no store file".
  `deploy.sh` in the scraper repo deploys it on a Linux machine: checks docker, git and curl, pulls the latest code, builds the image and replaces the running container.
  Scraper production home decided: its own Linux machine at http://findparts.gleeze.com:8010, no CI/CD there - `deploy.sh` in the scraper repo gets it up and running; health and /stores verified on it. The backend takes that URL as its FINDPARTS_SCRAPER_URL secret; the runbook carries the command. Compose remains the dev-on-a-box path.

## Phase 27 - An admin page that starts, watches and corrects scrapes

Until now the admin pages only read: a crawl could be started from the command line or the schedule alone, a running crawl showed nothing until it ended, and the next crawl overwrote anything a person changed.
Like Phase 26 it is numbered after Part 3's phases but belongs to Part 2: it needs nothing from a person.
Deploy the scraper first, then the backend, then the frontend.

- [x] [scraper] `GET /scrapes/{id}` says how far a running scrape is: pages fetched, products found and errors so far.
- [x] [backend] `POST /v1/admin/scrapes` starts a catalog, prices or deals crawl of one store or of every enabled store, and answers per store: queued, already queued, disabled, daily budget spent, or no deals page.
- [x] [backend] A running crawl saves its stage (reading or saving) and its progress every few seconds, and tolerates a scraper that sends none.
- [x] [backend] `GET /v1/admin/scrapes/current` lists the running and queued crawls, and says when nothing is picking them up.
- [x] [backend] `crawl_run_item` keeps what each run did to each product or deal, for 90 days; `GET /v1/admin/runs/{id}/items` pages through it by outcome, and the runs carry their new, updated, price-change, review and removed counts.
- [x] [backend] Admin search over parts, listings and store deals, including hidden ones.
- [x] [backend] Edit a part, a listing or a store deal; a correction is kept beside the store's value, survives the next crawl, can be undone, and is refused when the row changed since it was opened.
- [x] [backend] The demo stores stay crawlable after seeding (the open bug in `ISSUES.md`).
- [x] [frontend] `/admin`: start a scrape, watch the current ones live, recent scrapes, and links to every admin page; "Scrape now" on each row of `/admin/stores`.
- [x] [frontend] The items of a run on its page, each linking to its edit page.
- [x] [frontend] `/admin/catalog`: search and edit forms, a "corrected" mark and "Use the store's value"; every scrape start and edit goes to the admin action log.
- [x] [both] Migrations up and down, the OpenAPI spec and types, and the guard, axe, keyboard and visual tests cover the new pages.
- [x] [both] Browser walk: start one demo store, watch it, open its items, correct a price, scrape again, and the correction holds.

# Part 3 - Needs a person, an account or a store's approval

All of this is still needed before production; it comes later only so that it does not hold up Part 2.
Store applications can be sent at any time, and the sooner the better, because answers can take weeks.

## Phase 20 - Your decisions, accounts and approvals

### Decisions already built on
- [x] [backend] (human) Choose the backend stack.
  Recommendation: Python 3.13, FastAPI, SQLAlchemy 2 + Alembic, PostgreSQL, httpx + Playwright for scraping.
  Python has the strongest scraping and parsing ecosystem.
  Accepted on 2026-12-27 in [ADR 0001](findparts-backend/docs/adr/0001-backend-stack.md).
- [x] [backend] (human) Choose the job queue and scheduler (recommendation: a Postgres-backed queue such as Procrastinate, to avoid running Redis early on).
  Accepted on 2026-12-27 in [ADR 0002](findparts-backend/docs/adr/0002-job-queue.md) (Procrastinate).
- [x] [backend] (human) Choose the launch region and currency (decides which stores and which vehicle data sources apply).
  Accepted on 2026-12-27 in [ADR 0003](findparts-backend/docs/adr/0003-launch-region.md) (US, USD, NHTSA vPIC).
- [x] [backend] (human) Sign off ADR 0010, one scraper per store with the general scraper as backup, superseding [ADR 0004](findparts-backend/docs/adr/0004-first-stores.md), which chose shared adapters configured per store.
  Accepted on 2026-12-27 in [ADR 0010](findparts-backend/docs/adr/0010-one-scraper-per-store.md).
- [x] [backend] (human) Sign off ADR 0011, the fitment and vehicle spec model (Phase 11), using free data sources only.
  A vehicle with no known spec shows "check your owner's manual" instead of a guess.
  Accepted on 2026-12-27 in [ADR 0011](findparts-backend/docs/adr/0011-fitment-and-vehicle-specs.md).

### Hosting and vendors
- [x] [both] (human) Choose hosting for the API, worker, Postgres and the frontend, keeping the frontend close to the API, in the same region, so server-rendered pages stay fast.
  Backend: accepted on 2026-12-27 in [ADR 0006](findparts-backend/docs/adr/0006-hosting.md) (Fly.io with managed Postgres), superseded on 2026-12-31 by [ADR 0015](findparts-backend/docs/adr/0015-hosting-on-one-machine.md): one InterServer Ubuntu machine.
  Frontend: Vercel, chosen on 2026-12-31, which supports Cache Components and Partial Prerendering with no extra work.
  The sign-in runs beside the API ([ADR 0016](findparts-backend/docs/adr/0016-sign-in-beside-the-api.md)), so Vercel never connects to the database.
- [x] [both] (human) Choose an email provider.
  Picked: Amazon SES, sending from the owner's domain findparts.org, which is connected close to production (Phase 23).
- [ ] [both] (human) Ask AWS whether price alerts and flyers with affiliate links to stores are allowed for shoppers who asked for them.
  Its terms do not mention affiliate links; if the answer is no, only the mail settings change to another provider.
- [ ] [both] (human) Choose the postal address shown in deal emails and flyers.
- [ ] [backend] (human) Get an Anthropic API key for checking posts, and set its monthly spending limit.
  Then run the labelled posts of Phase 19 in the live suite, and adjust until it passes.
- [ ] [both] (human) Name the admins and where their alerts go.
- [ ] [frontend] Cookie consent, if Phase 20 picks analytics that need it.
  The analytics chosen on 2027-01-01, Vercel Web Analytics, sets no cookie.
  Stays open until a person decides whether a banner is needed.
- [ ] [frontend] Error reporting for server and browser (for example Sentry), with source maps uploaded on build and a test error seen in the dashboard.
  Partly done: server errors are logged with the request id and the reference the shopper sees (`onRequestError` in `src/instrumentation.ts`).
  Waiting for a vendor account: browser errors, source maps and the test error in a dashboard.

### Product and content
- [ ] [both] (human) Decide where ratings and reviews come from, or leave them out.
  The frontend mock shows star ratings, review counts and named reviews marked "Verified purchase", and claims every review is tied to a confirmed store purchase.
  None of that data exists in the backend, so shipping it would mean publishing fabricated reviews.
  Options: drop ratings and reviews (recommended), license them from a provider, or build first-party reviews (needs accounts, purchase verification and moderation).
  If they are kept later, they need a backend `Review` model, a source (licensed or first-party), purchase verification and moderation, and the seed data must never contain made-up reviews.
- [ ] [both] (human) Decide who owns the maintenance schedule data.
  Recommendation: keep the generic intervals as reviewed static content in the frontend for launch, with the disclaimer, and treat per-vehicle schedules from manufacturer data as a later backend feature.
- [ ] [both] (human) Choose the vehicle picker order.
  The mock asks Year, then Make, then Model; the API is built Make, then Model, then Year.
  Either change the UI order (no backend work) or add year-first endpoints.
- [ ] [frontend] (human) Provide the brand assets: logo, favicon set, social image, and licensed photography to replace the AI-generated `readdy.ai` placeholders.
- [ ] [frontend] (human) Choose analytics and error-reporting vendors, and whether a cookie consent banner is needed.
  Analytics: Vercel Web Analytics, chosen on 2027-01-01.
- [ ] [both] (human) Approve the privacy page and terms for accounts, deal emails and shopper posts, including that usernames are public, that usernames and posts are checked by an outside AI service, and that Amazon delivers our emails and may store and scan them.

### Store terms and access
- [ ] [backend] (human) Do a legal and terms-of-service review for each chosen store.
  Prefer official APIs, affiliate product feeds or partner agreements where they exist, and only scrape where it is allowed.
  Needs a human (legal).
  The policy and per-store checklist are in [ADR 0005](findparts-backend/docs/adr/0005-legal-review.md); every store is seeded disabled until its review is signed off.
- [ ] [backend] (human) Read the terms that could not be loaded: RockAuto, PartsGeek, Summit Racing, SimpleTire, RealTruck and the eBay API license.
- [ ] [backend] (human) Read the terms of every other store before its scraper is started.
- [ ] [backend] (human) Record approved or rejected, with reviewer and date, for each store in [ADR 0005](findparts-backend/docs/adr/0005-legal-review.md).
  If one of the first four refuses, take the next store from the same group.
- [ ] [backend] (human) Apply to all 50 stores early and side by side, because their answers take the longest; the "Get access" item under each store says what to ask for.

### Access for the first four stores
- [ ] [backend] (human) eBay Motors: join the developer program and get a production keyset.
- [ ] [backend] (human) eBay Motors: confirm the license allows price comparison next to other stores, price history, and how long listings may be stored.
  Do this before building, because it decides what we may save.
- [ ] [backend] (human) Advance Auto Parts: join the affiliate program on Impact and ask for a product feed with part numbers and fitment.
- [ ] [backend] (human) ToyotaPartsDeal: find its terms, and ask for a feed or permission to crawl.
- [ ] [backend] (human) Tire Rack: ask for a product feed with size, load index and speed rating.

### When a store says no
1. Try the next route the store allows: API, then feed, then agreement, then crawling where its terms and robots.txt allow it.
2. When every route is refused, record "rejected" with the reason and date in ADR 0005, tick the store as `[x] Rejected (date): reason`, and remove its open sub-items.
3. No answer after 30 days and one reminder counts as "no answer": treat it as a refusal, and note when to ask again.
4. Never work around a refusal, and never start a scraper on a guess.

The goal is a working scraper for every store that agrees and a recorded answer for every store that does not, not 50 scrapers at any price.

### Data checks by a person
- [ ] [backend] (human) Spot-check 50 vehicles across makes and decades against another source.
- [ ] [backend] (human) Have someone who knows car parts review the category tree and rules.
- [ ] [backend] (human) Enter specs from owner's manuals for the 50 most common vehicles, citing the manual and page.

## Phase 21 - The first four stores, once access is granted

Follows the ten-step checklist in Phase 12, where the finished work on these stores is listed.

### eBay Motors (official API) - with keys
- [ ] [backend] Prove the scraper against the real API; so far it has only read answers written from eBay's documentation.
  Waiting for the developer keys from Phase 20.
  - [ ] [backend] Run `make test-live` with the key set, and fix what differs from the documentation.
  - [ ] [backend] Replace the written answers with recorded ones, trimmed and without keys or seller details.
  - [ ] [backend] Confirm the ten category ids, and that `compatibility_filter` returns parts that really fit.
  - [ ] [backend] Trial crawl of 100 products, and compare the calls it uses with the plan of 3,600 a day.
  - [ ] [backend] (human) Check 20 of them by hand against eBay for price, stock, part number and fitment.
- [ ] [backend] Decide how long to show and keep listings once the license is read, and change the assumed 6 and 24 hours if needed.
- [ ] [backend] Complete the store checklist and enable it.
  Waiting for people: developer keys, confirmation of how long the license lets us show and keep listings, the legal review, and someone to enable it.

### Advance Auto Parts - with a feed
- [ ] [backend] Download and read the feed, including removed products.
  Ready: feeds in the Google Merchant CSV layout are downloaded, read and refreshed, and products that drop out go stale and are hidden.
  Waiting for access: the format Advance's affiliate network delivers (columns, compression, login) is unknown, so nothing was invented for it.
- [ ] [backend] Complete the store checklist and enable it.
  Waiting for access to the feed, the legal review and a person to enable it.

### ToyotaPartsDeal - with a feed or approval
- [ ] [backend] Read Toyota part numbers, replaced part numbers and the vehicles listed for each part.
  Waiting for access: no feed and no approval to crawl, so there are no pages to write it against.
  The database already has a "superseded" kind of number; the scraper's product type gets a field for it when a store provides one.
- [ ] [backend] Keep the code its six sister sites could share in a helper, while each site keeps its own scraper.
  Waiting for the scraper above: a helper written before the first site's pages are known would be a guess.
- [ ] [backend] Complete the store checklist and enable it.
  Waiting for a feed or approval to crawl, the legal review and a person to enable it.

### Tire Rack - with a feed
- [ ] [backend] Read tire size, load index, speed rating and season.
  Ready: all four are read from titles, and from the `size` and `product_detail` columns of the Google Merchant layout.
  Waiting for Tire Rack's feed to see which columns it really uses.
- [ ] [backend] Complete the store checklist and enable it.
  Waiting for access to the feed, the legal review and a person to enable it.

### All four
- [ ] [backend] Track how many products each store sends to review, and fix the most common reasons.
  Tracking is done: `findparts reviews` prints it per store with the reasons, most common first.
  Fixing the common reasons waits for a real crawl: the demo stores send nothing to review.
- [x] [both] End-to-end test per store, from picking a vehicle to the buy link.
  Done: `tests/e2e/test_store_buy_link.py` seeds and enables every store with recorded pages,
  crawls it through the local copies via the job queue, then browses, reaches a listing whose
  buy link stays at the store, and - where the store says fitment - walks a shopper's vehicle to
  the same part. One parameterised case per store; 5 stores today.
  Done for eBay, played by answers in its documented form: `tests/e2e/test_search_to_buy_link.py` and `npm run test:e2e:store-search`.
  The other three wait for access to their feeds or pages.

## Phase 22 - The remaining 46 stores

Each store gets its own scraper and follows the Phase 12 checklist, whose ten steps are grouped into the four sub-items under each store.
Tick a store when its four sub-items are done, or when it is rejected (see "When a store says no" in Phase 20).
The access route after each name is what to try first, from `docs/scrapers.md` and the terms checked in Phase 8; "crawl" always means only if the terms and robots.txt allow it.
Within a wave, start with whichever store grants access first.
No store here has been started except PartsGeek, CARiD and Detroit Axle, whose scrapers were written from recorded pages: each of the others waits for a feed, an API key, an agreement or a crawl approval, and a scraper written without seeing a store's data would be a guess.

### Wave 2 - General parts and marketplaces
- [ ] [backend] RockAuto (rockauto.com): agreement.
  - [ ] [backend] (human) Get access: ask for written permission and the way the store wants its data read; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] AutoZone (autozone.com): feed.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] NAPA (napaonline.com): feed.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] O'Reilly Auto Parts (oreillyauto.com): agreement.
  - [ ] [backend] (human) Get access: ask for written permission and the way the store wants its data read; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] CarParts.com (carparts.com): feed; its terms ban crawling.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment, or else written permission; crawling is not an option; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] 1A Auto (1aauto.com): feed or written consent; its terms allow only personal use.
  - [ ] [backend] (human) Get access: ask for a product feed, or written consent to use its product data commercially; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] PartsGeek (partsgeek.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [x] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
    Done: `src/findparts/stores/partsgeek.py` reads PartsGeek through the browser and the shared
    JSON-LD adapter; the pages are recorded and trimmed under `tests/fixtures/stores/partsgeek/`;
    the contract suite picks the store up by itself and `tests/unit/stores/test_partsgeek.py` checks
    what PartsGeek does differently, including the one-line-per-vehicle fitment table the shared
    reader now splits; the per-store e2e test crawls it like the others.
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] CARiD (carid.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [x] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
    Done: `src/findparts/stores/carid.py` reads CARiD through the browser and the shared JSON-LD adapter;
    the pages are recorded and trimmed under `tests/fixtures/stores/carid/`; the contract suite picks the
    store up by itself and `tests/unit/stores/test_carid.py` checks what CARiD does differently; the canary
    command runs, though CARiD rate-limited the dev machine that day (HTTP 429) and the live check waits
    for a calmer hour.
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] BuyAutoParts (buyautoparts.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
    Probed 2026-12-25: the product pages carry schema.org Product JSON-LD, but nothing
    crawlable links to them - the category pages only offer a vehicle picker and the
    results page robots.txt disallows; a feed or a sitemap of product URLs would unlock it.
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] Detroit Axle (detroitaxle.com): feed or agreement; its terms ban crawling.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment, or else written permission; crawling is not an option; record the answer in ADR 0005 (step 1).
  - [x] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
    Done: `src/findparts/stores/detroitaxle.py` reads Detroit Axle through its sitemap with plain
    httpx; the recorded pages are trimmed under `tests/fixtures/stores/detroitaxle/`; the contract
    suite picks the store up by itself and `tests/unit/stores/test_detroitaxle.py` checks what it
    does differently, including the fitment row read from the vehicle in the product URL; the seed
    category tree gains Ball Joints; the per-store e2e test crawls it like the others.
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] Amazon Automotive (amazon.com): API.
  - [ ] [backend] (human) Get access: join its API program, get keys, and confirm the license allows price comparison, storing prices and our request rate; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] Walmart Auto (walmart.com): API.
  - [ ] [backend] (human) Get access: join its API program, get keys, and confirm the license allows price comparison, storing prices and our request rate; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).

### Wave 3 - OEM parts
The first six share a platform with ToyotaPartsDeal, so its helper should cover most of the work.
- [ ] [backend] HondaPartsNow (hondapartsnow.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] FordPartsGiant (fordpartsgiant.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] GMPartsGiant (gmpartsgiant.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] MoparPartsGiant (moparpartsgiant.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] NissanPartsDeal (nissanpartsdeal.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] SubaruPartsDeal (subarupartsdeal.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] Tasca Parts (tascaparts.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).

### Wave 4 - European cars
- [ ] [backend] FCP Euro (fcpeuro.com): feed or agreement; its terms ban crawling.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment, or else written permission; crawling is not an option; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] ECS Tuning (ecstuning.com): agreement.
  - [ ] [backend] (human) Get access: ask for written permission and the way the store wants its data read; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] Turner Motorsport (turnermotorsport.com): agreement, asked together with ECS Tuning, which owns it.
  - [ ] [backend] (human) Get access: ask for written permission and the way the store wants its data read; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] Pelican Parts (pelicanparts.com): feed or agreement; its terms appear to ban crawling.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment, or else written permission; crawling is not an option; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] eEuroparts (eeuroparts.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] AutohausAZ (autohausaz.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] RM European (rmeuropean.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] UroTuning (urotuning.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).

### Wave 5 - Tires and batteries
- [ ] [backend] Discount Tire (discounttire.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] SimpleTire (simpletire.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] Priority Tire (prioritytire.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] Batteries Plus (batteriesplus.com): agreement.
  - [ ] [backend] (human) Get access: ask for written permission and the way the store wants its data read; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).

### Wave 6 - Truck, Jeep and Mustang
- [ ] [backend] RealTruck (realtruck.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] AmericanMuscle (americanmuscle.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] AmericanTrucks (americantrucks.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] ExtremeTerrain (extremeterrain.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] Quadratec (quadratec.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] 4 Wheel Parts (4wheelparts.com): feed, then crawl; its 10 second crawl delay allows at most 8,640 pages a day.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] LMC Truck (lmctruck.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).

### Wave 7 - Performance and classic
- [ ] [backend] Summit Racing (summitracing.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] JEGS (jegs.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] Speedway Motors (speedwaymotors.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] Classic Industries (classicindustries.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] CJ Pony Parts (cjponyparts.com): agreement.
  - [ ] [backend] (human) Get access: ask for written permission and the way the store wants its data read; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] MAPerformance (maperformance.com): feed, then crawl.
  - [ ] [backend] (human) Get access: ask for a product feed with part numbers and fitment; if there is none, read the terms and robots.txt and record whether crawling is allowed; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).

### Wave 8 - Used and salvage
- [ ] [backend] LKQ (lkqonline.com): agreement.
  - [ ] [backend] (human) Get access: ask for written permission and the way the store wants its data read; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).
- [ ] [backend] Car-Part.com (car-part.com): agreement.
  - [ ] [backend] (human) Get access: ask for written permission and the way the store wants its data read; record the answer in ADR 0005 (step 1).
  - [ ] [backend] Build it: profile, recorded data, failing tests, scraper, golden products and canary pages (steps 2 to 5, 8 and 9).
  - [ ] [backend] Trial crawl of 100 products, with 20 checked by hand (human) (steps 6 and 7).
  - [ ] [backend] (human) Enable it (step 10).

### Choosing what comes next
- [x] [backend] Report coverage by store, category and make, so the next store is the one that fills the biggest gap.
  Done: `findparts coverage --stores` lists parts on sale per store, category and make; `findparts coverage --gaps N` lists the category and make pairs with the fewest parts, the makes shoppers pick most first.

### Maintenance schedules
- [ ] [both] Per-vehicle maintenance schedules from manufacturer data.
  Not started: needs a licensed source of manufacturer schedules.

## Phase 23 - Deploy to staging and production

### Environments
- [ ] [backend] Set up staging and production environments.
  Needs a human with the hosting account: write the hosting config for the API and worker (none is in the repo), then create the apps, databases and secrets.
  Production: `deploy.sh` and `docker-compose.prod.yml` are written and tested on a clean Ubuntu 24.04; the owner deployed it to the InterServer machine on 2026-12-31.
- [x] [frontend] Write the hosting config for the platform chosen in Phase 20.
  Vercel, which needs no file in the repo: its variables are the human step below, listed in the frontend's runbook.
- [x] [frontend] Add a `/api/health` route for the platform's health checks.
- [ ] [frontend] (human) Create staging and production environments with their environment variables and secrets.
- [ ] [frontend] (human) Point the domains at them, with TLS, and set `NEXT_PUBLIC_SITE_URL` to each.
- [ ] [both] (human) Set the backend's `FINDPARTS_CORS_ORIGINS` to the real frontend domains.

### Domain and email
- [ ] [both] (human) Open an AWS account with SES in one region, and add the DNS records it gives for findparts.org and the two sending subdomains (DKIM, SPF through a custom MAIL FROM domain, and DMARC).
- [ ] [both] (human) Ask AWS for production access as soon as the site can be visited, because a first answer can take 96 hours or more.
  Until then SES sends only to addresses we verified, at most 200 a day.
  The request needs the website address, the main type of email (marketing or transactional), and how bounces and complaints are handled (Phase 18).
- [ ] [backend] Create an SES login that can only send email, and keep it with the other secrets.
- [ ] [both] (human) Set up a mailbox for contact@findparts.org or similar, because SES does not provide one; use it in place of `hello@findparts.example`.
- [ ] [both] Send a sign-in email, a deal email and a flyer from staging to Gmail, Outlook and Yahoo: they reach the inbox, pass SPF, DKIM and DMARC, and unsubscribe works.
  Send to Amazon's test addresses for bounces and complaints, and check that both are handled.

### Backend data safety
- [x] [backend] Run migrations automatically and safely on deploy.
  Partly written (Alembic advisory lock, `/ready` checks the migration head, expand/contract rules in the runbook); the advisory lock and readiness check are tested; the hosting config still needs a release step that runs `alembic upgrade head` before new machines start.
  Done: `deploy.sh` runs `alembic upgrade head` before it replaces the API and the worker.
- [x] [backend] Daily database backups with a tested restore.
  Done: `scripts/backup.sh` and `scripts/restore.sh` are tested end to end (`tests/integration/test_backup_restore.py`),
  and `scripts/verify_restore.py` checks the migration head and the row counts of a restored database. Running
  them daily waits for the production database and storage bucket, and for a scheduler to be chosen.

### Deploy and verify
- [ ] [backend] Manual deploy to staging, then promotion of the same image to production (see the runbook).
  `scripts/smoke_test.sh` is written and checked against a local server; the deploy itself needs the environments above.
- [x] [frontend] A Playwright smoke suite that runs against any deployed URL (`BASE_URL=... npm run test:smoke`).
- [ ] [frontend] Manual deploy to staging, smoke test, then promote the same build to production.
  Waiting for the hosting account and environments (human).
- [ ] [frontend] Confirm the static shells are served from the CDN and dynamic search results are not cached across users.
  Checked on a local production build: static pages are cacheable, search and part pages answer `private, no-store`, and `/api/health` is no longer cached for a year.
  The smoke suite repeats the search and health checks on any deployed URL; the CDN itself needs a deployment.
- [x] [frontend] Write the frontend runbook: deploy, roll back, rotate secrets, and what to check when the API is down.
  `docs/runbook.md`.
- [ ] [frontend] (human) Uptime check on the production home and search pages, alerting the on-call person.
- [ ] [frontend] Rehearse a rollback on staging once.
  Waiting for a staging environment; the steps are in the runbook.

### Launchpad health-info

Launchpad is the private dashboard that shows the state of every project, and it reads `GET /health-info` from each one.
The endpoint is private: only Launchpad calls it, with its own token.

- [x] [backend] Add `GET /health-info` in `src/findparts/api/routes/platform.py`, and leave `/health` and `/ready` as they are, test first.
  It returns JSON with `service` (`findparts-backend`), `version`, `commit`, `deployedAt`, `startedAt` (when the process started), `status` and `checks`.
  `status` is `ok`, `degraded` or `down`; each check has `name`, `status` and `latencyMs`; times are ISO 8601 in UTC, and unknown values are null.
- [x] [backend] Require `Authorization: Bearer <HEALTH_INFO_TOKEN>`, compared in constant time.
  A wrong or missing token, or no token configured, answers the same 404 as an unknown route.
- [x] [backend] Checks: `database` and `migrations` with the logic of `/ready`, plus `signin` and `scraper` by calling their `/health` from the API, each with a timeout of 2 seconds.
  The scraper is public over plain HTTP, so Launchpad never sends it a token and reads its state here; a failing scraper makes the status `degraded`, not `down`.
- [x] [backend] Record the commit and the deploy time in `deploy.sh`, and pass them to the API container.
- [x] [backend] An authorized request answers 200 even when `status` is `down`, with `Cache-Control: no-store`, and never returns secrets, user data, hostnames or raw errors.
- [ ] [backend] (human) Create the token with `openssl rand -hex 32`, set it where this service runs, and add the same value to Launchpad.
- [x] [frontend] Add `GET /health-info` as `src/app/health-info/route.ts`, calling `await connection()` first like `/api/health` does, test first.
  It returns JSON with `service` (`findparts-frontend`), `version`, `commit`, `deployedAt`, `startedAt` (always null here, because the host is serverless), `status` and `checks`.
  `status` is `ok`, `degraded` or `down`; each check has `name`, `status` and `latencyMs`; times are ISO 8601 in UTC, and unknown values are null.
- [x] [frontend] Require `Authorization: Bearer <HEALTH_INFO_TOKEN>`, compared in constant time.
  A wrong or missing token, or no token configured, answers the same 404 as an unknown route.
- [x] [frontend] Check: `api`, by calling the backend's `/health` with a timeout of 2 seconds; a failure makes the status `degraded`.
- [x] [frontend] Take `commit` from `VERCEL_GIT_COMMIT_SHA`, `version` from `package.json`, and write `deployedAt` at build time through `env` in the Next config, because Vercel has no variable for it.
- [x] [frontend] An authorized request answers 200 even when `status` is `down`, with `Cache-Control: no-store`, and never returns secrets, user data, hostnames or raw errors.
- [ ] [frontend] (human) Create the token with `openssl rand -hex 32`, set it where this service runs, and add the same value to Launchpad.

## Phase 24 - Ready for production

Production gets every feature above, so this phase starts when Phases 14 to 23 are done.
A store that refused access counts as done.
- [ ] [frontend] No demo data, placeholder images, fabricated reviews or unsupported marketing claims anywhere in the production build.
  Done: production refuses to run on demo data, and the claims nothing backs up are gone (trusted partners, "every store", where reviews come from), with `src/lib/catalog/claims.test.ts` guarding against new ones.
  Waiting for the owner: own images, or confirmed rights to the generated ones now stored in `public/` (home and maintenance), a real contact address instead of `hello@findparts.example`, and whether the contact page may promise a reply within a few working days.
- [ ] [frontend] Only stores that passed the backend's legal review (ADR 0005) appear, and store names and logos are used as their agreements allow.
  Done: a store that is not enabled is hidden everywhere at once (offers, deals, prices, filters, buy links), tested in `tests/integration/api/test_disabled_store_api.py`; before, its old offers stayed visible.
  Waiting for people: the legal reviews and the terms for names and logos.
- [x] [frontend] Affiliate disclosure visible next to buy links and on its own page.
  Next to every buy link on search results and part pages, and on `/affiliates`.
- [ ] [frontend] Accessibility audit passed (axe clean, plus a manual keyboard and screen reader pass).
  Done: axe is clean on every page, and `e2e/keyboard.spec.ts` goes from the home page to a buy link with the keyboard alone, checking that the focus always shows.
  Fixed on the way: there was no way to skip the navigation, so every page now has a "Skip to content" link.
  Waiting for a person: the screen reader pass.
- [ ] [frontend] Performance budget met on production.
  Waiting for production.
- [ ] [backend] (human) Production launch checklist signed off: [launch checklist](findparts-backend/docs/launch-checklist.md).
- [ ] [both] (human) Product, engineering and legal sign-off.
