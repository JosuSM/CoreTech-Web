SET NAMES utf8mb4;

DROP DATABASE IF EXISTS CoreTech;
CREATE DATABASE CoreTech CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE CoreTech;


/* TABELAS PRINCIPAIS */

CREATE TABLE Categorias (
	idcategoria INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50),
    descricao TEXT
);

CREATE TABLE Produtos (
	idproduto INT PRIMARY KEY AUTO_INCREMENT,
    idcategoria INT,
    nome VARCHAR(100) NOT NULL,
    marca VARCHAR(50),
    sku VARCHAR(50) UNIQUE,
    preco_base DECIMAL (10,2) NOT NULL,
    prebuilt BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (idcategoria) REFERENCES Categorias(idcategoria)
);

CREATE TABLE SpecsProdutos (
	idspecs INT PRIMARY KEY AUTO_INCREMENT,
    idproduto INT,
    nome VARCHAR(50),
    valor VARCHAR(50),
    FOREIGN KEY (idproduto) REFERENCES Produtos(idproduto)
);
 
 /* TABELAS DE INVENTÁRIO & LOGISTICA */
 
 CREATE TABLE Inventario (
	idinventario INT PRIMARY KEY AUTO_INCREMENT,
    idproduto INT,
    stock INT,
    localizacao VARCHAR(50),
    FOREIGN KEY (idproduto) REFERENCES Produtos(idproduto)
);

CREATE TABLE Fornecedores (
	idfornecedor INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50),
    tempo_entrega INT,
    rating_fiabilidade TINYINT
);

ALTER TABLE Inventario ADD COLUMN idfornecedor INT, ADD FOREIGN KEY (idfornecedor) REFERENCES Fornecedores (idfornecedor);

/* TABELAS DE PCs */

CREATE TABLE Builds (
	idbuild INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50),
    idproduto_caixa INT,
    preco_montagem DECIMAL (5,2),
    periodo_garantia INT,
    FOREIGN KEY (idproduto_caixa) REFERENCES Produtos(idproduto)
);

CREATE TABLE Componentes_Builds (
	idbuild INT,
    idproduto INT,
    quantidade INT NOT NULL DEFAULT 1,
    PRIMARY KEY (idbuild, idproduto),
    FOREIGN KEY (idbuild) REFERENCES Builds(idbuild),
    FOREIGN KEY (idproduto) REFERENCES Produtos(idproduto)
);

/* TABELAS DE VENDAS & CLIENTES */

CREATE TABLE Clientes (
	idclientes INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50),
    email VARCHAR(100) NOT NULL UNIQUE,
    nif CHAR(9) UNIQUE,
    contacto VARCHAR(20),
    morada TEXT,
    codigo_postal VARCHAR(10),
    tipo_cliente ENUM ('Individual', 'Empresa')
);

CREATE TABLE Encomendas (
	idencomenda INT PRIMARY KEY AUTO_INCREMENT,
    idclientes INT,
    data_encomenda DATETIME DEFAULT CURRENT_TIMESTAMP,
    estado ENUM ('Pendente', 'Processamento', 'Pago' , 'Enviado', 'Entregue', 'Cancelado'),
    total DECIMAL(10,2),
    metodo_pagamento ENUM ('Multibanco', 'MBWAY', 'Cartao', 'Numerario', 'Transferencia'),
    FOREIGN KEY (idclientes) REFERENCES Clientes(idclientes)
);

CREATE TABLE Items_Encomenda (
	iditem INT PRIMARY KEY AUTO_INCREMENT,
    idencomenda INT,
    idproduto INT,
    quantidade INT,
    preco DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (idencomenda) REFERENCES Encomendas(idencomenda),
    FOREIGN KEY (idproduto) REFERENCES Produtos(idproduto)
);
 
 CREATE TABLE Garantias (
	idgarantia INT PRIMARY KEY AUTO_INCREMENT,
    iditem INT,
    num_serie VARCHAR(50) UNIQUE NOT NULL,
    data_inicio DATE NOT NULL,
    data_fim DATE NOT NULL,
    estado_garantia ENUM ('Ativa', 'Expirada', 'Substituida', 'Em_RMA') DEFAULT 'Ativa',
    observacoes TEXT,
    FOREIGN KEY (iditem) REFERENCES Items_Encomenda(iditem)
);

	/* INTRODUÇÃO DE DADOS */
 
 
-- HARDWARE 
 
INSERT INTO Categorias (nome, descricao) VALUES
('Processadores (CPU)', 'Intel Core e AMD Ryzen para desktops e servidores.'),
('Motherboards', 'Motherboards de diversos sockets (AM4, AM5, LGA1700) e tamanhos.'),
('Placas Gráficas (GPU)', 'NVIDIA GeForce e AMD Radeon para gaming e trabalho profissional.'),
('Memória RAM', 'Módulos DDR4 e DDR5 para desktops e portáteis.'),
('Armazenamento (SSD/HDD)', 'Discos rígidos e unidades de estado sólido NVMe e SATA.'),
('Fontes de Alimentação (PSU)', 'Unidades de energia com certificação 80 Plus.'),
('Caixas (Chassis)', 'Estruturas para PC de diversos formatos: ATX, Micro-ATX e ITX.');

-- NETWORK & PREBUILTS

INSERT INTO Categorias (nome, descricao) VALUES
('Computadores Gaming', 'PCs pré-configurados otimizados para alto desempenho em videojogos.'),
('Portáteis', 'Laptops e Workstations móveis.'),
('Servidores & Networking', 'Equipamento de rede, routers, switches e hardware de servidor.');

-- PERIFÉRICOS & ACESSÓRIOS

INSERT INTO Categorias (nome, descricao) VALUES
('Monitores', 'Ecrãs gaming, profissionais e de escritório.'),
('Teclados & Ratos', 'Periféricos de entrada com e sem fios.'),
('Áudio', 'Headsets, colunas e microfones.');

-- SOFTWARE & SERVIÇOS

INSERT INTO Categorias (nome, descricao) VALUES
('Software & Licenças', 'Sistemas operativos Windows e software de produtividade.'),
('Serviços Técnicos', 'Montagem, limpeza, diagnóstico e reparação de hardware.');

-- PRODUTOS
 
INSERT INTO Produtos (idcategoria, nome, marca, sku, preco_base, prebuilt) VALUES
(1, 'Ryzen 7 5700G' , 'AMD' , 'AMD-R7-5700G' , 211.41 , FALSE),
(1, 'Core i9 14900KS' , 'INTEL' , 'INTEL-I9-14900KS' , 742.49 , FALSE),
(2, 'H610M-HDV/M.2+ D5' , 'ASROCK' , 'ASROCK-H610M-HDV-M2-D5' , 63.59 , FALSE),
(2, 'Z790 UD' , 'Gigabyte' , 'Gigabyte-Z790-UD' , 3000.00 , FALSE),
(3, 'GeForce RTX 3060 12GB' , 'NVIDIA' , 'NV-RTX3060-12' , 390.99 , FALSE),
(4, 'Pro 64GB DDR5-5600', 'CRUCIAL' , 'CRU-PRO-64G-D5' , 799.99 , FALSE),
(7, 'Meshify 3 XL Ambience Pro RGB White TG Clear Tint' , 'FRACTAL DESIGN' , 'FD-C-MES3X-05' , 299.99 , FALSE),
(1, 'PC Gaming "Flaming Core" v1' , 'CoreTech' , 'CT-BUILD-001' , 2500.00, TRUE);

-- SPECS PRODUTOS

INSERT INTO SpecsProdutos (idproduto, nome, valor) VALUES
-- Ryzen 7 5700G
(1, 'Socket', 'AM4'),
(1, 'Núcleos/Threads', '8/16'),
(1, 'Gráficos Integrados' , 'Radeon Vega 8'),
(1, 'Frequência Base' , '3.8 GHz'),

-- Core i9 14900KS
(2, 'Socket', 'LGA1700'),
(2, 'Núcleos/Threads' , '24/32'),
(2, 'Frequência Max' , '6.2 GHz'),
(2, 'Consumo Base' , '150W'),

-- ASROCK H610M-HDV/M.2
(3, 'Formato' , 'Micro-ATX'),
(3, 'Chipset' , 'Intel H610'),
(3, 'Tipo de Memória' , 'DDR5'),
(3, 'Slots M.2', '1x Gen3 x4'),

-- Gigabyte Z790 UD
(4, 'Formato' , 'ATX'),
(4, 'Chipset'  , 'Intel Z790'),
(4, 'PCIe' , '1x Gen5 x16'),

-- RTX 3060 12GB
(5, 'Memória VRAM', '12GB GDDR6'),
(5, 'Interface' , '192-bit'),
(5, 'CUDA Cores' , '3584'),

-- Crucial Pro 64GB DDR5
(6, 'Capacidade', '64GB (2x32GB)'),
(6, 'Velocidade', '5600 MT/s'),
(6, 'Latência', 'CL46'),

-- Fractal Design Meshify 3 XL
(7, 'Tipo' , 'Full Tower'),
(7, 'Suporte Motherboard' , 'ATX / mATX / ITX'),
(7, 'Painel Lateral', 'Vidro Temperado'),

-- PC Gaming "Flaming Core" v1
(8, 'Configuração' , 'Custom CoreTech'),
(8, 'Sistema Operativo' , 'Nobara Linux'),
(8, 'Garantia de Montagem' , '5 Anos');

-- INVENTARIO

INSERT INTO Inventario (idproduto, stock, localizacao) VALUES
(1, 15, 'Armazém A - Prateleira 01'),
(2, 5, 'Armazém A - Prateleira 01'),
(3, 22, 'Armazém B - Prateleira 04'),
(4, 3, 'Armazém B - Prateleira 05'),
(5, 12, 'Armazém C - Prateleira 02'),
(6, 40, 'Armazém B - Prateleira 10'),
(7, 8, 'Armazém D - Prateleira 02'),
(8, 2, 'Showroom - Expositor Principal');

-- FORNECEDORES

INSERT INTO Fornecedores (nome, tempo_entrega, rating_fiabilidade) VALUES
('Gigabyte', 1, 3),
('AMD', 4, 5),
('Intel', 5, 3),
('ASRock', 7, 2),
('NVIDIA', 10, 4),
('Crucial', 10, 4),
('Fractal Design', 12, 4);

-- BUILDS

INSERT INTO Builds (nome, idproduto_caixa, preco_montagem, periodo_garantia) VALUES
('Flaming Core v1', 7, 50.00, 3),
('Workstation Pro', 7, 75.00, 5),
('Entry Level Gamer', 7, 35.00, 2);

-- COMPONENTES BUILDS

-- Build 1: "Flaming Core v1" (Gaming Alta Performance)
INSERT INTO Componentes_Builds (idbuild, idproduto, quantidade) VALUES
(1, 2, 1), -- 1x Core i9 14900KS
(1, 4, 1), -- 1x Gigabyte Z790 UD Motherboard
(1, 5, 2), -- 2x RTX 3060 12GB (Dual GPU)
(1, 6, 1); -- 1X Crucial 64GB DDR5 RAM

-- Build 2: "Workstation Pro" (Focus na Produtividade)
INSERT INTO Componentes_Builds (idbuild, idproduto, quantidade) VALUES
(2, 1, 1), -- 1x Ryzen 7 5700G
(2, 3, 1), -- 1x ASROCK H610M Motherboard
(2, 6, 2); -- 2x Crucial 64GB DDR5 (128GB RAM Total)

-- Build 3: "Entry Level Gamer" (Focus no Custo Eficiencia)
INSERT INTO Componentes_Builds (idbuild, idproduto, quantidade) VALUES
(3, 1, 1), -- 1x Ryzen 7 5700G
(3, 3, 1), -- 1x ASROCK H610M Motherboard
(3, 6, 1); -- 1x Crucial 64GB DDR5 RAM

-- CLIENTES

INSERT INTO Clientes (nome, email, nif, contacto, morada, codigo_postal, tipo_cliente) VALUES
('João Silva', 'joao.silva@gmail.com', '123456789', '912345678', 'Rua da Rua, 14, 3º Esq', '1000-001', 'Individual'),
('Afonso Augusto', 'zezinhodopipo@hotmail.com', '987654321', '933445566', 'Rua da Cavada, 18, 2º Dir', '4520-293', 'Individual'),
('Carlos Gomes', 'gomes123@gmail.com', '270253211', '913555312', 'Rua dos Moinhos, 20, 1º Esq', '4520-300', 'Individual'),
('SquareCube', 'squarecube@gmail.com', '500241277', '21739914', 'Avenida Boavista, 25', '4200-530', 'Empresa'),
('RoundBall', 'roundball@protonmail.com', '500241276', '21739915', 'Rua dos Aliados, 79', '2605-801', 'Empresa');

-- ENCOMENDAS

INSERT INTO Encomendas (idclientes, data_encomenda, estado, total, metodo_pagamento) VALUES
(1, '2026-01-01 10:30:00', 'Entregue', 211.41, 'MBWAY'),
(3, '2026-01-14 15:15:00', 'Pago', 3500.00, 'Transferencia'),
(2, '2026-01-25 09:00:00', 'Processamento', 390.99, 'Cartao'),
(5, '2026-02-02 18:00:00', 'Pendente', 2500.00, 'Multibanco'),
(3, '2026-02-17 11:00:00', 'Enviado', 799.99, 'Transferencia');

-- ITEMS ENCOMENDAS

INSERT INTO Items_Encomenda (idencomenda, idproduto, quantidade, preco) VALUES
-- Encomenda 1: João Silva comprou um CPU
(1, 1, 1, 211.41),

-- Encomenda 2: Carlos Gomes comprou uma Motherboard
(2, 2, 1, 3000.00),

-- Encomenda 3: Afonso Augusto comprou uma GPU
(3, 3, 1, 390.99),

-- Encomenda 4: RoundBall compraram o PC prebuilt "Flaming Core"
(4, 8, 1, 2500.00),

-- Encomenda 5: Carlos Gomes comprou um stick de Memória RAM
(5, 4, 1, 799.99);

-- GARANTIAS

INSERT INTO Garantias (iditem, num_serie, data_inicio, data_fim, estado_garantia, observacoes) VALUES
-- Encomenda 1
(1, 'SN-AMD-5700G-001A', '2026-01-01', '2029-01-01', 'Ativa', 'Garantia standard 3 anos.'),

-- Encomenda 2
(2, 'SN-INTEL-I9-999KS', '2026-01-14', '2029-01-14', 'Ativa', 'Garantia standard 3 anos.'),

-- Encomenda 3
(3, 'SN-ASROCK-H610-BC2', '2026-01-25', '2029-01-25', 'Ativa', 'Garantia limitada de fabricante.'),

-- Encomenda 4
(4, 'CT-FLAMING-2026-V1', '2026-02-02', '2031-02-02', 'Ativa', 'Garantia premium 5 anos - Cliente VIP Empresa.'),

-- Encomenda 5
(5, 'SN-CRU-D5-64G-X01', '2026-02-17', '2029-02-17', 'Ativa', 'Garantia vitalícia limitada de fabricante.');


-- Alerta de Pouco Stock Query (1 pergunta só com critérios - 1 tabela)

SELECT
	idproduto AS 'ID Produto',
    stock AS 'Stock Atual',
    localizacao AS 'Localização'
FROM Inventario
WHERE stock < 5
ORDER BY stock ASC;


-- Histórico de Cliente onde já está como 'Entregue ou Pago' (1 pergunta só com critérios - n tabelas)

SELECT
	c.nome AS 'Cliente',
    c.tipo_cliente AS 'Tipo',
    e.data_encomenda AS 'Data de Venda',
    p.nome AS 'Produto',
    i.quantidade AS 'Quantidade',
    i.preco AS 'Preco',
    (i.quantidade * i.preco) AS 'Subtotal',
    g.num_serie AS 'Serial Number',
    g.data_fim AS 'Validade da Garantia'
FROM Clientes c
JOIN Encomendas e ON c.idclientes = e.idclientes
JOIN Items_Encomenda i ON e.idencomenda = i.idencomenda
JOIN Produtos p ON i.idproduto = p.idproduto
LEFT JOIN Garantias g ON i.iditem = g.iditem
WHERE e.estado = 'Entregue' OR e.estado = 'Pago'
ORDER BY e.data_encomenda DESC;

-- Nº de Produtos Unicos por Cliente (1 pergunta com Group By - Distinct)

SELECT
	c.nome AS 'Cliente',
    COUNT(DISTINCT i.idproduto) AS 'Diferentes Produtos Comprados',
    SUM(i.quantidade) AS 'Total de Items Fisicos'
FROM Clientes c
JOIN Encomendas e ON c.idclientes = e.idclientes
JOIN Items_Encomenda i ON e.idencomenda = i.idencomenda
GROUP BY c.idclientes, c.nome
ORDER BY 'Diferentes Produtos Comprados' DESC;

-- Clientes de Grande Valor AKA Whales (1 pergunta com Group By - Critérios)

SELECT
	c.nome AS 'Cliente',
    COUNT(e.idencomenda) AS 'Total de Encomendas',
    SUM(e.total) AS 'Valor Total Gasto'
FROM Clientes c 
JOIN Encomendas e ON c.idclientes = e.idclientes
GROUP BY c.idclientes, c.nome
HAVING SUM(e.total) > 500
ORDER BY 'Valor Total Gasto' DESC;

-- Clientes que se Registraram mas nunca compraram nada (1 pergunta com NOT IN)

SELECT
	nome AS 'Cliente',
    email AS 'Email'
FROM Clientes
WHERE idclientes NOT IN (SELECT idclientes FROM Encomendas);

-- Popularidade de Cada Produto (1 pergunta com Subquery)

SELECT
	p.nome AS 'Produto',
    p.preco_base AS 'Preço Atual',
    (SELECT SUM(i.quantidade) FROM Items_Encomenda i WHERE i.idproduto = p.idproduto) AS 'Total Vendido',
    (SELECT inv.stock FROM Inventario inv WHERE inv.idproduto = p.idproduto) AS 'Stock Restante'
FROM Produtos p 
ORDER BY 'Total Vendido' DESC;
    
-- Diferença de Preço (1 pergunta com calculo de max/min)

SELECT
	nome AS 'Produto',
    preco_base AS 'Preço',
    (SELECT MAX(preco_base) FROM Produtos) AS 'Preço Máximo',
    -- O quanto mais barato é comparado ao mais caro?
    ((SELECT MAX(preco_base) FROM Produtos) - preco_base) AS 'Diferença entre este Produto e o Mais Caro da Loja'
FROM Produtos
ORDER BY preco_base DESC;

-- Livro de Contactos (1 pergunta com UNION)

SELECT
	nome AS 'Nome',
    email AS 'Contacto',
    'Cliente' AS Relacao
FROM Clientes
UNION
SELECT
	nome AS 'Nome',
    'N/A' AS 'Contacto',
    'Fornecedor' AS Relacao
FROM Fornecedores;

-- Estado de Stock (1 pergunta com IF)

SELECT
	p.nome AS 'Produto',
    i.stock AS 'Quantidade',
    IF (i.stock > 0, 'Disponivel', 'Esgotado') AS 'Estado de Stock'
FROM Produtos p 
JOIN Inventario i ON p.idproduto = i.idproduto;


-- Desvio de Mercado (1 pergunta com subquery + calculo)

SELECT
	nome AS 'Produto',
    preco_base AS 'Preço',
    -- Subquery que calcula a média
    (SELECT AVG(preco_base) FROM Produtos) AS 'Media Geral',
    -- Calculo: Preço Atual - Media
    ROUND(preco_base - (SELECT AVG(preco_base) FROM Produtos), 2) AS 'Valor de Diferença',
    -- Calculo de Percentagem: ((Preço / Media) - 1) * 100
    CONCAT( 
		ROUND(((preco_base / (SELECT AVG(preco_base) FROM Produtos)) - 1) * 100, 2), '%' ) AS 'Desvio'
FROM Produtos
ORDER BY ((preco_base / (SELECT AVG(preco_base) FROM Produtos)) - 1) * 100 DESC;