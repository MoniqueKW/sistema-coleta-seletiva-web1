-- Permite que as buscas por texto ignorem acentos (joao encontra João).
CREATE EXTENSION IF NOT EXISTS unaccent WITH SCHEMA public;

-- RNF04: índices coerentes com os filtros de município e bairro, que agora ignoram acentos.
-- O PostgreSQL não permite índice direto sobre unaccent (ela não é IMMUTABLE), por isso a função auxiliar.
CREATE OR REPLACE FUNCTION public.f_unaccent(text) RETURNS text
    LANGUAGE sql IMMUTABLE PARALLEL SAFE STRICT
    AS $$ SELECT public.unaccent('public.unaccent', $1) $$;

-- Os índices da V15 não correspondem mais às expressões usadas nos filtros.
DROP INDEX IF EXISTS coleta_seletiva.idx_pontocoleta_municipio_lower;
DROP INDEX IF EXISTS coleta_seletiva.idx_pontocoleta_bairro;

CREATE INDEX IF NOT EXISTS idx_pontocoleta_municipio_busca
    ON coleta_seletiva.pontocoleta (public.f_unaccent(lower(municipio)));

CREATE INDEX IF NOT EXISTS idx_pontocoleta_bairro_busca
    ON coleta_seletiva.pontocoleta (public.f_unaccent(lower(bairro)));
