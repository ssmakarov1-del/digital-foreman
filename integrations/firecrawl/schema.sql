-- «Строй сам» — normalized supplier offers and append-only price history.
-- PostgreSQL. Apply only after a database is provisioned and reviewed.

create table if not exists material_catalog (
  id uuid primary key default gen_random_uuid(),
  canonical_key text not null unique,
  name text not null,
  category text not null,
  manufacturer text,
  specification jsonb not null default '{}'::jsonb,
  base_unit text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists supplier_sources (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  domain text not null unique,
  terms_url text,
  access_method text not null default 'firecrawl_scrape',
  enabled boolean not null default false,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists supplier_offers (
  id uuid primary key default gen_random_uuid(),
  material_id uuid not null references material_catalog(id),
  supplier_id uuid not null references supplier_sources(id),
  supplier_sku text,
  product_name text not null,
  product_url text not null,
  region_code text not null default 'RU-MOW',
  city text not null default 'Москва',
  price numeric(14,2),
  currency char(3) not null default 'RUB',
  offer_unit text,
  package_quantity numeric(14,4),
  package_unit text,
  stock_status text not null default 'unknown'
    check (stock_status in ('in_stock','out_of_stock','on_request','unknown')),
  price_kind text not null default 'exact'
    check (price_kind in ('exact','from','on_request')),
  checked_at timestamptz not null,
  raw_extract jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique (supplier_id, product_url, region_code)
);

create table if not exists material_price_history (
  id bigserial primary key,
  offer_id uuid not null references supplier_offers(id),
  price numeric(14,2),
  currency char(3) not null default 'RUB',
  offer_unit text,
  stock_status text not null,
  price_kind text not null,
  checked_at timestamptz not null,
  source_scrape_id text
);

create index if not exists idx_offer_material_region
  on supplier_offers(material_id, region_code);
create index if not exists idx_price_history_offer_checked
  on material_price_history(offer_id, checked_at desc);
