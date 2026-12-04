-- Limpeza (ordem irrelevante por causa do CASCADE)
DROP VIEW IF EXISTS VW_SITUACAO_INSCRICAO;
DROP FUNCTION IF EXISTS executar_plano(TEXT, INT);
DROP TABLE IF EXISTS RESULTADO_EXEC, REEMBOLSO, CERTIFICADO, DOCUMENTO, PAGAMENTO,
    HISTORICO_STATUS_INSCRICAO, INSCRICAO, ASSOCIACAO, PESSOA, PRECO_CATEGORIA_FAIXA,
    FAIXA_INSCRICAO, CATEGORIA_INSCRICAO, EDICAO, EVENTO, CIDADE, UF, PAIS,
    CENARIO_AUX, SOBRENOME_AUX, PRENOME_AUX, NUMERO_AUX, DIGITO_AUX CASCADE;

-- Criação das tabelas
CREATE TABLE PAIS (
    cp_sg_pais CHAR(2)      PRIMARY KEY,
    nm_pais    VARCHAR(100) NOT NULL,
    CONSTRAINT uq_pais_nome UNIQUE (nm_pais)
);

CREATE TABLE UF (
    cp_id_uf INTEGER     PRIMARY KEY,
    sg_uf    CHAR(2)     NOT NULL,
    nm_uf    VARCHAR(60) NOT NULL,
    ce_pais  CHAR(2)     NOT NULL,
    CONSTRAINT uq_uf_pais_sigla UNIQUE (ce_pais, sg_uf),
    CONSTRAINT fk_uf_pais FOREIGN KEY (ce_pais) REFERENCES PAIS (cp_sg_pais)
);

CREATE TABLE CIDADE (
    cp_id_cidade BIGINT       PRIMARY KEY,
    nm_cidade    VARCHAR(100) NOT NULL,
    ce_uf        INTEGER      NOT NULL,
    CONSTRAINT uq_cidade_uf_nome UNIQUE (ce_uf, nm_cidade),
    CONSTRAINT fk_cidade_uf FOREIGN KEY (ce_uf) REFERENCES UF (cp_id_uf)
);

CREATE TABLE EVENTO (
    cp_id_evento BIGINT        PRIMARY KEY,
    sg_evento    VARCHAR(20)   NOT NULL,
    nm_evento    VARCHAR(200)  NOT NULL,
    ds_evento    VARCHAR(1000) NOT NULL,
    tp_evento    VARCHAR(20)   NOT NULL,
    CONSTRAINT uq_evento_sigla UNIQUE (sg_evento),
    CONSTRAINT ck_evento_tipo CHECK (tp_evento IN
        ('Congresso', 'Simpósio', 'Workshop', 'Escola', 'Competição',
         'Seminário', 'Conferência', 'Outro'))
);

CREATE TABLE EDICAO (
    cp_id_edicao        BIGINT      PRIMARY KEY,
    ce_evento           BIGINT      NOT NULL,
    nr_edicao           INTEGER,
    dt_inicio_evento    DATE        NOT NULL,
    dt_fim_evento       DATE        NOT NULL,
    dt_inicio_inscricao TIMESTAMP   NOT NULL,
    dt_fim_inscricao    TIMESTAMP   NOT NULL,
    modalidade_evento   VARCHAR(10) NOT NULL,
    ce_cidade           BIGINT,
    CONSTRAINT uq_edicao_evento_numero UNIQUE (ce_evento, nr_edicao),
    CONSTRAINT fk_edicao_evento FOREIGN KEY (ce_evento) REFERENCES EVENTO (cp_id_evento),
    CONSTRAINT fk_edicao_cidade FOREIGN KEY (ce_cidade) REFERENCES CIDADE (cp_id_cidade),
    CONSTRAINT ck_edicao_modalidade CHECK (modalidade_evento IN ('PRESENCIAL', 'REMOTO', 'HIBRIDO')),
    CONSTRAINT ck_edicao_local CHECK (modalidade_evento = 'REMOTO' OR ce_cidade IS NOT NULL),
    CONSTRAINT ck_edicao_periodo CHECK (dt_fim_evento >= dt_inicio_evento),
    CONSTRAINT ck_edicao_periodo_inscricao CHECK (dt_fim_inscricao > dt_inicio_inscricao)
);

CREATE TABLE CATEGORIA_INSCRICAO (
    cp_id_categoria       BIGINT       PRIMARY KEY,
    ce_edicao             BIGINT       NOT NULL,
    nm_categoria          VARCHAR(100) NOT NULL,
    ds_categoria          VARCHAR(500) NOT NULL,
    ind_exige_comprovacao BOOLEAN      NOT NULL,
    CONSTRAINT uq_categoria_edicao_nome UNIQUE (ce_edicao, nm_categoria),
    CONSTRAINT fk_categoria_edicao FOREIGN KEY (ce_edicao) REFERENCES EDICAO (cp_id_edicao)
);

-- CORREÇÃO: a faixa (lote) agora pertence explicitamente a uma edição
CREATE TABLE FAIXA_INSCRICAO (
    cp_id_faixa     BIGINT      PRIMARY KEY,
    ce_edicao       BIGINT      NOT NULL,
    nm_faixa        VARCHAR(60) NOT NULL,
    dt_inicio_faixa TIMESTAMP   NOT NULL,
    dt_fim_faixa    TIMESTAMP   NOT NULL,
    CONSTRAINT uq_faixa_edicao_nome UNIQUE (ce_edicao, nm_faixa),
    CONSTRAINT fk_faixa_edicao FOREIGN KEY (ce_edicao) REFERENCES EDICAO (cp_id_edicao),
    CONSTRAINT ck_faixa_periodo CHECK (dt_fim_faixa > dt_inicio_faixa)
);

CREATE TABLE PRECO_CATEGORIA_FAIXA (
    ce_categoria           BIGINT        NOT NULL,
    ce_faixa               BIGINT        NOT NULL,
    vl_preco_associado     NUMERIC(10,2) NOT NULL,
    vl_preco_nao_associado NUMERIC(10,2) NOT NULL,
    CONSTRAINT pk_preco_categoria_faixa PRIMARY KEY (ce_categoria, ce_faixa),
    CONSTRAINT fk_preco_categoria FOREIGN KEY (ce_categoria)
        REFERENCES CATEGORIA_INSCRICAO (cp_id_categoria),
    CONSTRAINT fk_preco_faixa FOREIGN KEY (ce_faixa) REFERENCES FAIXA_INSCRICAO (cp_id_faixa),
    CONSTRAINT ck_preco_valores CHECK (vl_preco_associado >= 0 AND vl_preco_nao_associado >= 0),
    -- CORREÇÃO: preço de associado nunca excede o de não associado
    CONSTRAINT ck_preco_associado_menor CHECK (vl_preco_associado <= vl_preco_nao_associado)
);

CREATE TABLE PESSOA (
    cp_id_pessoa      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nm_pessoa         VARCHAR(200) NOT NULL,
    cpf_pessoa        CHAR(11),
    passaporte_pessoa VARCHAR(30),
    email_pessoa      VARCHAR(254) NOT NULL,
    dt_nascimento     DATE,
    pais_pessoa       CHAR(2)      NOT NULL,
    CONSTRAINT uq_pessoa_cpf UNIQUE (cpf_pessoa),
    CONSTRAINT uq_pessoa_passaporte UNIQUE (passaporte_pessoa),
    CONSTRAINT uq_pessoa_email UNIQUE (email_pessoa),
    CONSTRAINT ck_pessoa_documento CHECK (cpf_pessoa IS NOT NULL OR passaporte_pessoa IS NOT NULL),
    CONSTRAINT ck_pessoa_cpf CHECK (cpf_pessoa SIMILAR TO '[0-9]{11}'),
    CONSTRAINT ck_pessoa_pais CHECK (pais_pessoa SIMILAR TO '[A-Z]{2}'),
    -- CORREÇÃO: país da pessoa referencia a tabela PAIS
    CONSTRAINT fk_pessoa_pais FOREIGN KEY (pais_pessoa) REFERENCES PAIS (cp_sg_pais)
);

CREATE TABLE ASSOCIACAO (
    cp_matricula_sbtc    BIGINT      PRIMARY KEY,
    ce_pessoa            BIGINT      NOT NULL,
    dt_inicio_associacao TIMESTAMP   NOT NULL,
    dt_fim_associacao    TIMESTAMP   NOT NULL,
    status_associacao    VARCHAR(10) NOT NULL,
    CONSTRAINT fk_associacao_pessoa FOREIGN KEY (ce_pessoa) REFERENCES PESSOA (cp_id_pessoa),
    CONSTRAINT ck_associacao_status CHECK (status_associacao IN ('ATIVA', 'INATIVA', 'SUSPENSA')),
    CONSTRAINT ck_associacao_periodo CHECK (dt_fim_associacao > dt_inicio_associacao)
);

-- Obs.: não há UNIQUE (ce_pessoa, ce_categoria) de propósito. Esse índice
-- implícito entraria no Plano 1 (baseline) e distorceria a comparação.
-- Para aplicá-lo depois dos benchmarks:
--   ALTER TABLE INSCRICAO ADD CONSTRAINT uq_inscricao_pessoa_categoria UNIQUE (ce_pessoa, ce_categoria);
CREATE TABLE INSCRICAO (
    cp_id_inscricao    BIGINT        PRIMARY KEY,
    ce_pessoa          BIGINT        NOT NULL,
    ce_categoria       BIGINT        NOT NULL,
    dt_inscricao       TIMESTAMP     NOT NULL,
    vl_total_inscricao NUMERIC(10,2) NOT NULL,
    CONSTRAINT fk_inscricao_pessoa FOREIGN KEY (ce_pessoa) REFERENCES PESSOA (cp_id_pessoa),
    CONSTRAINT fk_inscricao_categoria FOREIGN KEY (ce_categoria)
        REFERENCES CATEGORIA_INSCRICAO (cp_id_categoria),
    CONSTRAINT ck_inscricao_valor CHECK (vl_total_inscricao >= 0)
);

CREATE TABLE HISTORICO_STATUS_INSCRICAO (
    ce_inscricao     BIGINT      NOT NULL,
    dt_status        TIMESTAMP   NOT NULL,
    status_inscricao VARCHAR(12) NOT NULL,
    CONSTRAINT pk_historico_status_inscricao PRIMARY KEY (ce_inscricao, dt_status),
    CONSTRAINT fk_historico_inscricao FOREIGN KEY (ce_inscricao)
        REFERENCES INSCRICAO (cp_id_inscricao),
    CONSTRAINT ck_historico_status CHECK (status_inscricao IN
        ('PENDENTE', 'CONFIRMADA', 'CANCELADA', 'CREDENCIADA'))
);

CREATE TABLE PAGAMENTO (
    cp_id_pagamento      BIGINT        PRIMARY KEY,
    ce_inscricao         BIGINT        NOT NULL,
    tp_pagamento         VARCHAR(20)   NOT NULL,
    vl_pagamento         NUMERIC(10,2) NOT NULL,
    dt_criacao           TIMESTAMP     NOT NULL,
    dt_confirmacao       TIMESTAMP,
    status_pagamento     VARCHAR(10)   NOT NULL,
    cd_transacao_externa VARCHAR(100),
    CONSTRAINT uq_pagamento_transacao UNIQUE (cd_transacao_externa),
    CONSTRAINT fk_pagamento_inscricao FOREIGN KEY (ce_inscricao)
        REFERENCES INSCRICAO (cp_id_inscricao),
    CONSTRAINT ck_pagamento_tipo CHECK (tp_pagamento IN
        ('PIX', 'CARTAO_CREDITO', 'BOLETO', 'TRANSFERENCIA', 'FATURAMENTO', 'NOTA_EMPENHO')),
    CONSTRAINT ck_pagamento_status CHECK (status_pagamento IN
        ('PENDENTE', 'APROVADO', 'RECUSADO', 'ESTORNADO')),
    CONSTRAINT ck_pagamento_confirmacao CHECK (
        (status_pagamento IN ('APROVADO', 'ESTORNADO') AND dt_confirmacao IS NOT NULL)
        OR (status_pagamento IN ('PENDENTE', 'RECUSADO') AND dt_confirmacao IS NULL)),
    CONSTRAINT ck_pagamento_datas CHECK (dt_confirmacao IS NULL OR dt_confirmacao >= dt_criacao),
    CONSTRAINT ck_pagamento_valor CHECK (vl_pagamento > 0)
);

CREATE TABLE DOCUMENTO (
    cp_id_documento    BIGINT       PRIMARY KEY,
    ce_inscricao       BIGINT       NOT NULL,
    tp_documento       VARCHAR(25)  NOT NULL,
    dt_envio           TIMESTAMP    NOT NULL,
    status_documento   VARCHAR(10)  NOT NULL,
    dt_analise         TIMESTAMP,
    ds_caminho_arquivo VARCHAR(500) NOT NULL,
    CONSTRAINT uq_documento_caminho UNIQUE (ds_caminho_arquivo),
    CONSTRAINT fk_documento_inscricao FOREIGN KEY (ce_inscricao)
        REFERENCES INSCRICAO (cp_id_inscricao),
    CONSTRAINT ck_documento_tipo CHECK (tp_documento IN
        ('COMPROVANTE_ESTUDANTE', 'RG', 'CPF', 'CRACHA')),
    CONSTRAINT ck_documento_status CHECK (status_documento IN ('PENDENTE', 'APROVADO', 'REJEITADO')),
    CONSTRAINT ck_documento_analise CHECK (
        (status_documento = 'PENDENTE' AND dt_analise IS NULL)
        OR (status_documento IN ('APROVADO', 'REJEITADO') AND dt_analise IS NOT NULL)),
    CONSTRAINT ck_documento_datas CHECK (dt_analise IS NULL OR dt_analise >= dt_envio)
);

CREATE TABLE CERTIFICADO (
    cp_id_certificado BIGINT      PRIMARY KEY,
    ce_inscricao      BIGINT      NOT NULL,
    tp_certificado    VARCHAR(15) NOT NULL,
    dt_emissao        TIMESTAMP   NOT NULL,
    cd_validacao      VARCHAR(64) NOT NULL,
    nr_via            INTEGER     NOT NULL,
    CONSTRAINT uq_certificado_validacao UNIQUE (cd_validacao),
    CONSTRAINT uq_certificado_via UNIQUE (ce_inscricao, tp_certificado, nr_via),
    CONSTRAINT fk_certificado_inscricao FOREIGN KEY (ce_inscricao)
        REFERENCES INSCRICAO (cp_id_inscricao),
    CONSTRAINT ck_certificado_tipo CHECK (tp_certificado IN ('PARTICIPACAO')),
    CONSTRAINT ck_certificado_via CHECK (nr_via >= 1)
);

CREATE TABLE REEMBOLSO (
    cp_id_reembolso  BIGINT        PRIMARY KEY,
    ce_inscricao     BIGINT        NOT NULL,
    dt_solicitacao   TIMESTAMP     NOT NULL,
    vl_reembolso     NUMERIC(10,2) NOT NULL,
    status_reembolso VARCHAR(10)   NOT NULL,
    CONSTRAINT fk_reembolso_inscricao FOREIGN KEY (ce_inscricao)
        REFERENCES INSCRICAO (cp_id_inscricao),
    CONSTRAINT ck_reembolso_status CHECK (status_reembolso IN
        ('SOLICITADO', 'EM_ANALISE', 'APROVADO', 'NEGADO', 'PAGO')),
    CONSTRAINT ck_reembolso_valor CHECK (vl_reembolso > 0)
);

-- CORREÇÃO: NOT MATERIALIZED (PostgreSQL 12+) permite que o filtro por
-- inscrição seja empurrado para dentro do CTE, em vez de varrer todo o histórico.
CREATE VIEW VW_SITUACAO_INSCRICAO AS
WITH HIST AS NOT MATERIALIZED (
    SELECT ce_inscricao,
           status_inscricao,
           dt_status,
           ROW_NUMBER() OVER (PARTITION BY ce_inscricao ORDER BY dt_status DESC) AS nr_ordem
    FROM HISTORICO_STATUS_INSCRICAO
)
SELECT i.cp_id_inscricao,
       atual.status_inscricao    AS status_atual,
       anterior.status_inscricao AS status_anterior,
       atual.dt_status           AS dt_mudanca_status,
       datas.dt_confirmacao,
       datas.dt_cancelamento,
       datas.dt_credenciamento
FROM INSCRICAO i
LEFT JOIN HIST atual
       ON atual.ce_inscricao = i.cp_id_inscricao AND atual.nr_ordem = 1
LEFT JOIN HIST anterior
       ON anterior.ce_inscricao = i.cp_id_inscricao AND anterior.nr_ordem = 2
LEFT JOIN (
    SELECT ce_inscricao,
           MAX(CASE WHEN status_inscricao = 'CONFIRMADA'  THEN dt_status END) AS dt_confirmacao,
           MAX(CASE WHEN status_inscricao = 'CANCELADA'   THEN dt_status END) AS dt_cancelamento,
           MAX(CASE WHEN status_inscricao = 'CREDENCIADA' THEN dt_status END) AS dt_credenciamento
    FROM HISTORICO_STATUS_INSCRICAO
    GROUP BY ce_inscricao
) datas ON datas.ce_inscricao = i.cp_id_inscricao;



-- População da base de dados
CREATE TABLE DIGITO_AUX (
    d INTEGER PRIMARY KEY
);

INSERT INTO DIGITO_AUX (d) VALUES (0), (1), (2), (3), (4), (5), (6), (7), (8), (9);

CREATE TABLE NUMERO_AUX (
    n INTEGER PRIMARY KEY
);

INSERT INTO NUMERO_AUX (n)
SELECT 1 + uni.d + 10 * dez.d + 100 * cen.d + 1000 * mil.d
FROM DIGITO_AUX uni
CROSS JOIN DIGITO_AUX dez
CROSS JOIN DIGITO_AUX cen
CROSS JOIN DIGITO_AUX mil
WHERE 1 + uni.d + 10 * dez.d + 100 * cen.d + 1000 * mil.d <= 5000;

CREATE TABLE PRENOME_AUX (
    idx  INTEGER     PRIMARY KEY,
    nome VARCHAR(20) NOT NULL
);

INSERT INTO PRENOME_AUX (idx, nome) VALUES
    (0, 'Ana'), (1, 'Bruno'), (2, 'Carlos'), (3, 'Daniela'), (4, 'Eduardo'),
    (5, 'Fernanda'), (6, 'Gabriel'), (7, 'Helena'), (8, 'Igor'), (9, 'Juliana'),
    (10, 'Lucas'), (11, 'Mariana'), (12, 'Nicolas'), (13, 'Olivia'), (14, 'Pedro'),
    (15, 'Rafaela'), (16, 'Samuel'), (17, 'Tatiana'), (18, 'Victor'), (19, 'Yasmin');

CREATE TABLE SOBRENOME_AUX (
    idx  INTEGER     PRIMARY KEY,
    nome VARCHAR(20) NOT NULL
);

INSERT INTO SOBRENOME_AUX (idx, nome) VALUES
    (0, 'Silva'), (1, 'Santos'), (2, 'Oliveira'), (3, 'Souza'), (4, 'Lima'),
    (5, 'Costa'), (6, 'Almeida'), (7, 'Rocha'), (8, 'Martins'), (9, 'Barbosa'),
    (10, 'Ferreira'), (11, 'Alves'), (12, 'Pereira'), (13, 'Mendes'), (14, 'Carvalho'),
    (15, 'Gomes'), (16, 'Ribeiro'), (17, 'Teixeira'), (18, 'Cavalcante'), (19, 'Monteiro');

-- CORREÇÃO: PT e AR passam a existir em PAIS (a carga de PESSOA usa BR, AR e PT)
INSERT INTO PAIS (cp_sg_pais, nm_pais) VALUES
    ('BR', 'Brasil'),
    ('AR', 'Argentina'),
    ('PT', 'Portugal');

INSERT INTO UF (cp_id_uf, sg_uf, nm_uf, ce_pais) VALUES
    (1,  'SP', 'São Paulo',           'BR'),
    (2,  'RJ', 'Rio de Janeiro',      'BR'),
    (3,  'MG', 'Minas Gerais',        'BR'),
    (4,  'PR', 'Paraná',              'BR'),
    (5,  'SC', 'Santa Catarina',      'BR'),
    (6,  'BA', 'Bahia',               'BR'),
    (7,  'DF', 'Distrito Federal',    'BR'),
    (8,  'RS', 'Rio Grande do Sul',   'BR'),
    (9,  'PE', 'Pernambuco',          'BR'),
    (10, 'CE', 'Ceará',               'BR');

INSERT INTO CIDADE (cp_id_cidade, nm_cidade, ce_uf) VALUES
    (1,  'São Paulo',      1),
    (2,  'Rio de Janeiro', 2),
    (3,  'Belo Horizonte', 3),
    (4,  'Curitiba',       4),
    (5,  'Florianópolis',  5),
    (6,  'Salvador',       6),
    (7,  'Brasília',       7),
    (8,  'Porto Alegre',   8),
    (9,  'Recife',         9),
    (10, 'Fortaleza',      10);

INSERT INTO EVENTO (cp_id_evento, sg_evento, nm_evento, ds_evento, tp_evento)
SELECT a.n,
       sg.sigla || '_' || CAST(a.n AS VARCHAR(10)),
       nm.nome || ' ' || CAST(a.n AS VARCHAR(10)),
       'Descrição detalhada sobre o evento acadêmico e tecnológico número '
           || CAST(a.n AS VARCHAR(10)),
       tp.tipo
FROM NUMERO_AUX a
JOIN (VALUES (0, 'CONBRAS'), (1, 'SIMPCOMP'), (2, 'ENEM'), (3, 'WORKPR'),
             (4, 'SECOMP'), (5, 'LATAMINFO'), (6, 'CONEXAO'), (7, 'TECHSUM'))
     AS sg (idx, sigla) ON sg.idx = MOD(a.n, 8)
JOIN (VALUES (0, 'Congresso Brasileiro de Software'), (1, 'Simpósio de Computação'),
             (2, 'Encontro Nacional de Tecnologia'), (3, 'Workshop de Programação'),
             (4, 'Semana Acadêmica'), (5, 'Conferência Latino-Americana'))
     AS nm (idx, nome) ON nm.idx = MOD(a.n, 6)
JOIN (VALUES (0, 'Congresso'), (1, 'Simpósio'), (2, 'Workshop'), (3, 'Escola'),
             (4, 'Conferência'), (5, 'Competição'), (6, 'Seminário'))
     AS tp (idx, tipo) ON tp.idx = MOD(a.n, 7)
WHERE a.n <= 50;

INSERT INTO EDICAO (cp_id_edicao, ce_evento, nr_edicao, dt_inicio_evento, dt_fim_evento,
                    dt_inicio_inscricao, dt_fim_inscricao, modalidade_evento, ce_cidade)
SELECT x.n,
       x.ce_evento,
       x.nr_edicao,
       x.dt_inicio_evento,
       CAST(x.dt_inicio_evento + MOD(x.n, 5) * INTERVAL '1' DAY AS DATE),
       CAST(x.dt_inicio_evento AS TIMESTAMP) - MOD(x.n * 3, 11) * INTERVAL '1' DAY
           - (75 + MOD(x.n * 7, 46)) * INTERVAL '1' DAY,
       CAST(x.dt_inicio_evento AS TIMESTAMP) - MOD(x.n * 3, 11) * INTERVAL '1' DAY,
       CASE MOD(x.n, 3) WHEN 0 THEN 'PRESENCIAL' WHEN 1 THEN 'REMOTO' ELSE 'HIBRIDO' END,
       CASE WHEN MOD(x.n, 3) = 1 THEN NULL ELSE 1 + MOD(x.n, 10) END
FROM (
    SELECT a.n,
           1 + MOD(a.n - 1, 50) AS ce_evento,
           1 + (a.n - 1 - MOD(a.n - 1, 50)) / 50 AS nr_edicao,
           CAST(DATE '2023-01-01'
                + ((a.n - 1 - MOD(a.n - 1, 50)) / 50) * INTERVAL '1' YEAR
                + (20 + MOD((1 + MOD(a.n - 1, 50)) * 37, 280)) * INTERVAL '1' DAY
                AS DATE) AS dt_inicio_evento
    FROM NUMERO_AUX a
    WHERE a.n <= 200
) x;

INSERT INTO CATEGORIA_INSCRICAO (cp_id_categoria, ce_edicao, nm_categoria,
                                 ds_categoria, ind_exige_comprovacao)
SELECT x.n,
       x.ce_edicao,
       t.nome,
       CASE WHEN t.idx = 1 AND MOD(x.ce_edicao, 5) = 0
            THEN 'Profissionais e pesquisadores; nesta edição exige crachá ou comprovante de vínculo.'
            ELSE t.descricao
       END,
       CASE WHEN t.idx = 1 AND MOD(x.ce_edicao, 5) = 0 THEN TRUE ELSE t.exige END
FROM (
    SELECT a.n,
           1 + MOD(a.n - 1, 200) AS ce_edicao,
           MOD(a.n - 1 + (a.n - 1 - MOD(a.n - 1, 200)) / 200, 4) AS idx_tipo
    FROM NUMERO_AUX a
    WHERE a.n <= 300
) x
JOIN (VALUES (0, 'Estudante de Graduação',
                 'Estudantes de graduação; exige comprovante de matrícula.', TRUE),
             (1, 'Profissional / Pesquisador',
                 'Profissionais do mercado e pesquisadores.', FALSE),
             (2, 'Estudante de Pós-Graduação',
                 'Estudantes de mestrado e doutorado; exige comprovante de matrícula.', TRUE),
             (3, 'Convidado / VIP',
                 'Palestrantes, convidados e patrocinadores.', FALSE))
     AS t (idx, nome, descricao, exige) ON t.idx = x.idx_tipo;

-- CORREÇÃO: passa a gravar ce_edicao (3 faixas por edição)
INSERT INTO FAIXA_INSCRICAO (cp_id_faixa, ce_edicao, nm_faixa, dt_inicio_faixa, dt_fim_faixa)
SELECT (e.cp_id_edicao - 1) * 3 + k.nr,
       e.cp_id_edicao,
       k.nome,
       e.dt_inicio_inscricao + (k.nr - 1) * INTERVAL '30' DAY,
       CASE WHEN k.nr = 3 THEN e.dt_fim_inscricao
            ELSE e.dt_inicio_inscricao + k.nr * INTERVAL '30' DAY
       END
FROM EDICAO e
CROSS JOIN (VALUES (1, 'Primeiro lote'), (2, 'Segundo lote'), (3, 'Inscrição tardia'))
     AS k (nr, nome);

-- CORREÇÃO: o vínculo categoria <-> faixa agora usa f.ce_edicao (e não aritmética de ID)
INSERT INTO PRECO_CATEGORIA_FAIXA (ce_categoria, ce_faixa, vl_preco_associado, vl_preco_nao_associado)
SELECT x.ce_categoria,
       x.ce_faixa,
       CAST(x.vl * (0.60 + 0.05 * MOD(x.ce_categoria, 4)) AS NUMERIC(10,2)),
       x.vl
FROM (
    SELECT c.cp_id_categoria AS ce_categoria,
           f.cp_id_faixa     AS ce_faixa,
           CASE WHEN c.nm_categoria = 'Convidado / VIP' AND MOD(c.ce_edicao, 3) = 0 THEN 0
                ELSE b.vl_base
                     + (f.cp_id_faixa - (c.ce_edicao - 1) * 3 - 1) * 40
                     + MOD(c.ce_edicao, 5) * 5
           END AS vl
    FROM CATEGORIA_INSCRICAO c
    JOIN FAIXA_INSCRICAO f ON f.ce_edicao = c.ce_edicao
    JOIN (VALUES ('Estudante de Graduação', 80), ('Estudante de Pós-Graduação', 120),
                 ('Profissional / Pesquisador', 220), ('Convidado / VIP', 60))
         AS b (nome, vl_base) ON b.nome = c.nm_categoria
) x;

INSERT INTO PESSOA (nm_pessoa, cpf_pessoa, passaporte_pessoa, email_pessoa, dt_nascimento, pais_pessoa)
SELECT p.nome || ' ' || s1.nome || ' ' || s2.nome,
       CASE WHEN MOD(a.n, 25) = 0 THEN NULL ELSE CAST(10000000000 + a.n AS CHAR(11)) END,
       CASE WHEN MOD(a.n, 25) = 0 THEN 'P' || CAST(a.n AS VARCHAR(10))
            WHEN MOD(a.n, 10) = 0 THEN 'AB' || CAST(a.n AS VARCHAR(10))
       END,
       'usuario' || CAST(a.n AS VARCHAR(10)) || '@email.com',
       CAST(DATE '2004-01-01' - a.n * INTERVAL '1' DAY AS DATE),
       CASE WHEN MOD(a.n, 50) = 0 THEN 'PT' WHEN MOD(a.n, 25) = 0 THEN 'AR' ELSE 'BR' END
FROM NUMERO_AUX a
JOIN PRENOME_AUX   p  ON p.idx  = MOD(a.n, 20)
JOIN SOBRENOME_AUX s1 ON s1.idx = MOD((a.n - MOD(a.n, 20)) / 20, 20)
JOIN SOBRENOME_AUX s2 ON s2.idx = MOD((a.n - MOD(a.n, 400)) / 400, 20)
ORDER BY a.n;

INSERT INTO ASSOCIACAO (cp_matricula_sbtc, ce_pessoa, dt_inicio_associacao,
                        dt_fim_associacao, status_associacao)
SELECT x.n * 10 + x.seq,
       p.cp_id_pessoa,
       x.dt_inicio,
       x.dt_fim,
       x.status
FROM (
    SELECT a.n,
           1 AS seq,
           TIMESTAMP '2022-07-01 00:00:00' + MOD(a.n * 13, 900) * INTERVAL '1' DAY AS dt_inicio,
           TIMESTAMP '2022-07-01 00:00:00' + MOD(a.n * 13, 900) * INTERVAL '1' DAY
               + INTERVAL '2' YEAR AS dt_fim,
           CASE WHEN MOD(a.n / 4, 10) IN (7, 8) THEN 'INATIVA'
                WHEN MOD(a.n / 4, 10) = 9 THEN 'SUSPENSA'
                ELSE 'ATIVA'
           END AS status
    FROM NUMERO_AUX a
    WHERE MOD(a.n, 4) = 0
    UNION ALL
    SELECT a.n,
           2,
           TIMESTAMP '2022-07-01 00:00:00' + MOD(a.n * 13, 900) * INTERVAL '1' DAY
               + INTERVAL '2' YEAR,
           TIMESTAMP '2022-07-01 00:00:00' + MOD(a.n * 13, 900) * INTERVAL '1' DAY
               + INTERVAL '3' YEAR,
           'ATIVA'
    FROM NUMERO_AUX a
    WHERE MOD(a.n, 12) = 0 AND MOD(a.n / 4, 10) < 7
) x
JOIN PESSOA p ON p.email_pessoa = 'usuario' || CAST(x.n AS VARCHAR(10)) || '@email.com';

INSERT INTO INSCRICAO (cp_id_inscricao, ce_pessoa, ce_categoria, dt_inscricao, vl_total_inscricao)
SELECT x.n,
       x.ce_pessoa,
       x.ce_categoria,
       x.dt_inscricao,
       CASE WHEN EXISTS (SELECT 1
                         FROM ASSOCIACAO a
                         WHERE a.ce_pessoa = x.ce_pessoa
                           AND a.status_associacao = 'ATIVA'
                           AND x.dt_inscricao >= a.dt_inicio_associacao
                           AND x.dt_inscricao <  a.dt_fim_associacao)
            THEN p.vl_preco_associado
            ELSE p.vl_preco_nao_associado
       END
FROM (
    SELECT a.n,
           pe.cp_id_pessoa   AS ce_pessoa,
           c.cp_id_categoria AS ce_categoria,
           e.dt_inicio_inscricao
               + MOD(a.n * 7919, (70 + MOD(e.cp_id_edicao * 7, 46)) * 1440) * INTERVAL '1' MINUTE
               AS dt_inscricao
    FROM NUMERO_AUX a
    JOIN PESSOA pe ON pe.email_pessoa = 'usuario' || CAST(a.n AS VARCHAR(10)) || '@email.com'
    JOIN CATEGORIA_INSCRICAO c ON c.cp_id_categoria = 1 + MOD(a.n, 300)
    JOIN EDICAO e ON e.cp_id_edicao = c.ce_edicao
) x
JOIN PRECO_CATEGORIA_FAIXA p ON p.ce_categoria = x.ce_categoria
JOIN FAIXA_INSCRICAO f
  ON f.cp_id_faixa = p.ce_faixa
 AND x.dt_inscricao >= f.dt_inicio_faixa
 AND x.dt_inscricao <  f.dt_fim_faixa;

CREATE TABLE CENARIO_AUX (
    ce_inscricao BIGINT        PRIMARY KEY,
    nr_sorteio   INTEGER       NOT NULL,
    cenario      VARCHAR(20)   NOT NULL,
    ind_exige    BOOLEAN       NOT NULL,
    tp_doc       VARCHAR(25),
    vl_total     NUMERIC(10,2) NOT NULL,
    dt_inscricao TIMESTAMP     NOT NULL,
    dt_doc       TIMESTAMP     NOT NULL,
    dt_conf      TIMESTAMP,
    dt_cred      TIMESTAMP,
    dt_canc      TIMESTAMP
);

INSERT INTO CENARIO_AUX (ce_inscricao, nr_sorteio, cenario, ind_exige, tp_doc, vl_total,
                         dt_inscricao, dt_doc, dt_conf, dt_cred, dt_canc)
SELECT y.ce_inscricao,
       y.nr_sorteio,
       y.cenario,
       y.ind_exige,
       y.tp_doc,
       y.vl_total,
       y.dt_inscricao,
       y.dt_doc,
       CASE WHEN y.cenario IN ('COMPLETA', 'CONFIRMADA', 'CANCELADA_COM_PAG', 'ESTORNO')
            THEN y.dt_doc + CASE WHEN y.vl_total > 0 THEN INTERVAL '2' HOUR ELSE INTERVAL '1' HOUR END
       END,
       CASE WHEN y.cenario IN ('COMPLETA', 'ESTORNO')
            THEN CAST(y.dt_inicio_evento AS TIMESTAMP)
                 + MOD(y.nr_sorteio, y.nr_dias_evento) * INTERVAL '1' DAY
                 + INTERVAL '8' HOUR
                 + MOD(y.nr_sorteio, 240) * INTERVAL '1' MINUTE
       END,
       CASE y.cenario
            WHEN 'CANCELADA_SEM_PAG' THEN y.dt_doc + INTERVAL '1' DAY
            WHEN 'CANCELADA_COM_PAG' THEN y.dt_doc + INTERVAL '2' HOUR + INTERVAL '1' DAY
       END
FROM (
    SELECT x.ce_inscricao,
           x.nr_sorteio,
           x.ind_exige,
           x.tp_doc,
           x.vl_total,
           x.dt_inscricao,
           x.dt_inicio_evento,
           x.nr_dias_evento,
           CASE WHEN NOT x.ind_exige THEN x.dt_inscricao
                WHEN MOD(x.nr_sorteio, 7) = 0 THEN x.dt_inscricao + INTERVAL '3' DAY
                ELSE x.dt_inscricao + INTERVAL '1' DAY
           END AS dt_doc,
           CASE WHEN x.cenario_base = 'AGUARDA_VALIDACAO' AND NOT x.ind_exige
                     THEN CASE WHEN x.vl_total > 0 THEN 'AGUARDA_PAGAMENTO' ELSE 'COMPLETA' END
                WHEN x.vl_total = 0 AND x.cenario_base IN ('AGUARDA_PAGAMENTO', 'ESTORNO')
                     THEN 'COMPLETA'
                WHEN x.vl_total = 0 AND x.cenario_base = 'CANCELADA_COM_PAG'
                     THEN 'CANCELADA_SEM_PAG'
                ELSE x.cenario_base
           END AS cenario
    FROM (
        SELECT w.ce_inscricao,
               w.nr_sorteio,
               w.dt_inscricao,
               w.vl_total,
               w.ind_exige,
               w.tp_doc,
               w.dt_inicio_evento,
               w.nr_dias_evento,
               CASE WHEN MOD(w.nr_sorteio, 20) < 10 THEN 'COMPLETA'
                    WHEN MOD(w.nr_sorteio, 20) < 12 THEN 'CONFIRMADA'
                    WHEN MOD(w.nr_sorteio, 20) < 14 THEN 'AGUARDA_PAGAMENTO'
                    WHEN MOD(w.nr_sorteio, 20) < 16 THEN 'AGUARDA_VALIDACAO'
                    WHEN MOD(w.nr_sorteio, 20) = 16 THEN 'CANCELADA_SEM_PAG'
                    WHEN MOD(w.nr_sorteio, 20) < 19 THEN 'CANCELADA_COM_PAG'
                    ELSE 'ESTORNO'
               END AS cenario_base
        FROM (
            SELECT i.cp_id_inscricao       AS ce_inscricao,
                   i.cp_id_inscricao
                       + (i.cp_id_inscricao - MOD(i.cp_id_inscricao, 300)) / 300 AS nr_sorteio,
                   i.dt_inscricao,
                   i.vl_total_inscricao    AS vl_total,
                   c.ind_exige_comprovacao AS ind_exige,
                   CASE WHEN c.ind_exige_comprovacao
                        THEN CASE WHEN c.nm_categoria LIKE 'Estudante%'
                                  THEN 'COMPROVANTE_ESTUDANTE' ELSE 'CRACHA' END
                   END AS tp_doc,
                   e.dt_inicio_evento,
                   1 + MOD(e.cp_id_edicao, 5) AS nr_dias_evento
            FROM INSCRICAO i
            JOIN CATEGORIA_INSCRICAO c ON c.cp_id_categoria = i.ce_categoria
            JOIN EDICAO e ON e.cp_id_edicao = c.ce_edicao
        ) w
    ) x
) y;

INSERT INTO DOCUMENTO (cp_id_documento, ce_inscricao, tp_documento, dt_envio,
                       status_documento, dt_analise, ds_caminho_arquivo)
SELECT ROW_NUMBER() OVER (ORDER BY d.ce_inscricao, d.seq),
       d.ce_inscricao,
       d.tp_documento,
       d.dt_envio,
       d.status_documento,
       d.dt_analise,
       '/uploads/documentos/inscricao_' || CAST(d.ce_inscricao AS VARCHAR(10))
           || '_envio_' || CAST(d.seq AS VARCHAR(2)) || '.pdf'
FROM (
    SELECT ce_inscricao, 1 AS seq, tp_doc AS tp_documento,
           dt_inscricao + INTERVAL '1' HOUR AS dt_envio,
           'APROVADO' AS status_documento, dt_doc AS dt_analise
    FROM CENARIO_AUX
    WHERE ind_exige = TRUE AND cenario <> 'AGUARDA_VALIDACAO' AND MOD(nr_sorteio, 7) <> 0
    UNION ALL
    SELECT ce_inscricao, 1, 'RG',
           dt_inscricao + INTERVAL '1' HOUR,
           'REJEITADO', dt_inscricao + INTERVAL '1' DAY
    FROM CENARIO_AUX
    WHERE ind_exige = TRUE AND cenario <> 'AGUARDA_VALIDACAO' AND MOD(nr_sorteio, 7) = 0
    UNION ALL
    SELECT ce_inscricao, 2, tp_doc,
           dt_inscricao + INTERVAL '2' DAY,
           'APROVADO', dt_doc
    FROM CENARIO_AUX
    WHERE ind_exige = TRUE AND cenario <> 'AGUARDA_VALIDACAO' AND MOD(nr_sorteio, 7) = 0
    UNION ALL
    SELECT ce_inscricao, 1, tp_doc,
           dt_inscricao + INTERVAL '1' HOUR,
           CASE WHEN MOD(nr_sorteio, 2) = 0 THEN 'PENDENTE' ELSE 'REJEITADO' END,
           CASE WHEN MOD(nr_sorteio, 2) = 0 THEN NULL ELSE dt_inscricao + INTERVAL '1' DAY END
    FROM CENARIO_AUX
    WHERE cenario = 'AGUARDA_VALIDACAO'
) d;

INSERT INTO PAGAMENTO (cp_id_pagamento, ce_inscricao, tp_pagamento, vl_pagamento, dt_criacao,
                       dt_confirmacao, status_pagamento, cd_transacao_externa)
SELECT ROW_NUMBER() OVER (ORDER BY z.ce_inscricao, z.seq),
       z.ce_inscricao,
       tp.tipo,
       z.vl_pagamento,
       z.dt_criacao,
       z.dt_confirmacao,
       z.status_pagamento,
       'TX-' || CAST(z.ce_inscricao AS VARCHAR(10)) || '-' || CAST(z.seq AS VARCHAR(2))
FROM (
    SELECT ce_inscricao, 1 AS seq, vl_total AS vl_pagamento,
           dt_doc + INTERVAL '30' MINUTE AS dt_criacao,
           CAST(NULL AS TIMESTAMP) AS dt_confirmacao,
           'RECUSADO' AS status_pagamento
    FROM CENARIO_AUX
    WHERE vl_total > 0 AND MOD(nr_sorteio, 3) = 0
      AND cenario IN ('COMPLETA', 'CONFIRMADA', 'CANCELADA_COM_PAG', 'ESTORNO')
    UNION ALL
    SELECT ce_inscricao, 2, vl_total, dt_doc + INTERVAL '1' HOUR, dt_conf, 'APROVADO'
    FROM CENARIO_AUX
    WHERE vl_total > 0 AND cenario IN ('COMPLETA', 'CONFIRMADA', 'CANCELADA_COM_PAG')
    UNION ALL
    SELECT ce_inscricao, 2, vl_total, dt_doc + INTERVAL '1' HOUR, dt_conf, 'ESTORNADO'
    FROM CENARIO_AUX
    WHERE cenario = 'ESTORNO'
    UNION ALL
    SELECT ce_inscricao, 3, vl_total, dt_doc + INTERVAL '1' DAY,
           dt_doc + INTERVAL '1' DAY + INTERVAL '1' HOUR, 'APROVADO'
    FROM CENARIO_AUX
    WHERE cenario = 'ESTORNO'
    UNION ALL
    SELECT ce_inscricao, 2, vl_total, dt_doc + INTERVAL '1' HOUR, NULL,
           CASE WHEN MOD(nr_sorteio, 2) = 0 THEN 'PENDENTE' ELSE 'RECUSADO' END
    FROM CENARIO_AUX
    WHERE cenario = 'AGUARDA_PAGAMENTO'
    UNION ALL
    SELECT ce_inscricao, 2, vl_total, dt_doc + INTERVAL '1' HOUR, NULL, 'RECUSADO'
    FROM CENARIO_AUX
    WHERE cenario = 'CANCELADA_SEM_PAG' AND vl_total > 0 AND MOD(nr_sorteio, 3) = 0
) z
JOIN CENARIO_AUX ca ON ca.ce_inscricao = z.ce_inscricao
JOIN (VALUES (0, 'PIX'), (1, 'CARTAO_CREDITO'), (2, 'BOLETO'),
             (3, 'TRANSFERENCIA'), (4, 'FATURAMENTO'), (5, 'NOTA_EMPENHO'))
     AS tp (idx, tipo) ON tp.idx = MOD(ca.nr_sorteio + z.seq, 6);

INSERT INTO HISTORICO_STATUS_INSCRICAO (ce_inscricao, dt_status, status_inscricao)
SELECT ce_inscricao, dt_inscricao, 'PENDENTE'    FROM CENARIO_AUX
UNION ALL
SELECT ce_inscricao, dt_conf,      'CONFIRMADA'  FROM CENARIO_AUX WHERE dt_conf IS NOT NULL
UNION ALL
SELECT ce_inscricao, dt_cred,      'CREDENCIADA' FROM CENARIO_AUX WHERE dt_cred IS NOT NULL
UNION ALL
SELECT ce_inscricao, dt_canc,      'CANCELADA'   FROM CENARIO_AUX WHERE dt_canc IS NOT NULL;

INSERT INTO CERTIFICADO (cp_id_certificado, ce_inscricao, tp_certificado,
                         dt_emissao, cd_validacao, nr_via)
SELECT ROW_NUMBER() OVER (ORDER BY s.ce_inscricao, v.nr_via),
       s.ce_inscricao,
       'PARTICIPACAO',
       CAST(e.dt_fim_evento AS TIMESTAMP) + INTERVAL '2' DAY + INTERVAL '10' HOUR
           + (v.nr_via - 1) * INTERVAL '20' DAY,
       'CERT-' || CAST(s.ce_inscricao AS VARCHAR(10)) || '-' || CAST(v.nr_via AS VARCHAR(2))
           || '-' || CAST(MOD(s.ce_inscricao * 7919 + v.nr_via * 104729, 1000003) AS VARCHAR(10)),
       v.nr_via
FROM CENARIO_AUX s
JOIN INSCRICAO i ON i.cp_id_inscricao = s.ce_inscricao
JOIN CATEGORIA_INSCRICAO c ON c.cp_id_categoria = i.ce_categoria
JOIN EDICAO e ON e.cp_id_edicao = c.ce_edicao
CROSS JOIN (VALUES (1), (2)) AS v (nr_via)
WHERE s.dt_cred IS NOT NULL
  AND e.dt_fim_evento < CURRENT_DATE
  AND (v.nr_via = 1 OR MOD(s.nr_sorteio, 50) = 0);

INSERT INTO REEMBOLSO (cp_id_reembolso, ce_inscricao, dt_solicitacao, vl_reembolso, status_reembolso)
SELECT ROW_NUMBER() OVER (ORDER BY s.ce_inscricao),
       s.ce_inscricao,
       s.dt_canc + INTERVAL '1' HOUR,
       CAST(s.vl_total * pc.fator AS NUMERIC(10,2)),
       st.status
FROM CENARIO_AUX s
JOIN (VALUES (0, 1.00), (1, 0.50), (2, 0.80)) AS pc (idx, fator)
  ON pc.idx = MOD(s.nr_sorteio, 3)
JOIN (VALUES (0, 'SOLICITADO'), (1, 'EM_ANALISE'), (2, 'APROVADO'), (3, 'NEGADO'), (4, 'PAGO'))
     AS st (idx, status) ON st.idx = MOD((s.nr_sorteio - MOD(s.nr_sorteio, 20)) / 20, 5)
WHERE s.cenario = 'CANCELADA_COM_PAG';

DROP TABLE CENARIO_AUX;
DROP TABLE SOBRENOME_AUX;
DROP TABLE PRENOME_AUX;
DROP TABLE NUMERO_AUX;
DROP TABLE DIGITO_AUX;

-- Estatísticas atualizadas após a carga
ANALYZE;
