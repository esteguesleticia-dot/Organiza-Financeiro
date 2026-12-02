-- Organiza | Supabase schema
-- Execute este arquivo no SQL Editor do projeto Supabase.
-- Todas as tabelas financeiras pertencem a um espaço (household).
-- Row Level Security impede que um usuário leia dados de espaços aos quais não pertence.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.households (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  owner_id uuid not null references auth.users(id) on delete restrict,
  household_type text not null default 'family' check (household_type in ('individual','family')),
  currency char(3) not null default 'BRL',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.household_members (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('owner','admin','member','viewer')),
  display_name text,
  joined_at timestamptz not null default now(),
  unique (household_id, user_id)
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  name text not null,
  kind text not null check (kind in ('income','expense','both')),
  color text not null default '#239B75',
  icon text not null default 'circle',
  is_default boolean not null default false,
  created_at timestamptz not null default now(),
  unique (household_id, name, kind)
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  created_by uuid not null default auth.uid() references auth.users(id),
  responsible_user_id uuid references auth.users(id) on delete set null,
  category_id uuid references public.categories(id) on delete set null,
  transaction_type text not null check (transaction_type in ('income','expense','transfer')),
  description text not null check (char_length(trim(description)) between 1 and 180),
  amount numeric(14,2) not null check (amount > 0),
  transaction_date date not null,
  payment_method text,
  notes text,
  is_recurring boolean not null default false,
  recurrence_rule text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.bills (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  created_by uuid not null default auth.uid() references auth.users(id),
  responsible_user_id uuid references auth.users(id) on delete set null,
  category_id uuid references public.categories(id) on delete set null,
  description text not null check (char_length(trim(description)) between 1 and 180),
  amount numeric(14,2) not null check (amount > 0),
  due_date date not null,
  status text not null default 'pending' check (status in ('pending','paid','cancelled')),
  paid_at timestamptz,
  recurrence_rule text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.goals (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  created_by uuid not null default auth.uid() references auth.users(id),
  title text not null,
  target_amount numeric(14,2) not null check (target_amount > 0),
  saved_amount numeric(14,2) not null default 0 check (saved_amount >= 0),
  target_date date,
  color text not null default '#239B75',
  status text not null default 'active' check (status in ('active','completed','paused')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.budgets (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  category_id uuid references public.categories(id) on delete cascade,
  name text not null,
  amount_limit numeric(14,2) not null check (amount_limit > 0),
  period text not null default 'monthly' check (period in ('weekly','monthly','yearly')),
  starts_on date not null default current_date,
  ends_on date,
  created_at timestamptz not null default now()
);

create table if not exists public.financial_cards (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  owner_user_id uuid references auth.users(id) on delete set null,
  name text not null,
  brand text,
  last_four char(4),
  credit_limit numeric(14,2) not null default 0 check (credit_limit >= 0),
  closing_day smallint check (closing_day between 1 and 31),
  due_day smallint check (due_day between 1 and 31),
  created_at timestamptz not null default now()
);

create table if not exists public.installments (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  card_id uuid references public.financial_cards(id) on delete set null,
  description text not null,
  total_amount numeric(14,2) not null check (total_amount > 0),
  installment_amount numeric(14,2) not null check (installment_amount > 0),
  installment_count smallint not null check (installment_count > 0),
  first_due_date date not null,
  created_at timestamptz not null default now()
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  title text not null,
  message text not null,
  notification_type text not null default 'info' check (notification_type in ('info','warning','success')),
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists idx_members_user on public.household_members(user_id);
create index if not exists idx_transactions_household_date on public.transactions(household_id, transaction_date desc);
create index if not exists idx_transactions_category on public.transactions(category_id);
create index if not exists idx_bills_household_due on public.bills(household_id, due_date);
create index if not exists idx_goals_household on public.goals(household_id);
create index if not exists idx_notifications_user on public.notifications(user_id, created_at desc);

create or replace function public.is_household_member(target_household uuid)
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.household_members hm
    where hm.household_id = target_household and hm.user_id = auth.uid()
  );
$$;

create or replace function public.has_household_role(target_household uuid, allowed_roles text[])
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.household_members hm
    where hm.household_id = target_household
      and hm.user_id = auth.uid()
      and hm.role = any(allowed_roles)
  );
$$;

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.set_updated_at()
returns trigger language plpgsql
as $$ begin new.updated_at = now(); return new; end; $$;

do $$
declare t text;
begin
  foreach t in array array['profiles','households','transactions','bills','goals'] loop
    execute format('drop trigger if exists set_updated_at on public.%I', t);
    execute format('create trigger set_updated_at before update on public.%I for each row execute procedure public.set_updated_at()', t);
  end loop;
end $$;

alter table public.profiles enable row level security;
alter table public.households enable row level security;
alter table public.household_members enable row level security;
alter table public.categories enable row level security;
alter table public.transactions enable row level security;
alter table public.bills enable row level security;
alter table public.goals enable row level security;
alter table public.budgets enable row level security;
alter table public.financial_cards enable row level security;
alter table public.installments enable row level security;
alter table public.notifications enable row level security;

create policy "profiles_select_self_or_household" on public.profiles
for select to authenticated using (
  id = auth.uid() or exists (
    select 1 from public.household_members mine
    join public.household_members theirs on theirs.household_id = mine.household_id
    where mine.user_id = auth.uid() and theirs.user_id = profiles.id
  )
);
create policy "profiles_update_self" on public.profiles
for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

create policy "households_select_members" on public.households
for select to authenticated using (public.is_household_member(id));
create policy "households_insert_owner" on public.households
for insert to authenticated with check (owner_id = auth.uid());
create policy "households_update_admins" on public.households
for update to authenticated using (public.has_household_role(id, array['owner','admin'])) with check (public.has_household_role(id, array['owner','admin']));
create policy "households_delete_owner" on public.households
for delete to authenticated using (owner_id = auth.uid());

create policy "members_select_household" on public.household_members
for select to authenticated using (public.is_household_member(household_id));
create policy "members_insert_admin" on public.household_members
for insert to authenticated with check (public.has_household_role(household_id, array['owner','admin']));
create policy "members_update_admin" on public.household_members
for update to authenticated using (public.has_household_role(household_id, array['owner','admin'])) with check (public.has_household_role(household_id, array['owner','admin']));
create policy "members_delete_admin" on public.household_members
for delete to authenticated using (public.has_household_role(household_id, array['owner','admin']));

create policy "categories_select_members" on public.categories for select to authenticated using (public.is_household_member(household_id));
create policy "categories_insert_editors" on public.categories for insert to authenticated with check (public.has_household_role(household_id, array['owner','admin','member']));
create policy "categories_update_editors" on public.categories for update to authenticated using (public.has_household_role(household_id, array['owner','admin','member'])) with check (public.has_household_role(household_id, array['owner','admin','member']));
create policy "categories_delete_admin" on public.categories for delete to authenticated using (public.has_household_role(household_id, array['owner','admin']));

create policy "transactions_select_members" on public.transactions for select to authenticated using (public.is_household_member(household_id));
create policy "transactions_insert_editors" on public.transactions for insert to authenticated with check (public.has_household_role(household_id, array['owner','admin','member']));
create policy "transactions_update_editors" on public.transactions for update to authenticated using (public.has_household_role(household_id, array['owner','admin','member'])) with check (public.has_household_role(household_id, array['owner','admin','member']));
create policy "transactions_delete_editors" on public.transactions for delete to authenticated using (public.has_household_role(household_id, array['owner','admin','member']));

create policy "bills_select_members" on public.bills for select to authenticated using (public.is_household_member(household_id));
create policy "bills_insert_editors" on public.bills for insert to authenticated with check (public.has_household_role(household_id, array['owner','admin','member']));
create policy "bills_update_editors" on public.bills for update to authenticated using (public.has_household_role(household_id, array['owner','admin','member'])) with check (public.has_household_role(household_id, array['owner','admin','member']));
create policy "bills_delete_editors" on public.bills for delete to authenticated using (public.has_household_role(household_id, array['owner','admin','member']));

create policy "goals_select_members" on public.goals for select to authenticated using (public.is_household_member(household_id));
create policy "goals_insert_editors" on public.goals for insert to authenticated with check (public.has_household_role(household_id, array['owner','admin','member']));
create policy "goals_update_editors" on public.goals for update to authenticated using (public.has_household_role(household_id, array['owner','admin','member'])) with check (public.has_household_role(household_id, array['owner','admin','member']));
create policy "goals_delete_editors" on public.goals for delete to authenticated using (public.has_household_role(household_id, array['owner','admin','member']));

create policy "budgets_select_members" on public.budgets for select to authenticated using (public.is_household_member(household_id));
create policy "budgets_insert_admin" on public.budgets for insert to authenticated with check (public.has_household_role(household_id, array['owner','admin']));
create policy "budgets_update_admin" on public.budgets for update to authenticated using (public.has_household_role(household_id, array['owner','admin'])) with check (public.has_household_role(household_id, array['owner','admin']));
create policy "budgets_delete_admin" on public.budgets for delete to authenticated using (public.has_household_role(household_id, array['owner','admin']));

create policy "cards_select_members" on public.financial_cards for select to authenticated using (public.is_household_member(household_id));
create policy "cards_insert_editors" on public.financial_cards for insert to authenticated with check (public.has_household_role(household_id, array['owner','admin','member']));
create policy "cards_update_editors" on public.financial_cards for update to authenticated using (public.has_household_role(household_id, array['owner','admin','member'])) with check (public.has_household_role(household_id, array['owner','admin','member']));
create policy "cards_delete_admin" on public.financial_cards for delete to authenticated using (public.has_household_role(household_id, array['owner','admin']));

create policy "installments_select_members" on public.installments for select to authenticated using (public.is_household_member(household_id));
create policy "installments_insert_editors" on public.installments for insert to authenticated with check (public.has_household_role(household_id, array['owner','admin','member']));
create policy "installments_update_editors" on public.installments for update to authenticated using (public.has_household_role(household_id, array['owner','admin','member'])) with check (public.has_household_role(household_id, array['owner','admin','member']));
create policy "installments_delete_editors" on public.installments for delete to authenticated using (public.has_household_role(household_id, array['owner','admin','member']));

create policy "notifications_select_own" on public.notifications for select to authenticated using (user_id = auth.uid() and public.is_household_member(household_id));
create policy "notifications_update_own" on public.notifications for update to authenticated using (user_id = auth.uid() and public.is_household_member(household_id)) with check (user_id = auth.uid() and public.is_household_member(household_id));


-- Cria o espaço e vincula o primeiro usuário como proprietário em uma única operação.
-- Necessário porque um usuário ainda não é membro do espaço no momento da criação.
create or replace function public.create_household_with_owner(household_name text, household_kind text default 'individual')
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare new_household_id uuid;
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;
  if household_kind not in ('individual','family') then
    raise exception 'Invalid household type';
  end if;
  insert into public.households (name, owner_id, household_type)
  values (trim(household_name), auth.uid(), household_kind)
  returning id into new_household_id;
  insert into public.household_members (household_id, user_id, role)
  values (new_household_id, auth.uid(), 'owner');
  return new_household_id;
end;
$$;

revoke all on function public.create_household_with_owner(text,text) from public;
grant execute on function public.create_household_with_owner(text,text) to authenticated;
