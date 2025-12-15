# 📚 Sistema de Gestão de Biblioteca - MySQL

## 📋 Sobre o Projeto
Sistema completo de gestão de biblioteca desenvolvido em MySQL, com modelagem de banco de dados, consultas analíticas, triggers, procedures e views. Projeto focado em demonstrar habilidades em SQL e administração de bancos de dados.

## 🛠️ Tecnologias Utilizadas
- MySQL 8.0+
- XAMPP (Apache + MySQL + phpMyAdmin)
- SQL Puro (DDL, DML, DQL, DCL)

## 🗃️ Estrutura do Banco de Dados
### Diagrama Entidade-Relacionamento (DER)
![Diagrama ER](documentacao/diagrama_ER.png)

### Principais Tabelas
- **autores** - Cadastro de autores
- **livros** - Cadastro de livros com controle de estoque
- **usuarios** - Membros da biblioteca
- **emprestimos** - Registro de empréstimos e devoluções
- **editoras** - Editoras dos livros
- **categorias** - Categorias literárias

## 📊 Funcionalidades Implementadas
- ✅ Cadastro completo de livros, autores, usuários
- ✅ Controle de empréstimos e devoluções
- ✅ Cálculo automático de multas por atraso
- ✅ Views para relatórios analíticos
- ✅ Triggers para manter consistência dos dados
- ✅ Stored Procedures para operações complexas

## 🔍 Consultas Analíticas Incluídas
1. **Livros disponíveis** - Filtra livros com estoque positivo
2. **Empréstimos ativos** - Lista empréstimos em andamento
3. **Top autores** - Ranking de autores mais emprestados
4. **Atrasados** - Usuários com devolução pendente
5. **Relatório mensal** - Estatísticas por mês
6. **Livros pouco circulados** - Identifica livros nunca emprestados
7. **Usuários frequentes** - Ranking dos usuários mais ativos

## 🚀 Como Executar o Projeto
### Pré-requisitos
1. Instale o [XAMPP](https://www.apachefriends.org/)
2. Inicie os serviços Apache e MySQL

### Passo a Passo
1. Acesse o phpMyAdmin: `http://localhost/phpmyadmin`
2. Importe os arquivos na ordem numérica:
   - `banco-de-dados/criar_banco.sql`
   - `banco-de-dados/criar_tabelas.sql`
   - `banco-de-dados/0inserir_dados_exemplo.sql`
   - `banco-de-dados/consultas_analiticas.sql`
   - `banco-de-dados/views_triggers_procedures.sql`

### Testando as Funcionalidades
```sql
-- Testar Procedure de Empréstimo
CALL sp_realizar_emprestimo(4, 1, 14);

-- Testar Procedure de Multa
CALL sp_calcular_multa(3);

-- Consultar Views
SELECT * FROM vw_livros_disponiveis;
SELECT * FROM vw_historico_emprestimos;

-- Gerar Relatório
CALL sp_relatorio_mensal(2, 2024);