-- Consultas Q01 a Q20 de marco2.sql, sem alteração, precedidas de EXPLAIN ANALYZE.
-- Cada consulta é executada 21 vezes por \watch; a primeira execução é descartada
-- como aquecimento na análise (resultados.sql).
-- Gerado a partir de marco2.sql: mantenha os dois arquivos iguais.

-- Q01 intermediária (RF13)
-- Situação financeira da inscrição 2401: participante, valor contratado, número e soma
-- dos pagamentos aprovados.
\qecho MARCA :rodada :plano Q01
EXPLAIN ANALYZE
SELECT i.cp_id_inscricao, pe.nm_pessoa, i.vl_total_inscricao,
       COUNT(p.cp_id_pagamento) AS pagamentos_aprovados,
       COALESCE(SUM(p.vl_pagamento), 0) AS vl_pago
FROM INSCRICAO i
JOIN PESSOA pe ON pe.cp_id_pessoa = i.ce_pessoa
LEFT JOIN PAGAMENTO p
       ON p.ce_inscricao = i.cp_id_inscricao
      AND p.status_pagamento = 'APROVADO'
WHERE i.cp_id_inscricao = 2401
GROUP BY i.cp_id_inscricao, pe.nm_pessoa, i.vl_total_inscricao
\watch i=0 c=21

-- Q02 intermediária (RF3)
-- Inscrições do participante localizado pelo e-mail usuario2401@email.com, com evento,
-- edição, categoria e total de inscrições.
\qecho MARCA :rodada :plano Q02
EXPLAIN ANALYZE
SELECT pe.nm_pessoa, ev.sg_evento, e.nr_edicao, c.nm_categoria,
       i.dt_inscricao, i.vl_total_inscricao,
       COUNT(*) OVER () AS total_inscricoes
FROM PESSOA pe
JOIN INSCRICAO i ON i.ce_pessoa = pe.cp_id_pessoa
JOIN CATEGORIA_INSCRICAO c ON c.cp_id_categoria = i.ce_categoria
JOIN EDICAO e ON e.cp_id_edicao = c.ce_edicao
JOIN EVENTO ev ON ev.cp_id_evento = e.ce_evento
WHERE pe.email_pessoa = 'usuario2401@email.com'
\watch i=0 c=21

-- Q03 intermediária (RF8)
-- Envios de documento da inscrição 531, numerados em ordem de envio, com participante e
-- categoria.
\qecho MARCA :rodada :plano Q03
EXPLAIN ANALYZE
SELECT ROW_NUMBER() OVER (ORDER BY d.dt_envio) AS nr_envio,
       pe.nm_pessoa, c.nm_categoria, d.tp_documento,
       d.dt_envio, d.status_documento, d.dt_analise
FROM DOCUMENTO d
JOIN INSCRICAO i ON i.cp_id_inscricao = d.ce_inscricao
JOIN PESSOA pe ON pe.cp_id_pessoa = i.ce_pessoa
JOIN CATEGORIA_INSCRICAO c ON c.cp_id_categoria = i.ce_categoria
WHERE d.ce_inscricao = 531
ORDER BY d.dt_envio
\watch i=0 c=21

-- Q04 intermediária (RF8, RF26-xii)
-- Documentos pendentes de análise por evento e categoria, com o envio mais antigo de
-- cada grupo.
\qecho MARCA :rodada :plano Q04
EXPLAIN ANALYZE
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
ORDER BY envio_mais_antigo
\watch i=0 c=21

-- Q05 intermediária (RF26-i)
-- Número de inscritos por edição e categoria do evento 20.
\qecho MARCA :rodada :plano Q05
EXPLAIN ANALYZE
SELECT e.nr_edicao, c.nm_categoria, COUNT(i.cp_id_inscricao) AS inscritos
FROM EDICAO e
JOIN CATEGORIA_INSCRICAO c ON c.ce_edicao = e.cp_id_edicao
LEFT JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
WHERE e.ce_evento = 20
GROUP BY e.nr_edicao, c.nm_categoria
ORDER BY e.nr_edicao, c.nm_categoria
\watch i=0 c=21

-- Q06 intermediária (RF14, RF26-v)
-- Receita aprovada da edição 70 por forma de pagamento.
\qecho MARCA :rodada :plano Q06
EXPLAIN ANALYZE
SELECT p.tp_pagamento, COUNT(*) AS pagamentos, SUM(p.vl_pagamento) AS receita
FROM CATEGORIA_INSCRICAO c
JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
JOIN PAGAMENTO p
  ON p.ce_inscricao = i.cp_id_inscricao
 AND p.status_pagamento = 'APROVADO'
WHERE c.ce_edicao = 70
GROUP BY p.tp_pagamento
ORDER BY p.tp_pagamento
\watch i=0 c=21

-- Q07 intermediária (RF13, RF14)
-- Tentativas de pagamento do evento 20 por situação e forma de pagamento.
\qecho MARCA :rodada :plano Q07
EXPLAIN ANALYZE
SELECT p.status_pagamento, p.tp_pagamento,
       COUNT(*) AS tentativas, SUM(p.vl_pagamento) AS valor
FROM EDICAO e
JOIN CATEGORIA_INSCRICAO c ON c.ce_edicao = e.cp_id_edicao
JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
JOIN PAGAMENTO p ON p.ce_inscricao = i.cp_id_inscricao
WHERE e.ce_evento = 20
GROUP BY p.status_pagamento, p.tp_pagamento
ORDER BY p.status_pagamento, p.tp_pagamento
\watch i=0 c=21

-- Q08 intermediária (RF22)
-- Certificados emitidos e segundas vias por edição do evento 20.
\qecho MARCA :rodada :plano Q08
EXPLAIN ANALYZE
SELECT e.nr_edicao,
       COUNT(ce.cp_id_certificado) AS certificados,
       SUM(CASE WHEN ce.nr_via > 1 THEN 1 ELSE 0 END) AS segundas_vias
FROM EDICAO e
JOIN CATEGORIA_INSCRICAO c ON c.ce_edicao = e.cp_id_edicao
JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
JOIN CERTIFICADO ce ON ce.ce_inscricao = i.cp_id_inscricao
WHERE e.ce_evento = 20
GROUP BY e.nr_edicao
ORDER BY e.nr_edicao
\watch i=0 c=21

-- Q09 intermediária (RF15)
-- Pedidos de reembolso por edição e situação do evento 35.
\qecho MARCA :rodada :plano Q09
EXPLAIN ANALYZE
SELECT e.nr_edicao, r.status_reembolso,
       COUNT(*) AS pedidos, SUM(r.vl_reembolso) AS valor_solicitado
FROM EDICAO e
JOIN CATEGORIA_INSCRICAO c ON c.ce_edicao = e.cp_id_edicao
JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
JOIN REEMBOLSO r ON r.ce_inscricao = i.cp_id_inscricao
WHERE e.ce_evento = 35
GROUP BY e.nr_edicao, r.status_reembolso
ORDER BY e.nr_edicao, r.status_reembolso
\watch i=0 c=21

-- Q10 intermediária (RF9)
-- Histórico de situações da inscrição 2401, com a situação anterior obtida por LAG.
\qecho MARCA :rodada :plano Q10
EXPLAIN ANALYZE
SELECT pe.nm_pessoa, h.dt_status, h.status_inscricao,
       LAG(h.status_inscricao) OVER (ORDER BY h.dt_status) AS status_anterior
FROM HISTORICO_STATUS_INSCRICAO h
JOIN INSCRICAO i ON i.cp_id_inscricao = h.ce_inscricao
JOIN PESSOA pe ON pe.cp_id_pessoa = i.ce_pessoa
WHERE h.ce_inscricao = 2401
ORDER BY h.dt_status
\watch i=0 c=21

-- Q11 avançada (RF26-ii)
-- Evolução diária e acumulada das inscrições da edição 70 ao longo do período de
-- vendas.
\qecho MARCA :rodada :plano Q11
EXPLAIN ANALYZE
SELECT x.dia,
       COUNT(*) AS inscricoes_no_dia,
       SUM(COUNT(*)) OVER (ORDER BY x.dia) AS inscricoes_acumuladas
FROM (SELECT CAST(i.dt_inscricao AS DATE) AS dia
      FROM EDICAO e
      JOIN CATEGORIA_INSCRICAO c ON c.ce_edicao = e.cp_id_edicao
      JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
      WHERE e.cp_id_edicao = 70) x
GROUP BY x.dia
ORDER BY x.dia
\watch i=0 c=21

-- Q12 avançada (RF20, RF26-x)
-- Participantes credenciados por dia na edição 70, a partir do instante registrado no
-- histórico.
\qecho MARCA :rodada :plano Q12
EXPLAIN ANALYZE
SELECT x.dia, COUNT(*) AS credenciados
FROM (SELECT CAST(h.dt_status AS DATE) AS dia
      FROM CATEGORIA_INSCRICAO c
      JOIN INSCRICAO i ON i.ce_categoria = c.cp_id_categoria
      JOIN HISTORICO_STATUS_INSCRICAO h
        ON h.ce_inscricao = i.cp_id_inscricao
       AND h.status_inscricao = 'CREDENCIADA'
      WHERE c.ce_edicao = 70) x
GROUP BY x.dia
ORDER BY x.dia
\watch i=0 c=21

-- Q13 avançada (RF4, RF6)
-- Preço aplicável à pessoa 2424 na categoria 25 em 16/02/2023: valor de associado
-- apenas se houver assinatura ATIVA vigente nessa data.
\qecho MARCA :rodada :plano Q13
EXPLAIN ANALYZE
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
  AND f.dt_fim_faixa    >  TIMESTAMP '2023-02-16 07:36:00'
\watch i=0 c=21

-- Q14 avançada (RF9, RF26-iii)
-- Quantidade e percentual de inscrições da edição 70 por situação atual (último
-- registro do histórico).
\qecho MARCA :rodada :plano Q14
EXPLAIN ANALYZE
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
ORDER BY h.status_inscricao
\watch i=0 c=21

-- Q15 avançada (RF13)
-- Situação financeira de todas as inscrições da edição 70: tentativas de pagamento e
-- valor efetivamente pago.
\qecho MARCA :rodada :plano Q15
EXPLAIN ANALYZE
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
ORDER BY i.cp_id_inscricao
\watch i=0 c=21

-- Q16 avançada (RF8)
-- Inscrições da edição 70 em categorias que exigem comprovação e que ainda não têm
-- documento aprovado.
\qecho MARCA :rodada :plano Q16
EXPLAIN ANALYZE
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
ORDER BY i.cp_id_inscricao
\watch i=0 c=21

-- Q17 avançada (RF22, RF26-ix)
-- Inscrições da edição 70 aptas e não aptas a certificado (pelo credenciamento), com ou
-- sem certificado emitido.
\qecho MARCA :rodada :plano Q17
EXPLAIN ANALYZE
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
ORDER BY x.apto, x.com_certificado
\watch i=0 c=21

-- Q18 avançada (RF4, RF27)
-- Inscrições da edição 85 feitas com assinatura ATIVA vigente na data da inscrição, por
-- categoria.
\qecho MARCA :rodada :plano Q18
EXPLAIN ANALYZE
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
      WHERE c.ce_edicao = 85) x
GROUP BY x.nm_categoria
ORDER BY x.nm_categoria
\watch i=0 c=21

-- Q19 avançada (RF6)
-- Inscrições da edição 70 por categoria e faixa de preço vigente na data da inscrição,
-- com o percentual sobre o total.
\qecho MARCA :rodada :plano Q19
EXPLAIN ANALYZE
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
ORDER BY c.nm_categoria, f.dt_inicio_faixa
\watch i=0 c=21

-- Q20 avançada (RF13, RF15, RF26-iv)
-- Receita bruta (pagamentos aprovados) e líquida (descontados os reembolsos pagos) por
-- edição do evento 35.
\qecho MARCA :rodada :plano Q20
EXPLAIN ANALYZE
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
ORDER BY x.nr_edicao
\watch i=0 c=21
