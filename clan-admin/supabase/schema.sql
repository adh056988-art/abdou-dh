-- ============================================================
--  عشيرة المخارجة - تجنينت (العطف) — مخطط قاعدة البيانات السحابية
--  شغّل هذا الملف مرة واحدة في Supabase: SQL Editor ثم Run.
--  ثم فعّل «إصدار التغييرات في الوقت الحقيقي» (Realtime) على جدول members.
-- ============================================================

create table if not exists public.app_config (
  id text primary key,
  title text,
  subtitle text,
  short_name text,
  hero_title text,
  hero_subtitle text,
  announcement text,
  council_notice text,
  town_intro text,
  icon_url text,
  splash_url text,
  updated_at timestamptz default now()
);

create table if not exists public.media (
  id text primary key,
  url text not null,
  title text,
  kind text default 'banner',        -- hero | tour | program | banner
  sort_order int default 0,
  updated_at timestamptz default now()
);

create table if not exists public.members (
  id text primary key,
  name text not null,
  branch text,
  role text default 'عضو',
  phone text,
  status text default 'pending',     -- pending | approved
  online boolean default false,
  created_at timestamptz default now(),
  last_seen_at timestamptz default now()
);

create table if not exists public.stats (
  id text primary key,
  visitors int default 0,
  sessions_week jsonb default '[0,0,0,0,0,0,0]',
  updated_at timestamptz default now()
);

-- بذرة الإعدادات الأولى (يُعدّلها المدير من اللوحة)
insert into public.app_config (id, title, subtitle, short_name, hero_title, hero_subtitle, icon_url, splash_url)
values (
  'main',
  'عشيرة المخارجة - تجنينت',
  'تطبيق التواصل والذاكرة والتراث',
  'م',
  'أهلاً بكم في تطبيق عشيرة المخارجة (تجنينت)',
  'ذاكرة العشيرة، عائلاتها، مجلسها، وتاريخ وادي مزاب في مكان واحد.',
  'assets/hero.jpg',
  'assets/hero.jpg'
) on conflict (id) do nothing;

-- تفعيل البثّ الحي (Realtime) على جدول الأعضاء
alter publication supabase_realtime add table public.members;
alter publication supabase_realtime add table public.app_config;
alter publication supabase_realtime add table public.media;

-- ------------------------------------------------------------
--  أمان تجريبي مفتوح للتجربة الأولى فقط.
--  للإنتاج: فعّل Row Level Security وقيّد الكتابة بحساب المدير.
-- ------------------------------------------------------------
alter table public.app_config enable row level security;
alter table public.media enable row level security;
alter table public.members enable row level security;
alter table public.stats enable row level security;

create policy "public read" on public.app_config for select using (true);
create policy "public write" on public.app_config for all using (true) with check (true);
create policy "public read" on public.media for select using (true);
create policy "public write" on public.media for all using (true) with check (true);
create policy "public read" on public.members for select using (true);
create policy "public write" on public.members for all using (true) with check (true);
create policy "public read" on public.stats for select using (true);
create policy "public write" on public.stats for all using (true) with check (true);
