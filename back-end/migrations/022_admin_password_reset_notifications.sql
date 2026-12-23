BEGIN;

ALTER TABLE thong_bao_admin_da_doc
  DROP CONSTRAINT IF EXISTS thong_bao_admin_da_doc_loai_check;

ALTER TABLE thong_bao_admin_da_doc
  ADD CONSTRAINT thong_bao_admin_da_doc_loai_check
  CHECK (loai IN (
    'REGISTRATION_PENDING',
    'ASSIGNMENT_PENDING',
    'INTERNSHIP_PERIOD_CLOSING',
    'PASSWORD_RESET_REQUEST'
  ));

COMMIT;
