-- Plano 3: índices de cobertura. Cada índice contém todas as colunas que as
-- consultas leem da tabela, permitindo varreduras somente no índice
-- (Index Only Scan), sem acesso às linhas da tabela.
\ir remover_indices.sql
CREATE INDEX idx_p3_inscricao_pessoa    ON INSCRICAO (ce_pessoa, ce_categoria, dt_inscricao, vl_total_inscricao);
CREATE INDEX idx_p3_inscricao_categoria ON INSCRICAO (ce_categoria, dt_inscricao, cp_id_inscricao, ce_pessoa, vl_total_inscricao);
CREATE INDEX idx_p3_pagamento           ON PAGAMENTO (ce_inscricao, status_pagamento, tp_pagamento, vl_pagamento);
CREATE INDEX idx_p3_documento_inscricao ON DOCUMENTO (ce_inscricao, status_documento, dt_envio);
CREATE INDEX idx_p3_documento_status    ON DOCUMENTO (status_documento, dt_envio, ce_inscricao);
CREATE INDEX idx_p3_associacao          ON ASSOCIACAO (ce_pessoa, status_associacao, dt_inicio_associacao, dt_fim_associacao);
CREATE INDEX idx_p3_reembolso           ON REEMBOLSO (ce_inscricao, status_reembolso, vl_reembolso);
VACUUM ANALYZE;
