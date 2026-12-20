-- =====================================================================
-- Sistema de Estoque e Consulta de Produtos  |  PostgreSQL
-- =====================================================================
-- COMO USAR
-- 1) Crie o banco (rode esta linha sozinha, conectado ao banco "postgres"):
--        CREATE DATABASE inventory_management;
-- 2) Conecte-se ao banco inventory_management.
-- 3) Rode o restante deste script.
-- =====================================================================

-- ---------------------------------------------------------------------
-- (Opcional) Limpar tudo para recriar do zero. Apaga os dados!
-- ---------------------------------------------------------------------
-- DROP VIEW  IF EXISTS vw_relatorio_mensal, vw_ponto_equilibrio, vw_produto_estoque;
-- DROP TABLE IF EXISTS item_venda, venda, item_compra, compra, produto, modelo, marca, usuario;

-- ---------------------------------------------------------------------
-- Usuário (acesso com senha)
-- A coluna guarda o HASH da senha (BCrypt), nunca a senha em texto puro.
-- ---------------------------------------------------------------------
CREATE TABLE usuario (
                         id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                         username    VARCHAR(50)  NOT NULL UNIQUE,
                         senha_hash  VARCHAR(100) NOT NULL
);

-- ---------------------------------------------------------------------
-- Categorização: marca -> modelo -> produto
-- ---------------------------------------------------------------------
CREATE TABLE marca (
                       id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                       nome  VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE modelo (
                        id        INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                        nome      VARCHAR(100) NOT NULL,
                        marca_id  INTEGER NOT NULL REFERENCES marca (id),
                        CONSTRAINT uq_modelo_marca UNIQUE (marca_id, nome)
);

CREATE TABLE produto (
                         id            INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                         nome          VARCHAR(150)  NOT NULL,
                         modelo_id     INTEGER       NOT NULL REFERENCES modelo (id),
                         sabor		  VARCHAR(150)  NOT NULL,
                         quantidade    INTEGER       NOT NULL DEFAULT 0   CHECK (quantidade >= 0),
                         preco_compra  NUMERIC(12,2) NOT NULL DEFAULT 0   CHECK (preco_compra >= 0),
                         preco_venda   NUMERIC(12,2) NOT NULL DEFAULT 0   CHECK (preco_venda >= 0),
                         limite_alerta INTEGER       NOT NULL DEFAULT 2   CHECK (limite_alerta >= 0),
                         imagem        VARCHAR(255)  -- nome do arquivo salvo na pasta de uploads
);

-- ---------------------------------------------------------------------
-- Compras (entradas de mercadoria)
-- ---------------------------------------------------------------------
CREATE TABLE compra (
                        id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                        data  DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE item_compra (
                             id              INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                             compra_id       INTEGER       NOT NULL REFERENCES compra (id) ON DELETE CASCADE,
                             produto_id      INTEGER       NOT NULL REFERENCES produto (id),
                             quantidade      INTEGER       NOT NULL CHECK (quantidade > 0),
                             preco_unitario  NUMERIC(12,2) NOT NULL CHECK (preco_unitario >= 0)
);

-- ---------------------------------------------------------------------
-- Vendas (saídas de mercadoria)
-- O preço é copiado para o item no momento da venda, para que mudanças
-- futuras de preço não alterem o histórico nem o cálculo de lucro.
-- ---------------------------------------------------------------------
CREATE TABLE venda (
                       id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                       data  DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE item_venda (
                            id              INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                            venda_id        INTEGER       NOT NULL REFERENCES venda (id) ON DELETE CASCADE,
                            produto_id      INTEGER       NOT NULL REFERENCES produto (id),
                            quantidade      INTEGER       NOT NULL CHECK (quantidade > 0),
                            preco_unitario  NUMERIC(12,2) NOT NULL CHECK (preco_unitario >= 0)
);

-- ---------------------------------------------------------------------
-- Índices nas chaves estrangeiras e nas datas (consultas e relatórios)
-- ---------------------------------------------------------------------
CREATE INDEX idx_modelo_marca        ON modelo (marca_id);
CREATE INDEX idx_produto_modelo      ON produto (modelo_id);
CREATE INDEX idx_item_compra_compra  ON item_compra (compra_id);
CREATE INDEX idx_item_compra_produto ON item_compra (produto_id);
CREATE INDEX idx_item_venda_venda    ON item_venda (venda_id);
CREATE INDEX idx_item_venda_produto  ON item_venda (produto_id);
CREATE INDEX idx_compra_data         ON compra (data);
CREATE INDEX idx_venda_data          ON venda (data);

-- ---------------------------------------------------------------------
-- View: produtos com marca, modelo e status de estoque
--   SEM_ESTOQUE : quantidade = 0
--   ACABANDO    : quantidade entre 1 e limite_alerta (padrão: 2)
--   DISPONIVEL  : demais casos
-- ---------------------------------------------------------------------
CREATE VIEW vw_produto_estoque AS
SELECT  p.id,
        p.nome,
        ma.nome AS marca,
        mo.nome AS modelo,
        p.quantidade,
        p.limite_alerta,
        p.preco_compra,
        p.preco_venda,
        p.imagem,
        CASE
            WHEN p.quantidade = 0                THEN 'SEM_ESTOQUE'
            WHEN p.quantidade <= p.limite_alerta THEN 'ACABANDO'
            ELSE 'DISPONIVEL'
            END AS status_estoque
FROM    produto p
            JOIN    modelo  mo ON mo.id = p.modelo_id
            JOIN    marca   ma ON ma.id = mo.marca_id;

-- ---------------------------------------------------------------------
-- View: total comprado, total vendido, lucro e ponto de equilíbrio
-- ja_deu_lucro = TRUE quando o total vendido passa o total investido.
-- ---------------------------------------------------------------------
CREATE VIEW vw_ponto_equilibrio AS
SELECT  tc.total                AS total_comprado,
        tv.total                AS total_vendido,
        tv.total - tc.total     AS lucro,
        tv.total > tc.total     AS ja_deu_lucro
FROM   (SELECT COALESCE(SUM(quantidade * preco_unitario), 0) AS total FROM item_compra) tc,
       (SELECT COALESCE(SUM(quantidade * preco_unitario), 0) AS total FROM item_venda)  tv;

-- ---------------------------------------------------------------------
-- View: levantamento mensal (compras, vendas e lucro por mês)
-- ---------------------------------------------------------------------
CREATE VIEW vw_relatorio_mensal AS
WITH compras AS (
    SELECT date_trunc('month', c.data)::date AS mes,
        SUM(ic.quantidade * ic.preco_unitario) AS total
    FROM   compra c
               JOIN   item_compra ic ON ic.compra_id = c.id
    GROUP  BY 1
),
     vendas AS (
         SELECT date_trunc('month', v.data)::date AS mes,
             SUM(iv.quantidade * iv.preco_unitario) AS total
         FROM   venda v
                    JOIN   item_venda iv ON iv.venda_id = v.id
         GROUP  BY 1
     ),
     meses AS (
         SELECT mes FROM compras
         UNION
         SELECT mes FROM vendas
     )
SELECT  m.mes,
        COALESCE(c.total, 0)                      AS total_comprado,
        COALESCE(v.total, 0)                      AS total_vendido,
        COALESCE(v.total, 0) - COALESCE(c.total, 0) AS lucro
FROM    meses m
            LEFT JOIN compras c ON c.mes = m.mes
            LEFT JOIN vendas  v ON v.mes = m.mes
ORDER BY m.mes;

-- =====================================================================
-- EXEMPLOS DE CONSULTA (descomente para testar)
-- =====================================================================
-- Produtos em alerta (sem estoque ou acabando):
--   SELECT * FROM vw_produto_estoque WHERE status_estoque <> 'DISPONIVEL';
--
-- Busca por marca e modelo:
--   SELECT * FROM vw_produto_estoque WHERE marca ILIKE 'Samsung' AND modelo ILIKE 'Galaxy%';
--
-- Valor total da mercadoria comprada:
--   SELECT total_comprado FROM vw_ponto_equilibrio;
--
-- Já está dando lucro?
--   SELECT ja_deu_lucro, lucro FROM vw_ponto_equilibrio;
--
-- Levantamento de um mês específico (ex.: dezembro de 2026):
--   SELECT * FROM vw_relatorio_mensal WHERE mes = DATE '2026-12-01';
--
-- Usuário inicial: gere o hash BCrypt pela aplicação (nunca grave a senha pura) e use:
--   INSERT INTO usuario (username, senha_hash) VALUES ('admin', '<hash_bcrypt_gerado_pela_aplicacao>');