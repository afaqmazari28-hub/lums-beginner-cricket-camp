-- Run this in Supabase SQL Editor if the database was created with an earlier
-- version of this project. It ensures only the registration Edge Function's
-- service-role client can execute the registration RPC.
revoke all on function public.register_camp_member(text,text,text,text,text)
from public, anon, authenticated;

grant execute on function public.register_camp_member(text,text,text,text,text)
to service_role;
