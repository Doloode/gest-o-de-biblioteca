-- Tabela de Autores
CREATE TABLE autores (
    id_autor INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    nacionalidade VARCHAR(50),
    data_nascimento DATE,
    biografia TEXT
);

-- Tabela de Editoras
CREATE TABLE editoras (
    id_editora INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    cidade VARCHAR(50),
    ano_fundacao INT
);

-- Tabela de Categorias
CREATE TABLE categorias (
    id_categoria INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50) NOT NULL,
    descricao TEXT
);

-- Tabela de Livros
CREATE TABLE livros (
    id_livro INT PRIMARY KEY AUTO_INCREMENT,
    titulo VARCHAR(150) NOT NULL,
    isbn VARCHAR(20) UNIQUE,
    ano_publicacao INT,
    paginas INT,
    id_autor INT,
    id_editora INT,
    id_categoria INT,
    quantidade_estoque INT DEFAULT 1,
    disponivel BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (id_autor) REFERENCES autores(id_autor),
    FOREIGN KEY (id_editora) REFERENCES editoras(id_editora),
    FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
);

-- Tabela de Usuários
CREATE TABLE usuarios (
    id_usuario INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    telefone VARCHAR(20),
    endereco TEXT,
    data_cadastro DATE DEFAULT (CURRENT_DATE),
    status ENUM('ativo', 'inativo', 'suspenso') DEFAULT 'ativo'
);

-- Tabela de Empréstimos
CREATE TABLE emprestimos (
    id_emprestimo INT PRIMARY KEY AUTO_INCREMENT,
    id_livro INT,
    id_usuario INT,
    data_emprestimo DATE DEFAULT (CURRENT_DATE),
    data_devolucao_prevista DATE,
    data_devolucao_real DATE,
    status ENUM('ativo', 'devolvido', 'atrasado') DEFAULT 'ativo',
    multa DECIMAL(10,2) DEFAULT 0.00,
    FOREIGN KEY (id_livro) REFERENCES livros(id_livro),
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
);

-- Tabela de Multas
CREATE TABLE multas (
    id_multa INT PRIMARY KEY AUTO_INCREMENT,
    id_emprestimo INT,
    valor DECIMAL(10,2) NOT NULL,
    data_pagamento DATE,
    status ENUM('pendente', 'pago') DEFAULT 'pendente',
    FOREIGN KEY (id_emprestimo) REFERENCES emprestimos(id_emprestimo)
);