-- Signed-in users need table privileges as well as row-level security.
-- RLS still limits every query to the user's own row.
grant select, update on public.profiles to authenticated;
