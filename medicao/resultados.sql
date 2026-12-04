-- Lê os arquivos tempos_r*_P*.txt gravados por medir.sql e calcula, para cada
-- consulta e plano, a média e o desvio padrão dos tempos e o speedup em
-- relação ao baseline (P0), além dos tipos de acesso dos planos de execução.
-- O resultado é gravado em resultados.txt.
-- Pode ser executado sozinho, no banco eventos_medicao, depois das rodadas.
-- As tabelas de trabalho são criadas aqui e removidas ao final, depois de
-- gravado o resultado; assim, o script pode ser executado novamente.
-- \copy é um comando do psql: o próprio psql lê o arquivo e envia as linhas
-- ao servidor. Não se trata do comando COPY do PostgreSQL.
CREATE TABLE MEDICAO_LINHA (
    id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    linha VARCHAR(4000)
);

\copy MEDICAO_LINHA (linha) FROM 'tempos_r1_P0.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r1_P1.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r1_P2.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r1_P3.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r2_P0.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r2_P1.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r2_P2.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r2_P3.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r3_P0.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r3_P1.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r3_P2.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r3_P3.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r4_P0.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r4_P1.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r4_P2.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r4_P3.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r5_P0.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r5_P1.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r5_P2.txt'
\copy MEDICAO_LINHA (linha) FROM 'tempos_r5_P3.txt'

-- Cada linha "MARCA <rodada> <plano> <consulta>" identifica as 21 execuções
-- que a seguem; de cada execução interessa a linha "Execution Time".
CREATE TABLE TEMPO_EXECUCAO AS (
WITH marcada AS (
    SELECT id, linha,
           MAX(CASE WHEN linha LIKE 'MARCA %' THEN id END) OVER (ORDER BY id) AS id_marca
    FROM MEDICAO_LINHA
), tempo AS (
    SELECT id_marca, id,
           CAST(TRIM(REPLACE(REPLACE(TRIM(linha), 'Execution Time:', ''), 'ms', ''))
                AS NUMERIC(12,3)) AS tempo_ms
    FROM marcada
    WHERE linha LIKE '%Execution Time:%'
)
SELECT CAST(SUBSTRING(k.linha FROM 7 FOR 1) AS INTEGER) AS rodada,
       CAST(SUBSTRING(k.linha FROM 9 FOR 2) AS CHAR(2))  AS plano,
       CAST(SUBSTRING(k.linha FROM 12 FOR 3) AS CHAR(3)) AS consulta,
       ROW_NUMBER() OVER (PARTITION BY t.id_marca ORDER BY t.id) AS execucao,
       t.tempo_ms
FROM tempo t
JOIN MEDICAO_LINHA k ON k.id = t.id_marca
) WITH DATA;

-- Speedup de cada rodada: média sem índices / média com o plano (20 execuções).
CREATE TABLE SPEEDUP_RODADA AS (
WITH media AS (
    SELECT rodada, plano, consulta, AVG(tempo_ms) AS media_ms
    FROM TEMPO_EXECUCAO
    WHERE execucao > 1
    GROUP BY rodada, plano, consulta
)
SELECT p.rodada, p.plano, p.consulta, b.media_ms / p.media_ms AS speedup
FROM media p
JOIN media b
  ON b.rodada = p.rodada AND b.consulta = p.consulta AND b.plano = 'P0'
WHERE p.plano <> 'P0'
) WITH DATA;

-- Índices criados por plano_1.sql, plano_2.sql e plano_3.sql.
CREATE TABLE INDICE_PLANO (
    plano  CHAR(2)     NOT NULL,
    indice VARCHAR(63) NOT NULL,
    PRIMARY KEY (plano, indice)
);
INSERT INTO INDICE_PLANO (plano, indice) VALUES
    ('P1', 'idx_p1_inscricao_pessoa'),
    ('P1', 'idx_p1_inscricao_categoria'),
    ('P1', 'idx_p1_pagamento_inscricao'),
    ('P1', 'idx_p1_documento_inscricao'),
    ('P1', 'idx_p1_associacao_pessoa'),
    ('P1', 'idx_p1_reembolso_inscricao'),
    ('P1', 'idx_p1_edicao_cidade'),
    ('P1', 'idx_p1_preco_faixa'),
    ('P2', 'idx_p2_inscricao_pessoa'),
    ('P2', 'idx_p2_inscricao_categoria_data'),
    ('P2', 'idx_p2_pagamento_inscricao_status'),
    ('P2', 'idx_p2_documento_inscricao_envio'),
    ('P2', 'idx_p2_documento_status_envio'),
    ('P2', 'idx_p2_associacao_pessoa_inicio'),
    ('P2', 'idx_p2_reembolso_inscricao'),
    ('P3', 'idx_p3_inscricao_pessoa'),
    ('P3', 'idx_p3_inscricao_categoria'),
    ('P3', 'idx_p3_pagamento'),
    ('P3', 'idx_p3_documento_inscricao'),
    ('P3', 'idx_p3_documento_status'),
    ('P3', 'idx_p3_associacao'),
    ('P3', 'idx_p3_reembolso');

-- Linhas dos planos de execução que descrevem um acesso a tabela ou índice,
-- com a rodada, o plano e a consulta da marca que as precede.
CREATE TABLE ACESSO_CONSULTA AS (
WITH marcada AS (
    SELECT id, linha,
           MAX(CASE WHEN linha LIKE 'MARCA %' THEN id END) OVER (ORDER BY id) AS id_marca
    FROM MEDICAO_LINHA
)
SELECT CAST(SUBSTRING(k.linha FROM 7 FOR 1) AS INTEGER) AS rodada,
       CAST(SUBSTRING(k.linha FROM 9 FOR 2) AS CHAR(2))  AS plano,
       CAST(SUBSTRING(k.linha FROM 12 FOR 3) AS CHAR(3)) AS consulta,
       m.linha
FROM marcada m
JOIN MEDICAO_LINHA k ON k.id = m.id_marca
WHERE m.linha LIKE '%Scan%'
   OR m.linha LIKE '%Heap Fetches:%'
   OR m.linha LIKE '%Execution Time:%'
) WITH DATA;

\o resultados.txt
\qecho '1. Execuções por plano (a primeira de cada série é descartada)'
SELECT plano,
       SUM(CASE WHEN execucao = 1 THEN 1 ELSE 0 END) AS descartadas,
       SUM(CASE WHEN execucao > 1 THEN 1 ELSE 0 END) AS validas
FROM TEMPO_EXECUCAO
GROUP BY plano
ORDER BY plano;

\qecho '2. Tempo de execução (ms): média e desvio padrão das execuções válidas'
SELECT consulta, plano, COUNT(*) AS n,
       CAST(AVG(tempo_ms) AS NUMERIC(10,3))         AS media_ms,
       CAST(STDDEV_SAMP(tempo_ms) AS NUMERIC(10,3)) AS dp_ms
FROM TEMPO_EXECUCAO
WHERE execucao > 1
GROUP BY consulta, plano
ORDER BY consulta, plano;

\qecho '3. Speedup em relação ao baseline: média e desvio padrão das cinco rodadas'
SELECT consulta, plano,
       CAST(AVG(speedup) AS NUMERIC(8,2))         AS speedup_medio,
       CAST(STDDEV_SAMP(speedup) AS NUMERIC(8,2)) AS dp
FROM SPEEDUP_RODADA
GROUP BY consulta, plano
ORDER BY consulta, plano;

\qecho '4. Speedup por grupo: média, desvio padrão e mediana dos speedups médios das consultas'
WITH por_consulta AS (
    SELECT plano, consulta, AVG(speedup) AS s
    FROM SPEEDUP_RODADA
    GROUP BY plano, consulta
), grupo AS (
    SELECT plano, CASE WHEN consulta <= 'Q10' THEN '1 Intermediarias' ELSE '2 Avancadas' END AS grupo, s
    FROM por_consulta
    UNION ALL
    SELECT plano, '3 Todas', s FROM por_consulta
    UNION ALL
    SELECT plano, '4 Todas exceto Q10', s FROM por_consulta WHERE consulta <> 'Q10'
)
SELECT plano, grupo,
       CAST(AVG(s) AS NUMERIC(8,2))         AS speedup_medio,
       CAST(STDDEV_SAMP(s) AS NUMERIC(8,2)) AS dp,
       CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY s) AS NUMERIC(8,2)) AS mediana
FROM grupo
GROUP BY plano, grupo
ORDER BY grupo, plano;

\qecho '5. Acessos por execução das vinte consultas (Index Scan, Bitmap Index Scan e'
\qecho '   Index Only Scan contam só os índices do plano; Seq Scan conta todas as tabelas)'
WITH por_consulta AS (
    SELECT rodada, plano, consulta,
           SUM(CASE WHEN linha LIKE '%Execution Time:%' THEN 1 ELSE 0 END) AS execucoes,
           SUM(CASE WHEN linha LIKE '%Index Scan%using idx_p%'
                      OR linha LIKE '%Bitmap Index Scan on idx_p%' THEN 1 ELSE 0 END) AS index_scan,
           SUM(CASE WHEN linha LIKE '%Index Only Scan%using idx_p%' THEN 1 ELSE 0 END) AS index_only_scan,
           SUM(CASE WHEN linha LIKE '%Seq Scan on %' THEN 1 ELSE 0 END) AS seq_scan,
           MAX(CASE WHEN linha LIKE '%Heap Fetches:%'
                    THEN CAST(TRIM(REPLACE(TRIM(linha), 'Heap Fetches:', '')) AS INTEGER) END) AS heap_fetches
    FROM ACESSO_CONSULTA
    GROUP BY rodada, plano, consulta
), por_rodada AS (
    SELECT rodada, plano,
           SUM(CAST(index_scan AS NUMERIC(12,4)) / execucoes)      AS index_scan,
           SUM(CAST(index_only_scan AS NUMERIC(12,4)) / execucoes) AS index_only_scan,
           SUM(CAST(seq_scan AS NUMERIC(12,4)) / execucoes)        AS seq_scan,
           MAX(heap_fetches)                                       AS heap_fetches
    FROM por_consulta
    GROUP BY rodada, plano
)
SELECT plano,
       CAST(AVG(index_scan) AS NUMERIC(6,1))      AS index_e_bitmap_scan,
       CAST(AVG(index_only_scan) AS NUMERIC(6,1)) AS index_only_scan,
       CAST(AVG(seq_scan) AS NUMERIC(6,1))        AS seq_scan,
       MAX(heap_fetches)                          AS maior_heap_fetches,
       CASE WHEN MIN(index_scan) = MAX(index_scan)
             AND MIN(index_only_scan) = MAX(index_only_scan)
             AND MIN(seq_scan) = MAX(seq_scan)
            THEN 'sim' ELSE 'nao' END             AS iguais_nas_rodadas
FROM por_rodada
GROUP BY plano
ORDER BY plano;

\qecho '6. Índices de cada plano e índices que nenhum plano de execução utilizou'
WITH uso AS (
    SELECT ip.plano, ip.indice,
           CASE WHEN EXISTS (SELECT 1
                             FROM ACESSO_CONSULTA a
                             WHERE a.plano = ip.plano
                               AND a.linha LIKE ('% ' || ip.indice || ' %'))
                THEN 1 ELSE 0 END AS usado
    FROM INDICE_PLANO ip
)
SELECT plano, COUNT(*) AS indices, SUM(1 - usado) AS sem_uso
FROM uso
GROUP BY plano
ORDER BY plano;

SELECT ip.plano, ip.indice AS indice_sem_uso
FROM INDICE_PLANO ip
WHERE NOT EXISTS (SELECT 1
                  FROM ACESSO_CONSULTA a
                  WHERE a.plano = ip.plano
                    AND a.linha LIKE ('% ' || ip.indice || ' %'))
ORDER BY ip.plano, ip.indice;
\o

-- Remove as tabelas de trabalho; o resultado fica em resultados.txt.
DROP TABLE ACESSO_CONSULTA;
DROP TABLE INDICE_PLANO;
DROP TABLE SPEEDUP_RODADA;
DROP TABLE TEMPO_EXECUCAO;
DROP TABLE MEDICAO_LINHA;
