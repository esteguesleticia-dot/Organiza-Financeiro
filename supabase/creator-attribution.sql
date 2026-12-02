-- Organiza: registra quem criou cada conta e meta do espaço.
-- Execute uma única vez no SQL Editor do Supabase.

alter table public.bills
  add column if not exists created_by uuid references auth.users(id) on delete set null;

alter table public.goals
  add column if not exists created_by uuid references auth.users(id) on delete set null;

create index if not exists bills_created_by_idx on public.bills(created_by);
create index if not exists goals_created_by_idx on public.goals(created_by);
