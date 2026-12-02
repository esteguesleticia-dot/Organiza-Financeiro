# Preparar o banco de dados e a autenticação

O projeto usa Supabase (PostgreSQL + Auth) como backend planejado.

## 1. Criar projeto
1. Acesse https://supabase.com/dashboard e crie um projeto.
2. Escolha uma senha forte para o banco e guarde-a em um gerenciador de senhas.
3. Aguarde a criação do banco.

## 2. Criar as tabelas e políticas
1. No painel do Supabase, abra **SQL Editor**.
2. Abra o arquivo `supabase/schema.sql deste repositório.
3. Copie o conteúdo completo, cole no SQL Editor e execute.
4. Confirme que as tabelas foram criadas em **Table Editor**.

O esquema inclui perfis, espaços individuais/familiares, membros e permissões, categorias, lançamentos, contas, metas, orçamentos, cartões, parcelas e notificações. As tabelas financeiras usam Row Level Security (RLS) para limitar o acesso aos membros do espaço.

## 3. Configurar a chave pública
1. No Supabase, abra **Project Settings → API** (ou **Data API**, conforme a versão do painel).
2. Copie a Project URL e a chave publicável/anon.
3. Copie `supabase/config.example.js` para `supabase/config.js`.
4. Preencha `url` e `anonKey` com os valores do seu projeto.

A chave publicável/anon não substitui as políticas RLS. Nunca exponha a chave `service_role`, senhas do banco ou segredos privados em arquivos do navegador ou no GitHub.

## 4. Ativar autenticação
No painel **Authentication → Providers**, habilite Email. Para testes, configure também as URLs autorizadas do site em **Authentication → URL Configuration**. Em produção, use um domínio HTTPS próprio.

## 5. Próxima integração
Depois que o projeto Supabase estiver criado, a aplicação poderá ser conectada à autenticação, à criação do espaço financeiro e à leitura/gravação dos registros. O SQL já inclui a função segura `create_household_with_owner`, que cria o espaço e vincula o primeiro usuário como proprietário.

## Observações
- O arquivo `config.js` não deve conter service role key.
- Não use dados bancários reais durante testes.
- O esquema SQL é a fundação do backend; a interface atual ainda usa armazenamento local até a integração de autenticação e sincronização ser concluída.
