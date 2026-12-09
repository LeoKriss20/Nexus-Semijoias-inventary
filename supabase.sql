-- Ejecuta este SQL una sola vez en Supabase > SQL Editor.
-- Tabla privada: cada usuario autenticado solo puede ver y modificar sus propias joyas.
create extension if not exists pgcrypto;

create table if not exists public.jewelry_items (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  barcode text unique,
  reference text not null default '',
  description text not null,
  cost numeric(12,2) not null default 0,
  sale_price numeric(12,2),
  sold boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.jewelry_items enable row level security;

drop policy if exists "Only owner can read jewelry" on public.jewelry_items;
drop policy if exists "Only owner can insert jewelry" on public.jewelry_items;
drop policy if exists "Only owner can update jewelry" on public.jewelry_items;
drop policy if exists "Only owner can delete jewelry" on public.jewelry_items;

create policy "Only owner can read jewelry"
on public.jewelry_items for select to authenticated
using (owner_id = auth.uid());

create policy "Only owner can insert jewelry"
on public.jewelry_items for insert to authenticated
with check (owner_id = auth.uid());

create policy "Only owner can update jewelry"
on public.jewelry_items for update to authenticated
using (owner_id = auth.uid())
with check (owner_id = auth.uid());

create policy "Only owner can delete jewelry"
on public.jewelry_items for delete to authenticated
using (owner_id = auth.uid());

create index if not exists jewelry_items_owner_idx on public.jewelry_items(owner_id);
create index if not exists jewelry_items_barcode_idx on public.jewelry_items(barcode);

-- No habilites registro público. Usa solo tu usuario existente en Supabase.
