-- Remove os índices dos três planos avaliados, deixando apenas os índices
-- criados automaticamente para chaves primárias e restrições UNIQUE.
DROP INDEX IF EXISTS idx_p1_inscricao_pessoa;
DROP INDEX IF EXISTS idx_p1_inscricao_categoria;
DROP INDEX IF EXISTS idx_p1_pagamento_inscricao;
DROP INDEX IF EXISTS idx_p1_documento_inscricao;
DROP INDEX IF EXISTS idx_p1_associacao_pessoa;
DROP INDEX IF EXISTS idx_p1_reembolso_inscricao;
DROP INDEX IF EXISTS idx_p1_edicao_cidade;
DROP INDEX IF EXISTS idx_p1_preco_faixa;
DROP INDEX IF EXISTS idx_p2_inscricao_pessoa;
DROP INDEX IF EXISTS idx_p2_inscricao_categoria_data;
DROP INDEX IF EXISTS idx_p2_pagamento_inscricao_status;
DROP INDEX IF EXISTS idx_p2_documento_inscricao_envio;
DROP INDEX IF EXISTS idx_p2_documento_status_envio;
DROP INDEX IF EXISTS idx_p2_associacao_pessoa_inicio;
DROP INDEX IF EXISTS idx_p2_reembolso_inscricao;
DROP INDEX IF EXISTS idx_p3_inscricao_pessoa;
DROP INDEX IF EXISTS idx_p3_inscricao_categoria;
DROP INDEX IF EXISTS idx_p3_pagamento;
DROP INDEX IF EXISTS idx_p3_documento_inscricao;
DROP INDEX IF EXISTS idx_p3_documento_status;
DROP INDEX IF EXISTS idx_p3_associacao;
DROP INDEX IF EXISTS idx_p3_reembolso;
