-- 업데이트 알림 (plan-next-features.md 1장)
-- 앱은 시작할 때·돌아올 때 app_versions를 읽어 내 버전과 비교한다.
--   내 버전 < min_version    → 강제 업데이트 (닫기 없음)
--   내 버전 < latest_version → 선택 업데이트 ("나중에"는 하루 한 번)
-- 로그인 전 화면에서도 확인하므로 anon도 읽을 수 있다. 쓰기는 관리자 함수만.
-- 공지에는 max_app_version을 더해 "이 버전 미만 앱에만" 보이는 공지를 만든다
-- (1.3.0 이상 앱이 걸러낸다. 1.2.0 이하 앱은 이 칸을 모르니 그대로 보인다).

-- 'x.y.z' → 비교용 정수 배열
CREATE OR REPLACE FUNCTION public._semver(p TEXT)
RETURNS INTEGER[]
LANGUAGE sql
IMMUTABLE
SET search_path = public, pg_temp
AS $$
  SELECT string_to_array(p, '.')::INTEGER[];
$$;

CREATE TABLE IF NOT EXISTS public.app_versions (
  platform TEXT PRIMARY KEY CHECK (platform IN ('android')),
  latest_version TEXT NOT NULL CHECK (latest_version ~ '^\d{1,4}\.\d{1,4}\.\d{1,4}$'),
  min_version TEXT NOT NULL CHECK (min_version ~ '^\d{1,4}\.\d{1,4}\.\d{1,4}$'),
  message TEXT CHECK (message IS NULL OR char_length(message) <= 500),
  store_url TEXT NOT NULL CHECK (store_url ~ '^https://[^\s]+$'),
  updated_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (public._semver(min_version) <= public._semver(latest_version))
);

ALTER TABLE public.app_versions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Anyone can read app versions" ON public.app_versions;
CREATE POLICY "Anyone can read app versions"
  ON public.app_versions FOR SELECT
  TO anon, authenticated
  USING (true);

REVOKE ALL ON public.app_versions FROM anon, authenticated;
GRANT SELECT ON public.app_versions TO anon, authenticated;

-- 처음 값: 지금 출시된 1.2.0을 최신으로 → 관리자가 올리기 전까지 팝업 없음
INSERT INTO public.app_versions (platform, latest_version, min_version, store_url)
VALUES ('android', '1.2.0', '1.0.0',
        'https://play.google.com/store/apps/details?id=com.tradeclip.tradeclip')
ON CONFLICT (platform) DO NOTHING;

-- 공지: 이 버전 미만 앱에만 보이기 (비우면 모두에게)
ALTER TABLE public.announcements
  ADD COLUMN IF NOT EXISTS max_app_version TEXT
  CHECK (max_app_version IS NULL OR max_app_version ~ '^\d{1,4}\.\d{1,4}\.\d{1,4}$');

-- ===== 관리자 (웹페이지) =====

CREATE OR REPLACE FUNCTION public.admin_app_versions()
RETURNS TABLE (
  platform TEXT,
  latest_version TEXT,
  min_version TEXT,
  message TEXT,
  store_url TEXT,
  updated_at TIMESTAMPTZ
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  PERFORM public._require_admin();
  RETURN QUERY
  SELECT v.platform, v.latest_version, v.min_version, v.message, v.store_url, v.updated_at
  FROM app_versions v
  ORDER BY v.platform;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_save_app_version(
  p_platform TEXT,
  p_latest_version TEXT,
  p_min_version TEXT,
  p_message TEXT,
  p_store_url TEXT
)
RETURNS VOID
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_latest TEXT := btrim(COALESCE(p_latest_version, ''));
  v_min TEXT := btrim(COALESCE(p_min_version, ''));
BEGIN
  PERFORM public._require_admin();

  IF v_latest !~ '^\d{1,4}\.\d{1,4}\.\d{1,4}$' OR v_min !~ '^\d{1,4}\.\d{1,4}\.\d{1,4}$' THEN
    RAISE EXCEPTION '버전은 1.3.0 처럼 숫자 세 개로 적어주세요';
  END IF;
  IF _semver(v_min) > _semver(v_latest) THEN
    RAISE EXCEPTION '최소 버전은 최신 버전보다 높을 수 없습니다';
  END IF;

  UPDATE app_versions SET
    latest_version = v_latest,
    min_version = v_min,
    message = NULLIF(btrim(COALESCE(p_message, '')), ''),
    store_url = btrim(p_store_url),
    updated_by = auth.uid(),
    updated_at = now()
  WHERE app_versions.platform = p_platform;
  IF NOT FOUND THEN
    RAISE EXCEPTION '플랫폼을 찾을 수 없습니다: %', p_platform;
  END IF;
END;
$$;

-- 공지 목록·저장 함수에 max_app_version 추가
-- (반환 칸·인자가 바뀌므로 지우고 다시 만든다. 새 인자는 기본값이 있어 옛 관리자 웹 호출도 동작)
DROP FUNCTION IF EXISTS public.admin_announcements();
CREATE FUNCTION public.admin_announcements()
RETURNS TABLE (
  id UUID,
  title TEXT,
  body TEXT,
  link_url TEXT,
  link_label TEXT,
  is_important BOOLEAN,
  is_published BOOLEAN,
  published_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ,
  read_count BIGINT,
  max_app_version TEXT
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  PERFORM public._require_admin();
  RETURN QUERY
  SELECT a.id, a.title, a.body, a.link_url, a.link_label, a.is_important, a.is_published,
         a.published_at, a.created_at, a.updated_at,
         (SELECT count(*) FROM announcement_reads r WHERE r.announcement_id = a.id),
         a.max_app_version
  FROM announcements a
  ORDER BY COALESCE(a.published_at, a.created_at) DESC;
END;
$$;

DROP FUNCTION IF EXISTS public.admin_save_announcement(UUID, TEXT, TEXT, TEXT, TEXT, BOOLEAN, BOOLEAN);
CREATE FUNCTION public.admin_save_announcement(
  p_id UUID,
  p_title TEXT,
  p_body TEXT,
  p_link_url TEXT,
  p_link_label TEXT,
  p_is_important BOOLEAN,
  p_is_published BOOLEAN,
  p_max_app_version TEXT DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_id UUID;
  v_link TEXT := NULLIF(btrim(COALESCE(p_link_url, '')), '');
  v_label TEXT := NULLIF(btrim(COALESCE(p_link_label, '')), '');
  v_max TEXT := NULLIF(btrim(COALESCE(p_max_app_version, '')), '');
BEGIN
  PERFORM public._require_admin();

  IF v_max IS NOT NULL AND v_max !~ '^\d{1,4}\.\d{1,4}\.\d{1,4}$' THEN
    RAISE EXCEPTION '버전은 1.3.0 처럼 숫자 세 개로 적어주세요';
  END IF;
  IF v_link IS NOT NULL AND v_label IS NULL THEN
    v_label := '자세히 보기';
  END IF;
  IF v_link IS NULL THEN
    v_label := NULL;
  END IF;

  IF p_id IS NULL THEN
    INSERT INTO announcements (title, body, link_url, link_label, is_important, is_published,
                               published_at, created_by, max_app_version)
    VALUES (btrim(p_title), btrim(p_body), v_link, v_label, p_is_important, p_is_published,
            CASE WHEN p_is_published THEN now() END, auth.uid(), v_max)
    RETURNING announcements.id INTO v_id;
  ELSE
    UPDATE announcements SET
      title = btrim(p_title),
      body = btrim(p_body),
      link_url = v_link,
      link_label = v_label,
      is_important = p_is_important,
      is_published = p_is_published,
      published_at = CASE WHEN p_is_published THEN COALESCE(published_at, now()) ELSE published_at END,
      max_app_version = v_max,
      updated_at = now()
    WHERE announcements.id = p_id
    RETURNING announcements.id INTO v_id;
    IF v_id IS NULL THEN
      RAISE EXCEPTION '공지를 찾을 수 없습니다';
    END IF;
  END IF;

  RETURN v_id;
END;
$$;

REVOKE ALL ON FUNCTION public._semver(TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public._semver(TEXT) TO anon, authenticated;
REVOKE ALL ON FUNCTION public.admin_app_versions() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_save_app_version(TEXT, TEXT, TEXT, TEXT, TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_announcements() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_save_announcement(UUID, TEXT, TEXT, TEXT, TEXT, BOOLEAN, BOOLEAN, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_app_versions() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_save_app_version(TEXT, TEXT, TEXT, TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_announcements() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_save_announcement(UUID, TEXT, TEXT, TEXT, TEXT, BOOLEAN, BOOLEAN, TEXT) TO authenticated;
