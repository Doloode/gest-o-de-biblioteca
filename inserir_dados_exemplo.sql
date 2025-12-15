-- Inserir dados de exemplo na biblioteca

-- Autores
INSERT INTO autores (nome, nacionalidade, data_nascimento) VALUES
('Machado de Assis', 'Brasileira', '1839-06-21'),
('Clarice Lispector', 'Brasileira', '1920-12-10'),
('George Orwell', 'Britânica', '1903-06-25'),
('J.K. Rowling', 'Britânica', '1965-07-31'),
('J.R.R. Tolkien', 'Britânica', '1892-01-03');

-- Editoras
INSERT INTO editoras (nome, cidade, ano_fundacao) VALUES
('Companhia das Letras', 'São Paulo', 1986),
('Editora 34', 'São Paulo', 1992),
('Penguin Companhia', 'Rio de Janeiro', 2013),
('Rocco', 'Rio de Janeiro', 1975);

-- Categorias
INSERT INTO categorias (nome, descricao) VALUES
('Romance', 'Obras de ficção narrativa'),
('Ficção Científica', 'Ficção baseada em ciência e tecnologia'),
('Fantasia', 'Obras com elementos mágicos e sobrenaturais'),
('Não-Ficção', 'Obras baseadas em fatos reais'),
('Poesia', 'Obras em formato poético');

-- Livros
INSERT INTO livros (titulo, isbn, ano_publicacao, paginas, id_autor, id_editora, id_categoria, quantidade_estoque) VALUES
('Dom Casmurro', '978-8535902771', 1899, 256, 1, 1, 1, 5),
('1984', '978-8535902772', 1949, 328, 3, 3, 2, 3),
('Harry Potter e a Pedra Filosofal', '978-8535902773', 1997, 264, 4, 4, 3, 8),
('O Senhor dos Anéis', '978-8535902774', 1954, 1216, 5, 3, 3, 4),
('A Hora da Estrela', '978-8535902775', 1977, 96, 2, 2, 1, 2);

-- Usuários
INSERT INTO usuarios (nome, email, telefone, endereco) VALUES
('João Silva', 'joao@email.com', '(11) 99999-8888', 'Rua A, 123 - São Paulo'),
('Maria Santos', 'maria@email.com', '(21) 98888-7777', 'Av. B, 456 - Rio de Janeiro'),
('Carlos Oliveira', 'carlos@email.com', '(31) 97777-6666', 'Rua C, 789 - Belo Horizonte');

-- Empréstimos
INSERT INTO emprestimos (id_livro, id_usuario, data_emprestimo, data_devolucao_prevista, status) VALUES
(1, 1, '2024-02-10', '2024-02-24', 'devolvido'),
(2, 2, '2024-02-15', '2024-02-29', 'ativo'),
(3, 3, '2024-02-01', '2024-02-15', 'atrasado');