CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS app_user (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  email text NOT NULL UNIQUE,
  plan text NOT NULL DEFAULT 'free',
  timezone text NOT NULL DEFAULT 'Europe/Tallinn',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS scraper (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE CASCADE,
  target_url text NOT NULL,
  adapter_key text NOT NULL,
  category text,
  schedule_cron text NOT NULL,  -- we'll store for future, but we compute next_run_at too
  status text NOT NULL DEFAULT 'active',
  next_run_at timestamptz,
  last_run_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS run (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  scraper_id uuid NOT NULL REFERENCES scraper(id) ON DELETE CASCADE,
  started_at timestamptz NOT NULL DEFAULT now(),
  finished_at timestamptz,
  status text NOT NULL DEFAULT 'running',
  error text
);

CREATE TABLE IF NOT EXISTS product (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  scraper_id uuid NOT NULL REFERENCES scraper(id) ON DELETE CASCADE,
  uid text NOT NULL,
  first_seen_at timestamptz NOT NULL DEFAULT now(),
  last_seen_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (scraper_id, uid)
);

CREATE TABLE IF NOT EXISTS product_version (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id uuid NOT NULL REFERENCES product(id) ON DELETE CASCADE,
  run_id uuid NOT NULL REFERENCES run(id) ON DELETE CASCADE,
  title text,
  url text,
  price_cents integer,
  currency text,
  in_stock boolean,
  img_url text,
  raw jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS change_event (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  scraper_id uuid NOT NULL REFERENCES scraper(id) ON DELETE CASCADE,
  run_id uuid NOT NULL REFERENCES run(id) ON DELETE CASCADE,
  product_id uuid NOT NULL REFERENCES product(id) ON DELETE CASCADE,
  type text NOT NULL, -- new | price_up | price_down | back_in_stock | out_of_stock | removed
  before jsonb,
  after jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_run_scraper ON run(scraper_id);
CREATE INDEX IF NOT EXISTS idx_product_scraper_uid ON product(scraper_id, uid);
CREATE INDEX IF NOT EXISTS idx_change_event_scraper ON change_event(scraper_id);
