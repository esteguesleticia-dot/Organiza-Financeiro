-- Organiza | Compartilhamento familiar
-- Migração aditiva: não remove nem altera os dados financeiros existentes.
-- Execute uma única vez no Supabase SQL Editor.

create table if not exists public.household_invites (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  invite_code text not null unique,
  created_by uuid not null references auth.users(id) on delete cascade,
  expires_at timestamptz not null,
  used_by uuid references auth.users(id) on delete set null,
  used_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists idx_household_invites_household
  on public.household_invites(household_id, created_at desc);

alter table public.household_invites enable row level security;
revoke all on public.household_invites from anon, authenticated;

create or replace function public.create_household_invite(target_household uuid)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  new_code text;
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  if not public.has_household_role(target_household, array['owner','admin']) then
    raise exception 'Only an owner or admin can create an invitation';
  end if;

  if not exists (
    select 1 from public.households
    where id = target_household and household_type = 'family'
  ) then
    raise exception 'Invitations are available only for family spaces';
  end if;

  new_code := upper(substr(encode(gen_random_bytes(8), 'hex'), 1, 8));

  insert into public.household_invites
    (household_id, invite_code, created_by, expires_at)
  values
    (target_household, new_code, auth.uid(), now() + interval '7 days');

  return new_code;
end;
$$;

create or replace function public.accept_household_invite(invite_code_input text)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  invitation public.household_invites%rowtype;
  member_name text;
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  select * into invitation
  from public.household_invites
  where invite_code = upper(trim(invite_code_input))
    and used_at is null
    and expires_at > now()
  for update;

  if not found then
    raise exception 'Invalid, expired or already used invitation code';
  end if;

  select full_name into member_name
  from public.profiles
  where id = auth.uid();

  insert into public.household_members (household_id, user_id, role, display_name)
  values (invitation.household_id, auth.uid(), 'member', member_name)
  on conflict (household_id, user_id) do nothing;

  update public.household_invites
  set used_by = auth.uid(), used_at = now()
  where id = invitation.id;

  return invitation.household_id;
end;
$$;

revoke all on function public.create_household_invite(uuid) from public;
revoke all on function public.accept_household_invite(text) from public;
grant execute on function public.create_household_invite(uuid) to authenticated;
grant execute on function public.accept_household_invite(text) to authenticated;
