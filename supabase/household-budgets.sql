-- Organiza | Orçamentos mensais compartilhados
-- Cria uma tabela própria para os limites por categoria, sem alterar a tabela
-- "budgets" que possa existir no projeto.
-- Execute uma única vez no SQL Editor do Supabase.

create table if not exists public.household_budgets (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  category text not null,
  amount numeric(12,2) not null check (amount > 0),
  month_ref date not null,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint household_budgets_month_start check (extract(day from month_ref) = 1),
  constraint household_budgets_unique_category_month unique (household_id, category, month_ref)
);

create index if not exists household_budgets_household_month_idx
  on public.household_budgets(household_id, month_ref);

alter table public.household_budgets enable row level security;

drop policy if exists household_budgets_select_member on public.household_budgets;
create policy household_budgets_select_member
  on public.household_budgets for select to authenticated
  using (public.is_household_member(household_id));

drop policy if exists household_budgets_insert_member on public.household_budgets;
create policy household_budgets_insert_member
  on public.household_budgets for insert to authenticated
  with check (
    public.is_household_member(household_id)
    and (created_by is null or created_by = auth.uid())
  );

drop policy if exists household_budgets_update_member on public.household_budgets;
create policy household_budgets_update_member
  on public.household_budgets for update to authenticated
  using (public.is_household_member(household_id))
  with check (public.is_household_member(household_id));

drop policy if exists household_budgets_delete_member on public.household_budgets;
create policy household_budgets_delete_member
  on public.household_budgets for delete to authenticated
  using (public.is_household_member(household_id));

grant select, insert, update, delete on public.household_budgets to authenticated;

-- Habilita eventos em tempo real para os membros do mesmo espaço.
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (
       select 1 from pg_publication_tables
       where pubname = 'supabase_realtime'
         and schemaname = 'public'
         and tablename = 'household_budgets'
     ) then
    alter publication supabase_realtime add table public.household_budgets;
  end if;
end $$;
