-- One row per food eaten. Nutrition is stored as a snapshot, so changing the
-- food data later never rewrites what someone already logged.
create table public.food_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  logged_on date not null,
  meal text not null check (
    meal in ('breakfast', 'midMorning', 'lunch', 'eveningSnack', 'dinner')),
  dish_id text not null check (char_length(dish_id) <= 64),
  dish_name text not null check (char_length(dish_name) <= 120),
  serving_label text not null check (char_length(serving_label) <= 60),
  servings numeric(4, 1) not null check (servings > 0 and servings <= 20),
  kcal numeric(7, 1) not null check (kcal >= 0 and kcal <= 20000),
  protein_g numeric(6, 1) not null check (protein_g >= 0 and protein_g <= 2000),
  carbs_g numeric(6, 1) not null check (carbs_g >= 0 and carbs_g <= 2000),
  fat_g numeric(6, 1) not null check (fat_g >= 0 and fat_g <= 2000),
  created_at timestamptz not null default now()
);

create index food_logs_user_day_idx on public.food_logs (user_id, logged_on);

alter table public.food_logs enable row level security;

create policy "food_logs: read own" on public.food_logs
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "food_logs: add own" on public.food_logs
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy "food_logs: edit own" on public.food_logs
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "food_logs: delete own" on public.food_logs
  for delete to authenticated
  using ((select auth.uid()) = user_id);

grant select, insert, update, delete on public.food_logs to authenticated;

notify pgrst, 'reload schema';
