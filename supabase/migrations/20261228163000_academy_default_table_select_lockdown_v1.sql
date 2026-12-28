alter default privileges for role postgres in schema public
revoke select on tables from anon, authenticated;
