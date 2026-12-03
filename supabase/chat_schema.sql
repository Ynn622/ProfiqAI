create table if not exists public."chatConversations" (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default '智聊 AI',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public."chatMessages" (
  id uuid primary key default gen_random_uuid(),
  conversation_id text not null references public."chatConversations"(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('user', 'assistant')),
  content text not null,
  model text,
  duration_ms integer,
  created_at timestamptz not null default now()
);

create index if not exists chat_conversations_user_updated_idx
  on public."chatConversations"(user_id, updated_at desc);

create index if not exists chat_messages_conversation_created_idx
  on public."chatMessages"(conversation_id, created_at);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_chat_conversations_updated_at on public."chatConversations";
create trigger set_chat_conversations_updated_at
before update on public."chatConversations"
for each row execute function public.set_updated_at();

alter table public."chatConversations" enable row level security;
alter table public."chatMessages" enable row level security;

drop policy if exists "Users can read own chat conversations" on public."chatConversations";
create policy "Users can read own chat conversations"
on public."chatConversations"
for select
using (auth.uid() = user_id);

drop policy if exists "Users can insert own chat conversations" on public."chatConversations";
create policy "Users can insert own chat conversations"
on public."chatConversations"
for insert
with check (auth.uid() = user_id);

drop policy if exists "Users can update own chat conversations" on public."chatConversations";
create policy "Users can update own chat conversations"
on public."chatConversations"
for update
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists "Users can read own chat messages" on public."chatMessages";
create policy "Users can read own chat messages"
on public."chatMessages"
for select
using (auth.uid() = user_id);

drop policy if exists "Users can insert own chat messages" on public."chatMessages";
create policy "Users can insert own chat messages"
on public."chatMessages"
for insert
with check (auth.uid() = user_id);
