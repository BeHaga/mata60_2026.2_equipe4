-- Executa as vinte consultas selecionadas 21 vezes cada e grava os planos com
-- o tempo de execução em tempos_r<rodada>_<plano>.txt.
\set arquivo tempos_r :rodada _ :plano .txt
\pset format unaligned
\pset tuples_only on
\o :arquivo
\ir consultas_medidas.sql
\o
\pset format aligned
\pset tuples_only off
