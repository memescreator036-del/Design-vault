-- DesignVault complete Supabase schema (core workspace + public showroom).
-- Apply with Supabase SQL Editor. RLS is enabled on every public table.
create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.admin_users enable row level security;
drop policy if exists "Admins can read their own allowlist row" on public.admin_users;
create policy "Admins can read their own allowlist row" on public.admin_users for select to authenticated using (user_id=(select auth.uid()));

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 120),
  preview_url text not null check (char_length(preview_url)<=2048),
  source_path text not null,
  status text not null default 'active' check (status in ('active','archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists projects_owner_created_idx on public.projects(owner_id,created_at desc);
alter table public.projects enable row level security;
drop policy if exists "Allowlisted admins manage projects" on public.projects;
create policy "Allowlisted admins manage projects" on public.projects for all to authenticated
using (exists(select 1 from public.admin_users a where a.user_id=(select auth.uid())))
with check (exists(select 1 from public.admin_users a where a.user_id=(select auth.uid())));

create table if not exists public.share_links (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  token text not null unique check (token ~ '^[a-f0-9]{48}$'),
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create index if not exists share_links_project_created_idx on public.share_links(project_id,created_at desc);
create index if not exists share_links_token_active_idx on public.share_links(token,active);
alter table public.share_links enable row level security;
drop policy if exists "Allowlisted admins manage share links" on public.share_links;
create policy "Allowlisted admins manage share links" on public.share_links for all to authenticated
using (exists(select 1 from public.admin_users a where a.user_id=(select auth.uid())))
with check (exists(select 1 from public.admin_users a where a.user_id=(select auth.uid())));

create table if not exists public.customer_requests (
 id uuid primary key default gen_random_uuid(),
 name text not null check (char_length(name) between 2 and 100),
 email text not null check (char_length(email) between 5 and 200),
 project_type text not null check (char_length(project_type) between 2 and 100),
 selected_product text check (char_length(selected_product)<=120),
 details text not null check (char_length(details) between 10 and 4000),
 budget text check (char_length(budget)<=100),
 timeline text check (char_length(timeline)<=100),
 status text not null default 'new' check (status in ('new','reviewing','quoted','accepted','closed')),
 created_at timestamptz not null default now()
);
alter table public.customer_requests enable row level security;
drop policy if exists "Public can submit project requests" on public.customer_requests;
create policy "Public can submit project requests" on public.customer_requests for insert to anon,authenticated with check(status='new');
drop policy if exists "Allowlisted admins read project requests" on public.customer_requests;
create policy "Allowlisted admins read project requests" on public.customer_requests for select to authenticated using(exists(select 1 from public.admin_users a where a.user_id=(select auth.uid())));
drop policy if exists "Allowlisted admins update project requests" on public.customer_requests;
create policy "Allowlisted admins update project requests" on public.customer_requests for update to authenticated using(exists(select 1 from public.admin_users a where a.user_id=(select auth.uid()))) with check(exists(select 1 from public.admin_users a where a.user_id=(select auth.uid())));

create table if not exists public.showroom_comments (
 id uuid primary key default gen_random_uuid(),
 display_name text not null check (char_length(display_name) between 2 and 60),
 email text not null check (char_length(email) between 5 and 200),
 product_slug text not null default 'general' check (char_length(product_slug)<=100),
 content text not null check (char_length(content) between 3 and 1200),
 approved boolean not null default false,
 created_at timestamptz not null default now()
);
create index if not exists showroom_comments_approved_created_idx on public.showroom_comments(approved,created_at desc);
alter table public.showroom_comments enable row level security;
drop policy if exists "Public can read approved showroom comments" on public.showroom_comments;
create policy "Public can read approved showroom comments" on public.showroom_comments for select to anon,authenticated using(approved=true);
drop policy if exists "Public can submit pending showroom comments" on public.showroom_comments;
create policy "Public can submit pending showroom comments" on public.showroom_comments for insert to anon,authenticated with check(approved=false);
drop policy if exists "Allowlisted admins moderate showroom comments" on public.showroom_comments;
create policy "Allowlisted admins moderate showroom comments" on public.showroom_comments for update to authenticated using(exists(select 1 from public.admin_users a where a.user_id=(select auth.uid()))) with check(exists(select 1 from public.admin_users a where a.user_id=(select auth.uid())));

grant select on public.admin_users to authenticated;
grant select,insert,update,delete on public.projects to authenticated;
grant select,insert,update,delete on public.share_links to authenticated;
grant insert on public.customer_requests to anon,authenticated;
grant select,update on public.customer_requests to authenticated;
grant select,insert on public.showroom_comments to anon,authenticated;
grant update on public.showroom_comments to authenticated;

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('project-source','project-source',false,52428800,array['application/zip','application/x-zip-compressed'])
on conflict(id) do update set public=false,file_size_limit=52428800,allowed_mime_types=array['application/zip','application/x-zip-compressed'];
drop policy if exists "Allowlisted admins upload project source" on storage.objects;
create policy "Allowlisted admins upload project source" on storage.objects for insert to authenticated with check(bucket_id='project-source' and exists(select 1 from public.admin_users a where a.user_id=(select auth.uid())) and (storage.foldername(name))[1]=(select auth.uid())::text);
drop policy if exists "Allowlisted admins read project source" on storage.objects;
create policy "Allowlisted admins read project source" on storage.objects for select to authenticated using(bucket_id='project-source' and exists(select 1 from public.admin_users a where a.user_id=(select auth.uid())) and (storage.foldername(name))[1]=(select auth.uid())::text);
drop policy if exists "Allowlisted admins update project source" on storage.objects;
create policy "Allowlisted admins update project source" on storage.objects for update to authenticated using(bucket_id='project-source' and exists(select 1 from public.admin_users a where a.user_id=(select auth.uid())) and (storage.foldername(name))[1]=(select auth.uid())::text) with check(bucket_id='project-source' and exists(select 1 from public.admin_users a where a.user_id=(select auth.uid())) and (storage.foldername(name))[1]=(select auth.uid())::text);
drop policy if exists "Allowlisted admins delete project source" on storage.objects;
create policy "Allowlisted admins delete project source" on storage.objects for delete to authenticated using(bucket_id='project-source' and exists(select 1 from public.admin_users a where a.user_id=(select auth.uid())) and (storage.foldername(name))[1]=(select auth.uid())::text);
