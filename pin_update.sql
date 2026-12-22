-- Run after qr_checkin.sql.
-- Lets staff see each member's PIN and choose a custom one.
alter table members add column if not exists pin_plain text;

drop function if exists set_member_pin(uuid);

create or replace function set_member_pin(p_member_id uuid, p_pin text default null) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_pin text := nullif(trim(coalesce(p_pin, '')), '');
begin
  if not is_staff() then
    raise exception 'staff only';
  end if;
  if v_pin is null then
    v_pin := lpad(((('x' || encode(gen_random_bytes(4), 'hex'))::bit(32)::bigint) % 10000)::text, 4, '0');
  elsif v_pin !~ '^[0-9]{4}$' then
    raise exception 'PIN must be exactly 4 digits';
  end if;
  update members
     set pin_hash = crypt(v_pin, gen_salt('bf')), pin_plain = v_pin,
         pin_failures = 0, pin_locked_until = null
   where id = p_member_id;
  if not found then
    raise exception 'member not found';
  end if;
  return v_pin;
end $$;

revoke execute on function set_member_pin(uuid, text) from public, anon;
grant execute on function set_member_pin(uuid, text) to authenticated;
