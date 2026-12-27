drop policy if exists "Authenticated users can read stories"
  on public.stories;

revoke select on public.stories from anon, authenticated;