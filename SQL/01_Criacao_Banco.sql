
-- Criando o Banco de dados projeto -- 
CREATE DATABASE Projeto_ecommerce;

USE Projeto_ecommerce;

-- Criando as tabelas --

CREATE TABLE Cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(150) UNIQUE NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    data_cadastro DATE NOT NULL
);

CREATE TABLE Pessoa_Fisica (
    id_cliente INT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    cpf CHAR(11) UNIQUE NOT NULL,

    CONSTRAINT FK_id_cliente_fisica
        FOREIGN KEY (id_cliente)
        REFERENCES Cliente(id_cliente)
        ON DELETE CASCADE
);

CREATE TABLE Pessoa_Juridica (
    id_cliente INT PRIMARY KEY,
    razao_social VARCHAR (150) NOT NULL,
    cnpj CHAR(14) UNIQUE NOT NULL,

    CONSTRAINT FK_id_cliente_juridica
        FOREIGN KEY (id_cliente)
        REFERENCES Cliente(id_cliente)
        ON DELETE CASCADE        
);

CREATE TABLE Endereco (
    id_endereco INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    logradouro VARCHAR (150) NOT NULL,
    numero VARCHAR(10) NOT NULL,
    complemento VARCHAR (150),
    bairro VARCHAR (150) NOT NULL,
    cidade VARCHAR (50) NOT NULL,
    estado CHAR(2) NOT NULL,
    cep CHAR(8) NOT NULL,

    CONSTRAINT FK_id_cliente_endereco
        FOREIGN KEY (id_cliente)
        REFERENCES Cliente(id_cliente)     
);

CREATE TABLE Fornecedor (
    id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    razao_social VARCHAR (150) NOT NULL,
    cnpj CHAR (14) UNIQUE NOT NULL,
    email VARCHAR (150) NOT NULL,
    telefone VARCHAR (20) NOT NULL
);

CREATE TABLE Produto (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    id_fornecedor INT NOT NULL,
    nome VARCHAR (150) NOT NULL,
    descricao VARCHAR (200) NOT NULL,
    preco DECIMAL(10,2) NOT NULL,
    peso DECIMAL(10,3) NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT FK_id_fornecedor
        FOREIGN KEY (id_fornecedor)
        REFERENCES Fornecedor(id_fornecedor)
        ON DELETE CASCADE,
    
    CONSTRAINT CHK_produto_preco
        CHECK (preco>=0),
    
    CONSTRAINT CHK_peso_produto
        CHECK (peso>=0),
    
    CONSTRAINT CHK_produto_ativo
        CHECK (ativo IN (0,1))
);

CREATE TABLE Estoque (
    id_estoque INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR (150) NOT NULL,
    localizacao VARCHAR (200) NOT NULL
);

CREATE TABLE Produto_Estoque (
    id_produto INT,
    id_estoque INT,
    quantidade INT NOT NULL,
    estoque_minimo INT NOT NULL,

    PRIMARY KEY (id_produto, id_estoque),

    CONSTRAINT FK_id_produto
        FOREIGN KEY (id_produto)
        REFERENCES Produto(id_produto)
        ON DELETE CASCADE,
    
    CONSTRAINT FK_id_estoque
        FOREIGN KEY (id_estoque)
        REFERENCES Estoque(id_estoque)
        ON DELETE CASCADE,

    CONSTRAINT CHK_quantidade_produto
        CHECK (quantidade>=0),
    
    CONSTRAINT CHK_estoque_minimo
        CHECK (estoque_minimo>=0)
);

CREATE TABLE Pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_endereco INT NOT NULL,
    data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status_pedido VARCHAR (50) NOT NULL DEFAULT 'Pendente',
    valor_frete DECIMAL (10,2) NOT NULL DEFAULT 0,
    valor_total DECIMAL (10,2) NOT NULL,
    data_cancelamento DATETIME,

    CONSTRAINT FK_id_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES Cliente(id_cliente)
        ON DELETE RESTRICT,
        

    CONSTRAINT FK_id_endereco
        FOREIGN KEY (id_endereco)
        REFERENCES Endereco(id_endereco)
        ON DELETE RESTRICT,

    CONSTRAINT CHK_status_pedido
    CHECK (status_pedido IN (
        'Pendente',
        'Confirmado',
        'Concluido',
        'Cancelado'
    )),    
     
    CONSTRAINT CHK_valor_frete
        CHECK (valor_frete>=0),
    
    CONSTRAINT CHK_valor_total
        CHECK (valor_total >= valor_frete),

    CONSTRAINT CHK_data_cancelamento
        CHECK (data_cancelamento >= data_pedido)
);
