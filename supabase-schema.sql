-- Execute este script no SQL Editor do seu projeto Supabase
-- Ele cria as tabelas do Rumo e libera o acesso direto (sem login) via anon key.

create table if not exists finances (
  id text primary key,
  type text not null check (type in ('r', 'd')),
  description text not null,
  val numeric(12, 2) not null,
  date text,
  done boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists goals (
  id text primary key,
  title text not null,
  due text,
  created_at timestamptz not null default now()
);

create table if not exists micros (
  id text primary key,
  goal_id text not null references goals(id) on delete cascade,
  title text not null,
  created_at timestamptz not null default now()
);

create table if not exists tasks (
  id text primary key,
  micro_id text not null references micros(id) on delete cascade,
  text text not null,
  done boolean not null default false,
  created_at timestamptz not null default now()
);

alter table finances enable row level security;
alter table goals enable row level security;
alter table micros enable row level security;
alter table tasks enable row level security;

drop policy if exists "public_all_finances" on finances;
create policy "public_all_finances" on finances for all to anon, authenticated using (true) with check (true);

drop policy if exists "public_all_goals" on goals;
create policy "public_all_goals" on goals for all to anon, authenticated using (true) with check (true);

drop policy if exists "public_all_micros" on micros;
create policy "public_all_micros" on micros for all to anon, authenticated using (true) with check (true);

drop policy if exists "public_all_tasks" on tasks;
create policy "public_all_tasks" on tasks for all to anon, authenticated using (true) with check (true);

grant usage on schema public to anon, authenticated;
grant all on table finances, goals, micros, tasks to anon, authenticated;

do $$
begin
  alter publication supabase_realtime add table finances, goals, micros, tasks;
exception
  when duplicate_object then null;
end $$;
