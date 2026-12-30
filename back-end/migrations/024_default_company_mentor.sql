BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE public.can_bo_huong_dan
  ADD COLUMN IF NOT EXISTS la_mac_dinh boolean NOT NULL DEFAULT false;

-- Automatically establish a default only where there is exactly one active
-- Mentor login for the company. Companies with multiple valid accounts remain
-- explicitly unconfigured until an Admin chooses one in company management.
WITH eligible AS (
  SELECT cb.id,cb.doanh_nghiep_id,
    COUNT(*) OVER (PARTITION BY cb.doanh_nghiep_id) AS eligible_count
  FROM public.can_bo_huong_dan cb
  JOIN public.doanh_nghiep dn ON dn.id=cb.doanh_nghiep_id AND dn.dang_hoat_dong=true
  JOIN public.nguoi_dung nd ON nd.id=cb.nguoi_dung_id AND nd.vai_tro='MENTOR' AND nd.dang_hoat_dong=true
  WHERE cb.dang_hoat_dong=true
)
UPDATE public.can_bo_huong_dan cb
SET la_mac_dinh=true
FROM eligible e
WHERE e.id=cb.id AND e.eligible_count=1 AND NOT EXISTS (
  SELECT 1 FROM public.can_bo_huong_dan existing
  WHERE existing.doanh_nghiep_id=e.doanh_nghiep_id AND existing.la_mac_dinh=true
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_can_bo_huong_dan_default_company
  ON public.can_bo_huong_dan(doanh_nghiep_id)
  WHERE la_mac_dinh=true;

COMMIT;
