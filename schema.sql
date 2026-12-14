
-- SARA PRIVÉ: estrutura inicial do banco

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  nome text,
  is_admin boolean not null default false,
  created_at timestamptz default now()
);

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  package_code text not null,
  package_name text not null,
  price numeric(10,2) not null,
  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected')),
  created_at timestamptz default now()
);

create table public.payment_proofs (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  file_path text not null,
  created_at timestamptz default now()
);

create table public.contents (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  title text not null,
  file_path text not null,
  created_at timestamptz default now()
);

-- Ativar proteção das tabelas
alter table public.profiles enable row level security;
alter table public.orders enable row level security;
alter table public.payment_proofs enable row level security;
alter table public.contents enable row level security;

-- Perfil: cada cliente consulta apenas o próprio perfil
create policy "Cliente consulta próprio perfil"
on public.profiles for select
to authenticated
using (auth.uid() = id);

-- Pedidos: cliente cria e consulta os próprios pedidos
create policy "Cliente cria próprio pedido"
on public.orders for insert
to authenticated
with check (
  auth.uid() = user_id
  and status = 'pending'
);

create policy "Cliente consulta próprios pedidos"
on public.orders for select
to authenticated
using (
  auth.uid() = user_id
  or exists (
    select 1 from public.profiles
    where id = auth.uid() and is_admin = true
  )
);

-- Comprovantes: cliente envia e consulta os próprios
create policy "Cliente envia próprio comprovante"
on public.payment_proofs for insert
to authenticated
with check (auth.uid() = user_id);

create policy "Cliente consulta próprio comprovante"
on public.payment_proofs for select
to authenticated
using (
  auth.uid() = user_id
  or exists (
    select 1 from public.profiles
    where id = auth.uid() and is_admin = true
  )
);

-- Conteúdo: somente após pedido aprovado
create policy "Cliente acessa conteúdo aprovado"
on public.contents for select
to authenticated
using (
  exists (
    select 1 from public.orders
    where orders.id = contents.order_id
      and orders.user_id = auth.uid()
      and orders.status = 'approved'
  )
  or exists (
    select 1 from public.profiles
    where id = auth.uid() and is_admin = true
  )
);
