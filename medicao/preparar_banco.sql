-- Recria o banco de medição a partir de marco2.sql.
\c postgres
DROP DATABASE IF EXISTS eventos_medicao;
CREATE DATABASE eventos_medicao;
\c eventos_medicao
\o preparacao.txt
\ir ../marco2.sql
\o
