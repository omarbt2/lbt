-- P0 storage ownership hardening.
-- Every authenticated upload must be stored below the uploader's UUID folder.
-- Public-read behavior is intentionally unchanged in this migration; private
-- media access is handled in a separate migration after URL consumers are migrated.

-- Remove legacy permissive upload policies before adding owner-scoped policies.
DROP POLICY IF EXISTS "Auth users insert chat-media" ON storage.objects;
DROP POLICY IF EXISTS chat_media_upload ON storage.objects;
DROP POLICY IF EXISTS "Auth users insert reels" ON storage.objects;
DROP POLICY IF EXISTS reels_upload ON storage.objects;
DROP POLICY IF EXISTS reels_delete ON storage.objects;
DROP POLICY IF EXISTS "Auth users insert stories" ON storage.objects;
DROP POLICY IF EXISTS stories_insert ON storage.objects;
DROP POLICY IF EXISTS avatars_insert ON storage.objects;
DROP POLICY IF EXISTS avatars_update ON storage.objects;
DROP POLICY IF EXISTS avatars_delete ON storage.objects;
DROP POLICY IF EXISTS post_media_insert ON storage.objects;
DROP POLICY IF EXISTS post_media_delete ON storage.objects;

-- Avatars: users may only create, replace, or delete objects under their UUID.
CREATE POLICY avatars_insert
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

CREATE POLICY avatars_update
  ON storage.objects FOR UPDATE TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  )
  WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

CREATE POLICY avatars_delete
  ON storage.objects FOR DELETE TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

-- Post media: includes profile covers, which now use UUID/covers/... paths.
CREATE POLICY post_media_insert
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'post-media'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

CREATE POLICY post_media_update
  ON storage.objects FOR UPDATE TO authenticated
  USING (
    bucket_id = 'post-media'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  )
  WITH CHECK (
    bucket_id = 'post-media'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

CREATE POLICY post_media_delete
  ON storage.objects FOR DELETE TO authenticated
  USING (
    bucket_id = 'post-media'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

-- Stories: retain the existing bucket but restrict object mutations to owners.
CREATE POLICY stories_insert
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'stories'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

CREATE POLICY stories_update
  ON storage.objects FOR UPDATE TO authenticated
  USING (
    bucket_id = 'stories'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  )
  WITH CHECK (
    bucket_id = 'stories'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

CREATE POLICY stories_delete
  ON storage.objects FOR DELETE TO authenticated
  USING (
    bucket_id = 'stories'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

-- Reels: owner-scoped upload, update, and deletion.
CREATE POLICY reels_upload
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'reels'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

CREATE POLICY reels_update
  ON storage.objects FOR UPDATE TO authenticated
  USING (
    bucket_id = 'reels'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  )
  WITH CHECK (
    bucket_id = 'reels'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

CREATE POLICY reels_delete
  ON storage.objects FOR DELETE TO authenticated
  USING (
    bucket_id = 'reels'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

-- Chat attachments: the first path segment is the sender UUID.
CREATE POLICY chat_media_upload
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'chat-media'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

CREATE POLICY chat_media_update
  ON storage.objects FOR UPDATE TO authenticated
  USING (
    bucket_id = 'chat-media'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  )
  WITH CHECK (
    bucket_id = 'chat-media'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

-- Preserve the existing owner-scoped chat_media_delete policy.
