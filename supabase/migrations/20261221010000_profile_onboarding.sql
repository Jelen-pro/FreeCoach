-- Body, goal and food details collected during onboarding.
-- The existing row-level security policies (read/update own row) cover these.
alter table public.profiles
  add column sex text check (sex in ('female', 'male')),
  add column birth_year smallint check (birth_year between 1900 and 2100),
  add column height_cm numeric(4, 1) check (height_cm between 100 and 250),
  add column weight_kg numeric(4, 1) check (weight_kg between 30 and 300),
  add column target_weight_kg numeric(4, 1)
    check (target_weight_kg between 30 and 300),
  add column goal text check (goal in (
    'weightLoss', 'muscleGain', 'maintenance', 'generalFitness',
    'strength', 'endurance', 'recomposition')),
  add column activity text check (activity in (
    'sedentary', 'light', 'moderate', 'veryActive')),
  add column under_care boolean not null default false,
  add column vegetarian boolean not null default false,
  add column eats_eggs boolean not null default true,
  add column eats_dairy boolean not null default true,
  add column eats_chicken boolean not null default false,
  add column eats_fish boolean not null default false,
  add column eats_red_meat boolean not null default false,
  add column allergies text[] not null default '{}'
    check (cardinality(allergies) <= 30),
  add column disliked_foods text[] not null default '{}'
    check (cardinality(disliked_foods) <= 30),
  add column budget text check (budget in ('low', 'moderate', 'flexible')),
  add column onboarded_at timestamptz,
  add constraint profiles_full_name_length check (char_length(full_name) <= 80);
