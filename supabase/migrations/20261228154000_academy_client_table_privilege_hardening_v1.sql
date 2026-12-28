revoke insert, update, delete, truncate, references, trigger
on all tables in schema public
from anon, authenticated;

grant insert, update, delete
on table public.organization_members
to authenticated;

grant insert, update
on table public.organizations
to authenticated;

grant insert, update
on table public.profiles
to authenticated;
