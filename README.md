# Organiza — Plataforma de organização financeira

Aplicação de organização financeira pessoal e familiar, em desenvolvimento.

## Primeira versão (MVP)
- Dashboard com saldo, entradas, saídas e contas pendentes.
- Cadastro e exclusão de lançamentos.
- Categorias e identificação de responsável.
- Contas a pagar, vencimentos e opção de marcar como paga.
- Metas financeiras com acompanhamento de progresso.
- Gráficos e relatórios por categoria.
- Exportação dos lançamentos em CSV.
- Assistente financeiro inicial com respostas programadas.
- Layout responsivo para computador e celular.

## Backend Supabase
O frontend já está conectado ao Supabase Auth para cadastro, login, sessão e criação do espaço individual/familiar. O esquema em `supabase/schema.sql` inclui:
- Perfis e autenticação via Supabase Auth.
- Espaços individuais e familiares, membros e papéis.
- Lançamentos, contas a pagar, categorias, metas e orçamentos.
- Cartões, parcelas e notificações.
- Row Level Security (RLS) para separar os dados de cada espaço.
- Função segura para criar um espaço e seu proprietário inicial.

Consulte [supabase/SETUP.md](supabase/SETUP.md) para configurar seu projeto.

## Como testar
Antes de abrir o app, execute `supabase/schema.sql` no SQL Editor do Supabase e configure as URLs de autenticação conforme `supabase/SETUP.md`. Depois, abra o site publicado ou sirva a pasta por um servidor local. O app apresentará a tela de cadastro/login.

## Limitações atuais
Os lançamentos, contas e metas ainda são salvos no armazenamento local do navegador (`localStorage`); a sincronização desses dados com o banco e os convites para outros membros da família ainda não foram concluídos. O assistente não está conectado a um modelo de IA. Open Finance, alertas automáticos e integração bancária também não estão ativos. Não insira credenciais bancárias ou dados sensíveis nesta demonstração.

## Segurança
Nunca publique uma chave Supabase `service_role`, senhas de banco ou segredos privados. No navegador, use somente a chave publicável/anon com RLS corretamente habilitado.

## Identidade visual
Verde esmeralda, azul petróleo, lilás, amarelo manteiga, coral e fundos claros; tipografia DM Sans/Manrope; layout responsivo.
