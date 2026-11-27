-- Rode no Supabase: SQL Editor > New query > Run

create table if not exists rooms (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 40),
  created_by uuid default auth.uid(),
  created_at timestamptz default now()
);

create table if not exists messages (
  id bigint generated always as identity primary key,
  room_id uuid not null references rooms(id) on delete cascade,
  user_id uuid not null default auth.uid(),
  user_name text not null,
  content text not null check (char_length(content) between 1 and 2000),
  created_at timestamptz default now()
);

create index if not exists messages_room_idx on messages (room_id, created_at);

alter table rooms enable row level security;
alter table messages enable row level security;

create policy "rooms: ler" on rooms for select to authenticated using (true);
create policy "rooms: criar" on rooms for insert to authenticated with check (created_by = auth.uid());
create policy "messages: ler" on messages for select to authenticated using (true);
create policy "messages: enviar" on messages for insert to authenticated with check (user_id = auth.uid());
create policy "messages: apagar as suas" on messages for delete to authenticated using (user_id = auth.uid());

-- Tempo real
alter publication supabase_realtime add table messages;

insert into rooms (name) values ('Geral');
