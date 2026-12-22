-- RNF04: o existsByNomeIgnoreCase compara upper(nome) = upper(?), então o índice precisa usar upper.
DROP INDEX IF EXISTS coleta_seletiva.idx_material_nome_lower;

CREATE INDEX IF NOT EXISTS idx_material_nome_upper
    ON coleta_seletiva.material (upper(nome));