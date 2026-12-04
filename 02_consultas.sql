-- Consultas
-- Q01 intermediária (RF13)
SELECT i.cp_id_inscricao, pe.nm_pessoa, i.vl_total_inscricao,
       COUNT(p.cp_id_pagamento) AS pagamentos_aprovados,
       COALESCE(SUM(p.vl_pagamento), 0) AS vl_pago
FROM INSCRICAO i
JOIN PESSOA pe ON pe.cp_id_pessoa = i.ce_pessoa
LEFT JOIN PAGAMENTO p
       ON p.ce_inscricao = i.cp_id_inscricao
      AND p.status_pagamento = 'APROVADO'
WHERE i.cp_id_inscricao = 2401
GROUP BY i.cp_id_inscricao, pe.nm_pessoa, i.vl_total_inscricao;

-- Q02 intermediária (RF3)
SELECT pe.nm_pessoa, ev.sg_evento, e.nr_edicao, c.nm_categoria,
       i.dt_inscricao, i.vl_total_inscricao,
       COUNT(*) OVER () AS total_inscricoes
FROM PESSOA pe
JOIN INSCRICAO i ON i.ce_pessoa = pe.cp_id_pessoa
JOIN CATEGORIA_INSCRICAO c ON c.cp_id_categoria = i.ce_categoria
JOIN EDICAO e ON e.cp_id_edicao = c.ce_edicao
JOIN EVENTO ev ON ev.cp_id_evento = e.ce_evento
WHERE pe.email_pessoa = 'usuario2401@email.com';

-- Q03 intermediária (RF8)
SELECT ROW_NUMBER() OVER (ORDER BY d.dt_envio) AS nr_envio,
       pe.nm_pessoa, c.nm_categoria, d.tp_documento,
       d.dt_envio, d.status_documento, d.dt_analise
FROM DOCUMENTO d
JOIN INSCRICAO i ON i.cp_id_inscricao = d.ce_inscricao
JOIN PESSOA pe ON pe.cp_id_pessoa = i.ce_pessoa
JOIN CATEGORIA_INSCRICAO c ON c.cp_id_categoria = i.ce_categoria
WHERE d.ce_inscricao = 531
ORDER BY d.dt_envio;

-- Q04 intermediária (RF26)
SELECT ev.sg_evento, c.nm_categoria,
       COUNT(*) AS documentos_pendentes,
       MIN(d.dt_envio) AS envio_mais_antigo
FROM DOCUMENTO d
JOIN INSCRICAO i ON i.cp_id_inscricao = d.ce_inscricao
JOIN CATEGORIA_INSCRICAO c ON c.cp_id_categoria = i.ce_categoria
JOIN EDICAO e ON e.cp_id_edicao = c.ce_edicao
JOIN EVENTO ev ON ev.cp_id_evento = e.ce_evento
WHERE d.status_documento = 'PENDENTE'
GROUP BY ev.sg_evento, c.nm_categoria
ORDER BY envio_mais_antigo;

-- Q05 intermediária (RF26)
SELECT e.nr_edicao, c.nm_categoria, COUNT(i.cp_id_inscricao) AS inscritos
FROM EDICAO e
JOIN CATEGORIA_INSCRICAO c ON c.ce_edicao = e.cp_id_edicao
LEFT JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
WHERE e.ce_evento = 20
GROUP BY e.nr_edicao, c.nm_categoria
ORDER BY e.nr_edicao, c.nm_categoria;

-- Q06 intermediária (RF26)
SELECT p.tp_pagamento, COUNT(*) AS pagamentos, SUM(p.vl_pagamento) AS receita
FROM CATEGORIA_INSCRICAO c
JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
JOIN PAGAMENTO p
  ON p.ce_inscricao = i.cp_id_inscricao
 AND p.status_pagamento = 'APROVADO'
WHERE c.ce_edicao = 70
GROUP BY p.tp_pagamento
ORDER BY p.tp_pagamento;

-- Q07 intermediária (RF13, RF14)
SELECT p.status_pagamento, p.tp_pagamento,
       COUNT(*) AS tentativas, SUM(p.vl_pagamento) AS valor
FROM EDICAO e
JOIN CATEGORIA_INSCRICAO c ON c.ce_edicao = e.cp_id_edicao
JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
JOIN PAGAMENTO p ON p.ce_inscricao = i.cp_id_inscricao
WHERE e.ce_evento = 20
GROUP BY p.status_pagamento, p.tp_pagamento
ORDER BY p.status_pagamento, p.tp_pagamento;

-- Q08 intermediária (RF22)
SELECT e.nr_edicao,
       COUNT(ce.cp_id_certificado) AS certificados,
       SUM(CASE WHEN ce.nr_via > 1 THEN 1 ELSE 0 END) AS segundas_vias
FROM EDICAO e
JOIN CATEGORIA_INSCRICAO c ON c.ce_edicao = e.cp_id_edicao
JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
JOIN CERTIFICADO ce ON ce.ce_inscricao = i.cp_id_inscricao
WHERE e.ce_evento = 20
GROUP BY e.nr_edicao
ORDER BY e.nr_edicao;

-- Q09 intermediária (RF15)
SELECT e.nr_edicao, r.status_reembolso,
       COUNT(*) AS pedidos, SUM(r.vl_reembolso) AS valor_solicitado
FROM EDICAO e
JOIN CATEGORIA_INSCRICAO c ON c.ce_edicao = e.cp_id_edicao
JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
JOIN REEMBOLSO r ON r.ce_inscricao = i.cp_id_inscricao
WHERE e.ce_evento = 35
GROUP BY e.nr_edicao, r.status_reembolso
ORDER BY e.nr_edicao, r.status_reembolso;

-- Q10 intermediária (RF9)
SELECT pe.nm_pessoa, h.dt_status, h.status_inscricao,
       LAG(h.status_inscricao) OVER (ORDER BY h.dt_status) AS status_anterior
FROM HISTORICO_STATUS_INSCRICAO h
JOIN INSCRICAO i ON i.cp_id_inscricao = h.ce_inscricao
JOIN PESSOA pe ON pe.cp_id_pessoa = i.ce_pessoa
WHERE h.ce_inscricao = 2401
ORDER BY h.dt_status;

-- Q11 avançada (RF26)
SELECT x.dia,
       COUNT(*) AS inscricoes_no_dia,
       SUM(COUNT(*)) OVER (ORDER BY x.dia) AS inscricoes_acumuladas
FROM (SELECT CAST(i.dt_inscricao AS DATE) AS dia
      FROM EDICAO e
      JOIN CATEGORIA_INSCRICAO c ON c.ce_edicao = e.cp_id_edicao
      JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
      WHERE e.cp_id_edicao = 70) x
GROUP BY x.dia
ORDER BY x.dia;

-- Q12 avançada (RF20, RF26)
SELECT x.dia, COUNT(*) AS credenciados
FROM (SELECT CAST(h.dt_status AS DATE) AS dia
      FROM CATEGORIA_INSCRICAO c
      JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
      JOIN HISTORICO_STATUS_INSCRICAO h
        ON h.ce_inscricao = i.cp_id_inscricao
       AND h.status_inscricao = 'CREDENCIADA'
      WHERE c.ce_edicao = 70) x
GROUP BY x.dia
ORDER BY x.dia;

-- Q13 avançada (RF4, RF6)
SELECT c.nm_categoria, f.nm_faixa,
       CASE WHEN (SELECT COUNT(*)
                  FROM ASSOCIACAO a
                  WHERE a.ce_pessoa = 2424
                    AND a.status_associacao = 'ATIVA'
                    AND a.dt_inicio_associacao <= TIMESTAMP '2023-02-16 07:36:00'
                    AND a.dt_fim_associacao    >  TIMESTAMP '2023-02-16 07:36:00') > 0
            THEN p.vl_preco_associado
            ELSE p.vl_preco_nao_associado
       END AS vl_aplicavel
FROM PRECO_CATEGORIA_FAIXA p
JOIN CATEGORIA_INSCRICAO c ON c.cp_id_categoria = p.ce_categoria
JOIN FAIXA_INSCRICAO f ON f.cp_id_faixa = p.ce_faixa
WHERE p.ce_categoria = 25
  AND f.dt_inicio_faixa <= TIMESTAMP '2023-02-16 07:36:00'
  AND f.dt_fim_faixa    >  TIMESTAMP '2023-02-16 07:36:00';

-- Q14 avançada (RF9, RF26)
SELECT h.status_inscricao AS situacao_atual,
       COUNT(*) AS inscricoes,
       CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS NUMERIC(5,1)) AS percentual
FROM CATEGORIA_INSCRICAO c
JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
JOIN HISTORICO_STATUS_INSCRICAO h ON h.ce_inscricao = i.cp_id_inscricao
WHERE c.ce_edicao = 70
  AND h.dt_status = (SELECT MAX(h2.dt_status)
                     FROM HISTORICO_STATUS_INSCRICAO h2
                     WHERE h2.ce_inscricao = i.cp_id_inscricao)
GROUP BY h.status_inscricao
ORDER BY h.status_inscricao;

-- Q15 avançada (RF13)
SELECT i.cp_id_inscricao, pe.nm_pessoa, i.vl_total_inscricao,
       (SELECT COUNT(*)
        FROM PAGAMENTO p
        WHERE p.ce_inscricao = i.cp_id_inscricao) AS tentativas,
       (SELECT COALESCE(SUM(p.vl_pagamento), 0)
        FROM PAGAMENTO p
        WHERE p.ce_inscricao = i.cp_id_inscricao
          AND p.status_pagamento = 'APROVADO') AS vl_pago
FROM CATEGORIA_INSCRICAO c
JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
JOIN PESSOA pe ON pe.cp_id_pessoa = i.ce_pessoa
WHERE c.ce_edicao = 70
ORDER BY i.cp_id_inscricao;

-- Q16 avançada (RF8)
SELECT i.cp_id_inscricao, pe.nm_pessoa, c.nm_categoria,
       (SELECT COUNT(*)
        FROM DOCUMENTO d
        WHERE d.ce_inscricao = i.cp_id_inscricao) AS envios
FROM CATEGORIA_INSCRICAO c
JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
JOIN PESSOA pe ON pe.cp_id_pessoa = i.ce_pessoa
WHERE c.ce_edicao = 70
  AND c.ind_exige_comprovacao = TRUE
  AND NOT EXISTS (SELECT 1
                  FROM DOCUMENTO d
                  WHERE d.ce_inscricao = i.cp_id_inscricao
                    AND d.status_documento = 'APROVADO')
ORDER BY i.cp_id_inscricao;

-- Q17 avançada (RF22, RF26)
SELECT x.apto, x.com_certificado, COUNT(*) AS inscricoes
FROM (SELECT CASE WHEN EXISTS (SELECT 1
                               FROM HISTORICO_STATUS_INSCRICAO h
                               WHERE h.ce_inscricao = i.cp_id_inscricao
                                 AND h.status_inscricao = 'CREDENCIADA')
                  THEN 'APTO' ELSE 'NAO_APTO' END AS apto,
             CASE WHEN EXISTS (SELECT 1
                               FROM CERTIFICADO ce
                               WHERE ce.ce_inscricao = i.cp_id_inscricao)
                  THEN 'SIM' ELSE 'NAO' END AS com_certificado
      FROM CATEGORIA_INSCRICAO c
      JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
      WHERE c.ce_edicao = 70) x
GROUP BY x.apto, x.com_certificado
ORDER BY x.apto, x.com_certificado;

-- Q18 avançada (RF4, RF27)
SELECT x.nm_categoria, COUNT(*) AS inscricoes, SUM(x.associado) AS com_preco_associado
FROM (SELECT c.nm_categoria,
             CASE WHEN EXISTS (SELECT 1
                               FROM ASSOCIACAO a
                               WHERE a.ce_pessoa = i.ce_pessoa
                                 AND a.status_associacao = 'ATIVA'
                                 AND i.dt_inscricao >= a.dt_inicio_associacao
                                 AND i.dt_inscricao <  a.dt_fim_associacao)
                  THEN 1 ELSE 0 END AS associado
      FROM CATEGORIA_INSCRICAO c
      JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
      WHERE c.ce_edicao = 70) x
GROUP BY x.nm_categoria
ORDER BY x.nm_categoria;

-- Q19 avançada (RF6)
SELECT c.nm_categoria, f.nm_faixa, COUNT(*) AS inscricoes,
       CAST(100.0 * COUNT(*) / (SELECT COUNT(*)
                                FROM INSCRICAO i2
                                JOIN CATEGORIA_INSCRICAO c2 ON c2.cp_id_categoria = i2.ce_categoria
                                WHERE c2.ce_edicao = 70) AS NUMERIC(5,1)) AS percentual_edicao
FROM CATEGORIA_INSCRICAO c
JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
JOIN PRECO_CATEGORIA_FAIXA p ON p.ce_categoria = c.cp_id_categoria
JOIN FAIXA_INSCRICAO f
  ON f.cp_id_faixa = p.ce_faixa
 AND i.dt_inscricao >= f.dt_inicio_faixa
 AND i.dt_inscricao <  f.dt_fim_faixa
WHERE c.ce_edicao = 70
GROUP BY c.nm_categoria, f.nm_faixa, f.dt_inicio_faixa
ORDER BY c.nm_categoria, f.dt_inicio_faixa;

-- Q20 avançada (RF26)
SELECT x.nr_edicao,
       COUNT(*) AS inscricoes,
       SUM(x.vl_pago) AS receita_bruta,
       SUM(x.vl_pago) - SUM(x.vl_reembolsado) AS receita_liquida
FROM (SELECT e.nr_edicao,
             (SELECT COALESCE(SUM(p.vl_pagamento), 0)
              FROM PAGAMENTO p
              WHERE p.ce_inscricao = i.cp_id_inscricao
                AND p.status_pagamento = 'APROVADO') AS vl_pago,
             (SELECT COALESCE(SUM(r.vl_reembolso), 0)
              FROM REEMBOLSO r
              WHERE r.ce_inscricao = i.cp_id_inscricao
                AND r.status_reembolso = 'PAGO') AS vl_reembolsado
      FROM EDICAO e
      JOIN CATEGORIA_INSCRICAO c ON c.ce_edicao = e.cp_id_edicao
      JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
      WHERE e.ce_evento = 35) x
GROUP BY x.nr_edicao
ORDER BY x.nr_edicao;

-- Q21 extra (RF9) - fora do estudo de otimização; mostra o uso da view
-- VW_SITUACAO_INSCRICAO criada na normalização (status atual/anterior e datas
-- derivados do histórico, sem colunas redundantes em INSCRICAO).
SELECT v.status_atual, COUNT(*) AS inscricoes,
       COUNT(v.dt_confirmacao)    AS com_confirmacao,
       COUNT(v.dt_credenciamento) AS com_credenciamento,
       COUNT(v.dt_cancelamento)   AS com_cancelamento
FROM CATEGORIA_INSCRICAO c
JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
JOIN VW_SITUACAO_INSCRICAO v ON v.cp_id_inscricao = i.cp_id_inscricao
WHERE c.ce_edicao = 70
GROUP BY v.status_atual
ORDER BY v.status_atual;



-- Exploração dos metadados
SELECT table_name, table_type
FROM INFORMATION_SCHEMA.TABLES
WHERE table_schema = CURRENT_SCHEMA
ORDER BY table_type, table_name;

SELECT table_name, column_name, data_type,
       character_maximum_length, numeric_precision, numeric_scale, is_nullable
FROM INFORMATION_SCHEMA.COLUMNS
WHERE table_schema = CURRENT_SCHEMA
ORDER BY table_name, ordinal_position;

SELECT table_name, constraint_type, constraint_name
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE table_schema = CURRENT_SCHEMA
  AND (constraint_type <> 'CHECK' OR constraint_name LIKE 'ck%')
ORDER BY table_name, constraint_type, constraint_name;

SELECT constraint_name, check_clause
FROM INFORMATION_SCHEMA.CHECK_CONSTRAINTS
WHERE constraint_schema = CURRENT_SCHEMA
  AND constraint_name LIKE 'ck%'
ORDER BY constraint_name;

SELECT fk.table_name  AS tabela,
       fk.column_name AS coluna,
       pk.table_name  AS tabela_referenciada,
       pk.column_name AS coluna_referenciada
FROM INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS rc
JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE fk
  ON fk.constraint_schema = rc.constraint_schema
 AND fk.constraint_name   = rc.constraint_name
JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE pk
  ON pk.constraint_schema = rc.unique_constraint_schema
 AND pk.constraint_name   = rc.unique_constraint_name
 AND pk.ordinal_position  = fk.position_in_unique_constraint
WHERE rc.constraint_schema = CURRENT_SCHEMA
ORDER BY tabela, coluna;

-- Índices existentes (úteis para documentar cada plano de indexação)
SELECT tablename, indexname,
       pg_size_pretty(pg_relation_size(indexname::regclass)) AS tamanho
FROM pg_indexes
WHERE schemaname = CURRENT_SCHEMA
ORDER BY tablename, indexname;
