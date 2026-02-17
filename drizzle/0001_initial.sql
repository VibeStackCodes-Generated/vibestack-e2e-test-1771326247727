CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TABLE IF NOT EXISTS app_user (
  id UUID DEFAULT auth.uid() PRIMARY KEY UNIQUE REFERENCES () ON DELETE CASCADE,
  email TEXT UNIQUE REFERENCES () ON DELETE CASCADE,
  full_name TEXT REFERENCES () ON DELETE CASCADE,
  avatar_url TEXT REFERENCES () ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now() REFERENCES () ON DELETE CASCADE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now() REFERENCES () ON DELETE CASCADE
);

ALTER TABLE app_user ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own profile" ON app_user FOR SELECT TO authenticated USING (id = (select auth.uid()));

CREATE POLICY "Users can insert own profile" ON app_user FOR INSERT TO authenticated WITH CHECK (id = (select auth.uid()));

CREATE POLICY "Users can update own profile" ON app_user FOR UPDATE TO authenticated USING (id = (select auth.uid())) WITH CHECK (id = (select auth.uid()));

CREATE INDEX idx_app_user_id ON app_user (id);

CREATE INDEX idx_app_user_email ON app_user (email);

CREATE INDEX idx_app_user_full_name ON app_user (full_name);

CREATE INDEX idx_app_user_avatar_url ON app_user (avatar_url);

CREATE INDEX idx_app_user_created_at ON app_user (created_at);

CREATE INDEX idx_app_user_updated_at ON app_user (updated_at);

CREATE TRIGGER trg_app_user_updated_at BEFORE UPDATE ON app_user FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS bookmark (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY UNIQUE REFERENCES () ON DELETE CASCADE,
  user_id UUID NOT NULL DEFAULT auth.uid() REFERENCES app_user(id) ON DELETE CASCADE,
  url TEXT NOT NULL REFERENCES () ON DELETE CASCADE,
  title TEXT NOT NULL REFERENCES () ON DELETE CASCADE,
  description TEXT REFERENCES () ON DELETE CASCADE,
  starred BOOLEAN NOT NULL DEFAULT false REFERENCES () ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now() REFERENCES () ON DELETE CASCADE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now() REFERENCES () ON DELETE CASCADE
);

ALTER TABLE bookmark ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own bookmarks" ON bookmark FOR SELECT TO authenticated USING (user_id = (select auth.uid()));

CREATE POLICY "Users can insert own bookmarks" ON bookmark FOR INSERT TO authenticated WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY "Users can update own bookmarks" ON bookmark FOR UPDATE TO authenticated USING (user_id = (select auth.uid())) WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY "Users can delete own bookmarks" ON bookmark FOR DELETE TO authenticated USING (user_id = (select auth.uid()));

CREATE INDEX idx_bookmark_id ON bookmark (id);

CREATE INDEX idx_bookmark_user_id ON bookmark (user_id);

CREATE INDEX idx_bookmark_url ON bookmark (url);

CREATE INDEX idx_bookmark_title ON bookmark (title);

CREATE INDEX idx_bookmark_description ON bookmark (description);

CREATE INDEX idx_bookmark_starred ON bookmark (starred);

CREATE INDEX idx_bookmark_created_at ON bookmark (created_at);

CREATE INDEX idx_bookmark_updated_at ON bookmark (updated_at);

CREATE TRIGGER trg_bookmark_updated_at BEFORE UPDATE ON bookmark FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS tag (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY UNIQUE REFERENCES () ON DELETE CASCADE,
  user_id UUID NOT NULL DEFAULT auth.uid() REFERENCES app_user(id) ON DELETE CASCADE,
  name TEXT NOT NULL REFERENCES () ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now() REFERENCES () ON DELETE CASCADE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now() REFERENCES () ON DELETE CASCADE
);

ALTER TABLE tag ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own tags" ON tag FOR SELECT TO authenticated USING (user_id = (select auth.uid()));

CREATE POLICY "Users can insert own tags" ON tag FOR INSERT TO authenticated WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY "Users can update own tags" ON tag FOR UPDATE TO authenticated USING (user_id = (select auth.uid())) WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY "Users can delete own tags" ON tag FOR DELETE TO authenticated USING (user_id = (select auth.uid()));

CREATE INDEX idx_tag_id ON tag (id);

CREATE INDEX idx_tag_user_id ON tag (user_id);

CREATE INDEX idx_tag_name ON tag (name);

CREATE INDEX idx_tag_created_at ON tag (created_at);

CREATE INDEX idx_tag_updated_at ON tag (updated_at);

CREATE TRIGGER trg_tag_updated_at BEFORE UPDATE ON tag FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS bookmark_tag (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY UNIQUE REFERENCES () ON DELETE CASCADE,
  bookmark_id UUID NOT NULL REFERENCES bookmark(id) ON DELETE CASCADE,
  tag_id UUID NOT NULL REFERENCES tag(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now() REFERENCES () ON DELETE CASCADE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now() REFERENCES () ON DELETE CASCADE
);

ALTER TABLE bookmark_tag ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own bookmark tags" ON bookmark_tag FOR SELECT TO authenticated USING (exists (select 1 from bookmark b where b.id = bookmark_id and b.user_id = (select auth.uid())));

CREATE POLICY "Users can insert own bookmark tags" ON bookmark_tag FOR INSERT TO authenticated WITH CHECK (exists (select 1 from bookmark b where b.id = bookmark_id and b.user_id = (select auth.uid())));

CREATE POLICY "Users can delete own bookmark tags" ON bookmark_tag FOR DELETE TO authenticated USING (exists (select 1 from bookmark b where b.id = bookmark_id and b.user_id = (select auth.uid())));

CREATE INDEX idx_bookmark_tag_id ON bookmark_tag (id);

CREATE INDEX idx_bookmark_tag_bookmark_id ON bookmark_tag (bookmark_id);

CREATE INDEX idx_bookmark_tag_tag_id ON bookmark_tag (tag_id);

CREATE INDEX idx_bookmark_tag_created_at ON bookmark_tag (created_at);

CREATE INDEX idx_bookmark_tag_updated_at ON bookmark_tag (updated_at);

CREATE TRIGGER trg_bookmark_tag_updated_at BEFORE UPDATE ON bookmark_tag FOR EACH ROW EXECUTE FUNCTION update_updated_at();