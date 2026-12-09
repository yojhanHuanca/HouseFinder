-- HouseFinder: origen de verdad cloud para CRUD de publicaciones inmobiliarias.
-- SQLite conserva caché y datos auxiliares propios del dispositivo.

create table if not exists public.properties (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid()
    references auth.users(id) on delete cascade,
  local_id integer not null,
  local_owner_id integer not null,
  title text not null,
  description text not null,
  property_type text not null
    check (property_type in ('Departamento', 'Casa', 'Terreno', 'Local comercial')),
  operation text not null check (operation in ('Venta', 'Alquiler')),
  price numeric(14, 2) not null check (price >= 0),
  currency text not null default 'PEN',
  department text not null default 'Lima',
  province text not null default 'Lima',
  district text not null,
  address text not null,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  bedrooms integer not null default 0 check (bedrooms >= 0),
  bathrooms integer not null default 0 check (bathrooms >= 0),
  parking integer not null default 0 check (parking >= 0),
  built_area numeric(10, 2) not null default 0 check (built_area >= 0),
  total_area numeric(10, 2) not null default 0 check (total_area >= 0),
  age_years integer not null default 0 check (age_years >= 0),
  publication_status text not null default 'pending'
    check (publication_status in ('draft', 'pending', 'published', 'rejected', 'hidden')),
  commercial_status text not null default 'available'
    check (commercial_status in ('available', 'reserved', 'sold', 'rented')),
  is_demo boolean not null default false,
  image_url text,
  rejection_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (owner_id, local_owner_id, local_id)
);

create index if not exists properties_public_browse_idx
  on public.properties (publication_status, commercial_status, created_at desc);

alter table public.properties enable row level security;

grant select on public.properties to anon, authenticated;
grant insert, update, delete on public.properties to authenticated;

drop policy if exists "Public can browse available listings" on public.properties;
create policy "Public can browse available listings"
  on public.properties for select
  to anon, authenticated
  using (publication_status = 'published' and commercial_status = 'available');

drop policy if exists "Owners can read their listings" on public.properties;
create policy "Owners can read their listings"
  on public.properties for select
  to authenticated
  using (owner_id = (select auth.uid()));

drop policy if exists "Owners can create their listings" on public.properties;
create policy "Owners can create their listings"
  on public.properties for insert
  to authenticated
  with check (owner_id = (select auth.uid()));

drop policy if exists "Owners can edit their listings" on public.properties;
create policy "Owners can edit their listings"
  on public.properties for update
  to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));

drop policy if exists "Owners can delete their listings" on public.properties;
create policy "Owners can delete their listings"
  on public.properties for delete
  to authenticated
  using (owner_id = (select auth.uid()));
