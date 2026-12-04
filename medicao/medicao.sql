-- Medição de desempenho dos três planos de indexação (psql).
-- Executar a partir de uma pasta de trabalho, por exemplo:
--   psql -U postgres -d postgres -f caminho/para/medicao/medicao.sql
-- ou, na PSQL Tool do pgAdmin: \cd pasta_de_trabalho  e  \i caminho/para/medicao/medicao.sql
-- Os arquivos tempos_r*_P*.txt e resultados.txt são gravados na pasta de trabalho.
-- P0 é o baseline (sem índices); P1, P2 e P3 são os planos de indexação.
-- A ordem dos cenários é rotacionada a cada rodada.
\set ON_ERROR_STOP on
\pset pager off

-- Rodada 1
\set rodada 1
\ir preparar_banco.sql
\set plano P0
\ir plano_0_baseline.sql
\ir medir.sql
\set plano P1
\ir plano_1.sql
\ir medir.sql
\set plano P2
\ir plano_2.sql
\ir medir.sql
\set plano P3
\ir plano_3.sql
\ir medir.sql

-- Rodada 2
\set rodada 2
\ir preparar_banco.sql
\set plano P1
\ir plano_1.sql
\ir medir.sql
\set plano P2
\ir plano_2.sql
\ir medir.sql
\set plano P3
\ir plano_3.sql
\ir medir.sql
\set plano P0
\ir plano_0_baseline.sql
\ir medir.sql

-- Rodada 3
\set rodada 3
\ir preparar_banco.sql
\set plano P2
\ir plano_2.sql
\ir medir.sql
\set plano P3
\ir plano_3.sql
\ir medir.sql
\set plano P0
\ir plano_0_baseline.sql
\ir medir.sql
\set plano P1
\ir plano_1.sql
\ir medir.sql

-- Rodada 4
\set rodada 4
\ir preparar_banco.sql
\set plano P3
\ir plano_3.sql
\ir medir.sql
\set plano P0
\ir plano_0_baseline.sql
\ir medir.sql
\set plano P1
\ir plano_1.sql
\ir medir.sql
\set plano P2
\ir plano_2.sql
\ir medir.sql

-- Rodada 5
\set rodada 5
\ir preparar_banco.sql
\set plano P0
\ir plano_0_baseline.sql
\ir medir.sql
\set plano P1
\ir plano_1.sql
\ir medir.sql
\set plano P2
\ir plano_2.sql
\ir medir.sql
\set plano P3
\ir plano_3.sql
\ir medir.sql

\ir resultados.sql
