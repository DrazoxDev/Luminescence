-- Run this once in the Supabase SQL Editor.
-- Collection stores one row per user/card pair; quantity counts duplicate pulls.

alter table public."Collection"
  add column if not exists user_id uuid
  references auth.users (id) on delete cascade;

-- Keep existing rows linked through Player.collection_id when possible.
update public."Collection" as collection
set user_id = player.id
from public."Player" as player
where player.collection_id = collection.id
  and collection.user_id is null;

update public."Collection"
set quantity = 1
where quantity is null;

alter table public."Collection"
  alter column id set default gen_random_uuid(),
  alter column created_at set default now(),
  alter column quantity set default 1,
  alter column quantity type integer using quantity::integer,
  alter column quantity set not null;

create unique index if not exists collection_user_card_unique_idx
  on public."Collection" (user_id, id_card)
  where user_id is not null;

alter table public."Collection" enable row level security;

-- Replace previous policies so an older permissive rule cannot expose collections.
do $$
declare
  existing_policy record;
begin
  for existing_policy in
    select policyname
    from pg_catalog.pg_policies
    where schemaname = 'public'
      and tablename = 'Collection'
  loop
    execute format(
      'drop policy %I on public."Collection"',
      existing_policy.policyname
    );
  end loop;
end
$$;

revoke all on table public."Collection" from anon;
grant select, insert, update on table public."Collection" to authenticated;

create policy collection_select_own
  on public."Collection"
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy collection_insert_own
  on public."Collection"
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy collection_update_own
  on public."Collection"
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create or replace function public.add_cards_to_collection(
  card_quantities jsonb
)
returns void
language plpgsql
security invoker
set search_path = ''
as $function$
declare
  current_user_id uuid := auth.uid();
  card_entry record;
  card_id_value bigint;
  quantity_value integer;
begin
  if current_user_id is null then
    raise exception 'Une session utilisateur est nécessaire pour ajouter des cartes.';
  end if;

  if card_quantities is null
    or pg_catalog.jsonb_typeof(card_quantities) <> 'object' then
    raise exception 'Les quantités doivent être transmises sous forme d’objet JSON.';
  end if;

  for card_entry in
    select key, value
    from pg_catalog.jsonb_each(card_quantities)
  loop
    card_id_value := card_entry.key::bigint;
    quantity_value := card_entry.value::text::integer;

    if quantity_value < 1 then
      raise exception 'La quantité doit être supérieure à zéro.';
    end if;

    insert into public."Collection" as current_collection
      (user_id, id_card, quantity)
    values
      (current_user_id, card_id_value, quantity_value)
    on conflict (user_id, id_card) where (user_id is not null)
    do update
      set quantity = current_collection.quantity + excluded.quantity;
  end loop;
end;
$function$;

revoke all on function public.add_cards_to_collection(jsonb) from public, anon;
grant execute on function public.add_cards_to_collection(jsonb) to authenticated;
