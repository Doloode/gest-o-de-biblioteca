-- VIEWS (VISÕES) PARA RELATÓRIOS

-- Visão: Livros disponíveis com informações completas
CREATE VIEW vw_livros_disponiveis AS
SELECT 
    l.id_livro,
    l.titulo,
    a.nome AS autor,
    c.nome AS categoria,
    e.nome AS editora,
    l.ano_publicacao,
    l.paginas,
    l.quantidade_estoque
FROM livros l
JOIN autores a ON l.id_autor = a.id_autor
JOIN categorias c ON l.id_categoria = c.id_categoria
JOIN editoras e ON l.id_editora = e.id_editora
WHERE l.disponivel = TRUE AND l.quantidade_estoque > 0;

-- Visão: Histórico completo de empréstimos
CREATE VIEW vw_historico_emprestimos AS
SELECT 
    e.id_emprestimo,
    u.nome AS usuario,
    l.titulo AS livro,
    e.data_emprestimo,
    e.data_devolucao_prevista,
    e.data_devolucao_real,
    e.status,
    e.multa
FROM emprestimos e
JOIN usuarios u ON e.id_usuario = u.id_usuario
JOIN livros l ON e.id_livro = l.id_livro;

-- Visão: Estatísticas por categoria
CREATE VIEW vw_estatisticas_categorias AS
SELECT 
    c.nome AS categoria,
    COUNT(l.id_livro) AS total_livros,
    SUM(l.quantidade_estoque) AS total_exemplares,
    COUNT(e.id_emprestimo) AS total_emprestimos
FROM categorias c
LEFT JOIN livros l ON c.id_categoria = l.id_categoria
LEFT JOIN emprestimos e ON l.id_livro = e.id_livro
GROUP BY c.id_categoria;

-- TRIGGERS (GATILHOS)

-- Trigger: Atualizar estoque ao realizar empréstimo
DELIMITER $$
CREATE TRIGGER tg_atualizar_estoque_emprestimo
AFTER INSERT ON emprestimos
FOR EACH ROW
BEGIN
    -- Diminuir estoque do livro
    UPDATE livros 
    SET quantidade_estoque = quantidade_estoque - 1
    WHERE id_livro = NEW.id_livro;
    
    -- Verificar se acabou o estoque
    IF (SELECT quantidade_estoque FROM livros WHERE id_livro = NEW.id_livro) = 0 THEN
        UPDATE livros SET disponivel = FALSE WHERE id_livro = NEW.id_livro;
    END IF;
    
    -- Calcular data de devolução prevista se não foi informada
    IF NEW.data_devolucao_prevista IS NULL THEN
        UPDATE emprestimos 
        SET data_devolucao_prevista = DATE_ADD(NEW.data_emprestimo, INTERVAL 14 DAY)
        WHERE id_emprestimo = NEW.id_emprestimo;
    END IF;
END$$
DELIMITER ;

-- Trigger: Atualizar estoque ao devolver livro
DELIMITER $$
CREATE TRIGGER tg_atualizar_estoque_devolucao
AFTER UPDATE ON emprestimos
FOR EACH ROW
BEGIN
    IF NEW.status = 'devolvido' AND OLD.status != 'devolvido' THEN
        -- Aumentar estoque do livro
        UPDATE livros 
        SET quantidade_estoque = quantidade_estoque + 1,
            disponivel = TRUE
        WHERE id_livro = NEW.id_livro;
        
        -- Registrar data de devolução real
        UPDATE emprestimos 
        SET data_devolucao_real = CURRENT_DATE
        WHERE id_emprestimo = NEW.id_emprestimo;
    END IF;
END$$
DELIMITER ;

-- Trigger: Verificar atrasos diariamente
DELIMITER $$
CREATE TRIGGER tg_verificar_atrasos
BEFORE UPDATE ON emprestimos
FOR EACH ROW
BEGIN
    IF NEW.status = 'ativo' AND NEW.data_devolucao_prevista < CURRENT_DATE THEN
        SET NEW.status = 'atrasado';
    END IF;
END$$
DELIMITER ;

-- PROCEDURES (PROCEDIMENTOS ARMAZENADOS)

-- Procedure: Realizar novo empréstimo
DELIMITER $$
CREATE PROCEDURE sp_realizar_emprestimo(
    IN p_id_livro INT,
    IN p_id_usuario INT,
    IN p_dias_prazo INT
)
BEGIN
    DECLARE v_disponivel BOOLEAN;
    DECLARE v_usuario_ativo BOOLEAN;
    
    -- Verificar se livro está disponível
    SELECT disponivel INTO v_disponivel 
    FROM livros WHERE id_livro = p_id_livro;
    
    -- Verificar se usuário está ativo
    SELECT COUNT(*) INTO v_usuario_ativo
    FROM usuarios 
    WHERE id_usuario = p_id_usuario AND status = 'ativo';
    
    IF v_disponivel AND v_usuario_ativo > 0 THEN
        INSERT INTO emprestimos (id_livro, id_usuario, data_devolucao_prevista)
        VALUES (p_id_livro, p_id_usuario, DATE_ADD(CURRENT_DATE, INTERVAL p_dias_prazo DAY));
        
        SELECT 'SUCESSO: Empréstimo realizado com sucesso!' AS mensagem;
    ELSEIF NOT v_disponivel THEN
        SELECT 'ERRO: Livro não disponível para empréstimo.' AS mensagem;
    ELSE
        SELECT 'ERRO: Usuário não está ativo no sistema.' AS mensagem;
    END IF;
END$$
DELIMITER ;

-- Procedure: Calcular e registrar multa
DELIMITER $$
CREATE PROCEDURE sp_calcular_multa(IN p_id_emprestimo INT)
BEGIN
    DECLARE v_dias_atraso INT;
    DECLARE v_valor_multa DECIMAL(10,2);
    DECLARE v_status VARCHAR(20);
    
    -- Verificar status e dias de atraso
    SELECT status, DATEDIFF(CURRENT_DATE, data_devolucao_prevista)
    INTO v_status, v_dias_atraso
    FROM emprestimos
    WHERE id_emprestimo = p_id_emprestimo;
    
    IF v_status = 'atrasado' AND v_dias_atraso > 0 THEN
        SET v_valor_multa = v_dias_atraso * 2.00; -- R$2,00 por dia de atraso
        
        -- Atualizar multa no empréstimo
        UPDATE emprestimos 
        SET multa = v_valor_multa
        WHERE id_emprestimo = p_id_emprestimo;
        
        -- Registrar na tabela de multas
        INSERT INTO multas (id_emprestimo, valor, status)
        VALUES (p_id_emprestimo, v_valor_multa, 'pendente');
        
        SELECT CONCAT('Multa calculada: R$ ', FORMAT(v_valor_multa, 2), 
                     ' (', v_dias_atraso, ' dias de atraso)') AS resultado;
    ELSE
        SELECT 'Empréstimo não está em atraso.' AS resultado;
    END IF;
END$$
DELIMITER ;

-- Procedure: Gerar relatório mensal
DELIMITER $$
CREATE PROCEDURE sp_relatorio_mensal(IN p_mes INT, IN p_ano INT)
BEGIN
    SELECT 
        'Relatório Mensal - Biblioteca' AS titulo,
        CONCAT(p_mes, '/', p_ano) AS periodo,
        COUNT(*) AS total_emprestimos,
        COUNT(DISTINCT id_usuario) AS usuarios_ativos,
        SUM(CASE WHEN status = 'atrasado' THEN 1 ELSE 0 END) AS emprestimos_atrasados,
        SUM(multa) AS total_multas_geradas,
        ROUND(AVG(DATEDIFF(data_devolucao_real, data_emprestimo)), 1) AS tempo_medio_emprestimo
    FROM emprestimos
    WHERE MONTH(data_emprestimo) = p_mes AND YEAR(data_emprestimo) = p_ano;
END$$
DELIMITER ;