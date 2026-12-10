-- عدّاد الصلاة على النبي ﷺ - قاعدة البيانات الجماعية
-- نفّذ هذا الملف كاملاً من Supabase Dashboard > SQL Editor.

create table if not exists public.salawat_cycles (
  cycle_id text primary key,
  total bigint not null default 0 check (total >= 0),
  participants integer not null default 0 check (participants >= 0),
  updated_at timestamptz not null default now()
);

create table if not exists public.salawat_stats (
  id integer primary key check (id = 1),
  all_time_total bigint not null default 0 check (all_time_total >= 0)
);
insert into public.salawat_stats (id, all_time_total)
values (1, 0) on conflict (id) do nothing;

create table if not exists public.salawat_contributions (
  id bigint generated always as identity primary key,
  cycle_id text not null references public.salawat_cycles(cycle_id) on delete cascade,
  name text not null check (char_length(name) between 1 and 40),
  amount integer not null check (amount between 1 and 1000000),
  created_at timestamptz not null default now()
);
create index if not exists salawat_contributions_cycle_created_idx
  on public.salawat_contributions (cycle_id, created_at desc);

alter table public.salawat_cycles enable row level security;
alter table public.salawat_stats enable row level security;
alter table public.salawat_contributions enable row level security;

drop policy if exists "Public can read cycles" on public.salawat_cycles;
create policy "Public can read cycles" on public.salawat_cycles
  for select to anon, authenticated using (true);
drop policy if exists "Public can read totals" on public.salawat_stats;
create policy "Public can read totals" on public.salawat_stats
  for select to anon, authenticated using (true);
drop policy if exists "Public can read contributions" on public.salawat_contributions;
create policy "Public can read contributions" on public.salawat_contributions
  for select to anon, authenticated using (true);

-- لا نسمح بإضافة أو تعديل الصفوف مباشرة من المتصفح؛ الإضافة حصراً عبر RPC.
revoke insert, update, delete on public.salawat_cycles from anon, authenticated;
revoke insert, update, delete on public.salawat_stats from anon, authenticated;
revoke insert, update, delete on public.salawat_contributions from anon, authenticated;
grant select on public.salawat_cycles, public.salawat_stats, public.salawat_contributions to anon, authenticated;

create or replace function public.add_salawat_contribution(
  p_cycle_id text,
  p_name text,
  p_amount integer
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  clean_name text;
begin
  if p_cycle_id is null or p_cycle_id !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' then
    raise exception 'Invalid cycle';
  end if;
  if p_amount is null or p_amount < 1 or p_amount > 1000000 then
    raise exception 'Invalid amount';
  end if;
  clean_name := left(trim(coalesce(p_name, 'فاعل خير')), 40);
  if clean_name = '' then clean_name := 'فاعل خير'; end if;

  insert into public.salawat_cycles (cycle_id, total, participants, updated_at)
  values (p_cycle_id, p_amount, 1, now())
  on conflict (cycle_id) do update
    set total = public.salawat_cycles.total + excluded.total,
        participants = public.salawat_cycles.participants + 1,
        updated_at = now();

  insert into public.salawat_contributions (cycle_id, name, amount)
  values (p_cycle_id, clean_name, p_amount);

  update public.salawat_stats
    set all_time_total = all_time_total + p_amount
    where id = 1;
end;
$$;

revoke all on function public.add_salawat_contribution(text, text, integer) from public;
grant execute on function public.add_salawat_contribution(text, text, integer) to anon, authenticated;

-- تفعيل بث التحديثات المباشرة للجداول الثلاثة.
do $$ begin
  alter publication supabase_realtime add table public.salawat_cycles;
exception when duplicate_object then null;
when others then
  if sqlstate <> '42710' and sqlstate <> '42P07' then raise; end if;
end $$;
do $$ begin
  alter publication supabase_realtime add table public.salawat_stats;
exception when duplicate_object then null;
when others then
  if sqlstate <> '42710' and sqlstate <> '42P07' then raise; end if;
end $$;
do $$ begin
  alter publication supabase_realtime add table public.salawat_contributions;
exception when duplicate_object then null;
when others then
  if sqlstate <> '42710' and sqlstate <> '42P07' then raise; end if;
end $$;
