CREATE SCHEMA IF NOT EXISTS raw;

-- One row per page of API response, stored exactly as received.
CREATE TABLE IF NOT EXISTS raw.orders_api_pages (
    id             BIGSERIAL PRIMARY KEY,
    batch_id       TEXT        NOT NULL,   -- one value per extractor run
    page_number    INTEGER     NOT NULL,
    updated_since  TIMESTAMPTZ,            -- filter used for this run (NULL = full load)
    extracted_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    payload        JSONB       NOT NULL,   -- the page body, untouched
    UNIQUE (batch_id, page_number)
);

-- Remembers how far each source has been extracted.
CREATE TABLE IF NOT EXISTS raw.extract_state (
    source_name  TEXT PRIMARY KEY,         -- e.g. 'orders_api'
    watermark    TIMESTAMPTZ,              -- NULL until the first successful run
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);