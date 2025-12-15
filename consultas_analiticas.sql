-- CONSULTAS ANALÍTICAS DA BIBLIOTECA

-- 1. Listar todos os livros disponíveis para empréstimo
SELECT 
    l.titulo AS "Título",
    a.nome AS "Autor",
    c.nome AS "Categoria",
    e.nome AS "Editora",
    l.quantidade_estoque AS "Exemplares Disponíveis"
FROM livros l
JOIN autores a ON l.id_autor = a.id_autor
JOIN categorias c ON l.id_categoria = c.id_categoria
JOIN editoras e ON l.id_editora = e.id_editora
WHERE l.disponivel = TRUE
ORDER BY l.titulo;

-- 2. Empréstimos ativos com informações detalhadas
SELECT 
    u.nome AS "Usuário",
    l.titulo AS "Livro Emprestado",
    e.data_emprestimo AS "Data do Empréstimo",
    e.data_devolucao_prevista AS "Data Prevista para Devolução",
    DATEDIFF(CURRENT_DATE, e.data_devolucao_prevista) AS "Dias de Atraso"
FROM emprestimos e
JOIN usuarios u ON e.id_usuario = u.id_usuario
JOIN livros l ON e.id_livro = l.id_livro
WHERE e.status = 'ativo';

-- 3. Top 5 autores mais populares (baseado em empréstimos)
SELECT 
    a.nome AS "Autor",
    COUNT(e.id_emprestimo) AS "Total de Empréstimos"
FROM autores a
JOIN livros l ON a.id_autor = l.id_autor
JOIN emprestimos e ON l.id_livro = e.id_livro
GROUP BY a.id_autor
ORDER BY COUNT(e.id_emprestimo) DESC
LIMIT 5;

-- 4. Usuários com empréstimos em atraso
SELECT 
    u.nome AS "Usuário",
    u.email AS "E-mail",
    l.titulo AS "Livro em Atraso",
    e.data_devolucao_prevista AS "Data Limite",
    DATEDIFF(CURRENT_DATE, e.data_devolucao_prevista) AS "Dias de Atraso",
    CONCAT('R$ ', (DATEDIFF(CURRENT_DATE, e.data_devolucao_prevista) * 2.00)) AS "Multa Calculada"
FROM emprestimos e
JOIN usuarios u ON e.id_usuario = u.id_usuario
JOIN livros l ON e.id_livro = l.id_livro
WHERE e.status = 'atrasado'
ORDER BY e.data_devolucao_prevista;

-- 5. Relatório mensal de atividades
SELECT 
    MONTH(data_emprestimo) AS "Mês",
    YEAR(data_emprestimo) AS "Ano",
    COUNT(*) AS "Total de Empréstimos",
    COUNT(DISTINCT id_usuario) AS "Usuários Únicos",
    COUNT(CASE WHEN status = 'atrasado' THEN 1 END) AS "Empréstimos em Atraso",
    ROUND(AVG(DATEDIFF(data_devolucao_real, data_emprestimo)), 1) AS "Duração Média (dias)"
FROM emprestimos
WHERE YEAR(data_emprestimo) = YEAR(CURRENT_DATE)
GROUP BY YEAR(data_emprestimo), MONTH(data_emprestimo)
ORDER BY YEAR(data_emprestimo) DESC, MONTH(data_emprestimo) DESC;

-- 6. Livros nunca emprestados (baixa circulação)
SELECT 
    l.titulo AS "Título",
    a.nome AS "Autor",
    l.ano_publicacao AS "Ano de Publicação",
    l.quantidade_estoque AS "Exemplares em Estoque"
FROM livros l
JOIN autores a ON l.id_autor = a.id_autor
WHERE l.id_livro NOT IN (SELECT DISTINCT id_livro FROM emprestimos)
ORDER BY l.titulo;

-- 7. Ranking de usuários mais frequentes
SELECT 
    u.nome AS "Usuário",
    u.email AS "E-mail",
    u.data_cadastro AS "Data de Cadastro",
    COUNT(e.id_emprestimo) AS "Total de Empréstimos"
FROM usuarios u
LEFT JOIN emprestimos e ON u.id_usuario = e.id_usuario
GROUP BY u.id_usuario
ORDER BY COUNT(e.id_emprestimo) DESC;