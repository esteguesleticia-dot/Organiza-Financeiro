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

## Backend em preparação
Foi adicionado um esquema Supabase em `supabase/schema.sql`, incluindo:
- Perfis e autenticação via Supabase Auth.
- Espaços individuais e familiares, membros e papéis.
- Lançamentos, contas a pagar, categorias, metas e orçamentos.
- Cartões, parcelas e notificações.
- Row Level Security (RLS) para separar os dados de cada espaço.
- Função segura para criar um espaço e seu proprietário inicial.

Consulte [supabase/SETUP.md](supabase/SETUP.md) para configurar seu projeto.

## Como testar a interface atual
Abra `index.html` em um navegador moderno. Esta versão ainda salva os dados no armazenamento local do navegador (`localStorage`).

## Limitações atuais
O modo família ainda não sincroniza dados entre usuários/dispositivos. O assistente não está conectado a um modelo de IA. Autenticação, sincronização na nuvem, Open Finance, alertas automáticos e integração bancária ainda não estão ativos. Não insira credenciais bancárias ou dados sensíveis nesta demonstração.

## Segurança
Nunca publique uma chave Supabase `service_role`, senhas de banco ou segredos privados. No navegador, use somente a chave publicável/anon com RLS corretamente habilitado.

## Identidade visual
Verde esmeralda, azul petróleo, lilás, amarelo manteiga, coral e fundos claros; tipografia DM Sans/Manrope; layout responsivo.
