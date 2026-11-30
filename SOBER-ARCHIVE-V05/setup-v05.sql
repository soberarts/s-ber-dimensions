BEGIN;
ALTER TABLE public.tracks ADD COLUMN IF NOT EXISTS is_public boolean NOT NULL DEFAULT false;
ALTER TABLE public.tracks ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON public.tracks TO anon;
DROP POLICY IF EXISTS "Published tracks" ON public.tracks;
CREATE POLICY "Published tracks" ON public.tracks FOR SELECT TO anon USING (is_public = true);
DROP POLICY IF EXISTS "Published audio" ON storage.objects;
CREATE POLICY "Published audio" ON storage.objects FOR SELECT TO anon USING (
 bucket_id = 'audio' AND EXISTS (SELECT 1 FROM public.tracks t WHERE t.is_public AND (t.audio = storage.objects.name OR t.cover = storage.objects.name))
);
COMMIT;
