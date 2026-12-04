-- Plano 1: um índice simples para cada chave estrangeira ainda não coberta
-- por chave primária ou restrição UNIQUE.
\ir remover_indices.sql
CREATE INDEX idx_p1_inscricao_pessoa    ON INSCRICAO (ce_pessoa);
CREATE INDEX idx_p1_inscricao_categoria ON INSCRICAO (ce_categoria);
CREATE INDEX idx_p1_pagamento_inscricao ON PAGAMENTO (ce_inscricao);
CREATE INDEX idx_p1_documento_inscricao ON DOCUMENTO (ce_inscricao);
CREATE INDEX idx_p1_associacao_pessoa   ON ASSOCIACAO (ce_pessoa);
CREATE INDEX idx_p1_reembolso_inscricao ON REEMBOLSO (ce_inscricao);
CREATE INDEX idx_p1_edicao_cidade       ON EDICAO (ce_cidade);
CREATE INDEX idx_p1_preco_faixa         ON PRECO_CATEGORIA_FAIXA (ce_faixa);
VACUUM ANALYZE;
