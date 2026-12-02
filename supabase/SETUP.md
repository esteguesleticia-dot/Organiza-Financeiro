# Preparar o banco de dados e a autenticação

O projeto já está configurado para usar o projeto Supabase Organiza. A interface de cadastro/login foi conectada ao Supabase Auth.

## 1. Executar o banco de dados (obrigatório)
1. Acesse https://supabase.com/dashboard e abra o projeto conectado ao app.
2. No menu, abra **SQL Editor**.
3. Abra o arquivo [schema.sql](./schema.sql) deste repositório.
4. Copie o conteúdo completo, cole no SQL Editor e execute.
5. Confirme em **Table Editor** que as tabelas foram criadas.

O esquema inclui perfis, espaços individuais/familiares, membros e permissões, categorias, lançamentos, contas, metas, orçamentos, cartões, parcelas e notificações. As tabelas financeiras usam Row Level Security (RLS).

## 2. Autenticação por e-mail
1. No Supabase, abra **Authentication → Providers** e habilite **Email**.
2. Em **Authentication → URL Configuration**, configure a URL do site publicado como Site URL e adicione-a em Redirect URLs.
3. Para testar localmente, adicione também a URL local usada pelo servidor de desenvolvimento (por exemplo, http://localhost:5500/**).
4. Se a confirmação de e-mail estiver habilitada, o usuário deverá confirmar o endereço antes do primeiro login.

## 3. Configuração do frontend
O arquivo `supabase/config.js` já contém a Project URL e a chave publicável informadas para este projeto. Essa chave é apropriada para uso no navegador, desde que as políticas RLS estejam ativas.

Nunca coloque `service_role`/secret keys, senha do banco ou outros segredos em arquivos frontend ou no GitHub.

## 4. O que já está conectado
- Cliente Supabase carregado no navegador.
- Cadastro de usuário com nome, e-mail e senha.
- Login e encerramento de sessão.
- Criação automática do espaço individual ou familiar após autenticação, usando a função segura `create_household_with_owner`.
- Consulta de associação a um espaço existente.

## 5. O que ainda falta
A autenticação está integrada e os lançamentos, contas a pagar e metas são carregados e salvos nas tabelas do Supabase após o login. O navegador mantém uma cópia local de apoio. A atualização em tempo real entre sessões abertas e o convite/entrada de outros membros da família ainda serão implementados. Orçamentos, cartões, parcelas e notificações também ainda não estão sincronizados.

O SQL foi adicionado ao GitHub, mas precisa ser executado no painel do Supabase para ativar as tabelas, políticas e funções.
