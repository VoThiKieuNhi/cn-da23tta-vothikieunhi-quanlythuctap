BEGIN;
SET LOCAL lock_timeout = '5s';

-- Keep the legacy column for compatibility, but disable first-login enforcement.
ALTER TABLE nguoi_dung
  ALTER COLUMN must_change_password SET DEFAULT false;

UPDATE nguoi_dung
SET must_change_password = false
WHERE must_change_password IS DISTINCT FROM false;

COMMIT;
