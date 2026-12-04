-- Plano 2: índices compostos, com a chave estrangeira seguida da coluna
-- usada pelas consultas para filtrar ou ordenar.
\ir remover_indices.sql
CREATE INDEX idx_p2_inscricao_pessoa           ON INSCRICAO (ce_pessoa);
CREATE INDEX idx_p2_inscricao_categoria_data   ON INSCRICAO (ce_categoria, dt_inscricao);
CREATE INDEX idx_p2_pagamento_inscricao_status ON PAGAMENTO (ce_inscricao, status_pagamento);
CREATE INDEX idx_p2_documento_inscricao_envio  ON DOCUMENTO (ce_inscricao, dt_envio);
CREATE INDEX idx_p2_documento_status_envio     ON DOCUMENTO (status_documento, dt_envio);
CREATE INDEX idx_p2_associacao_pessoa_inicio   ON ASSOCIACAO (ce_pessoa, dt_inicio_associacao);
CREATE INDEX idx_p2_reembolso_inscricao        ON REEMBOLSO (ce_inscricao);
VACUUM ANALYZE;
