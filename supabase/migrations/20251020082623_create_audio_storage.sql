/*
  # Create Audio Storage Bucket

  1. Storage Setup
    - Create a public storage bucket called 'audio-files' for hosting calming sounds
    - Configure bucket to allow public access for audio streaming
    - Set up storage policies for file access

  2. Security
    - Allow public read access for audio files (needed for HTML audio player)
    - Restrict write/upload access to authenticated users only
    - Set appropriate file size limits

  Note: After this migration, you'll be able to upload audio files to the bucket
  and get direct streaming URLs that work with HTML audio players.
*/

-- Create the storage bucket for audio files
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'audio-files',
  'audio-files',
  true,
  52428800, -- 50MB max file size
  ARRAY['audio/mpeg', 'audio/mp3', 'audio/wav', 'audio/ogg', 'audio/webm']
)
ON CONFLICT (id) DO NOTHING;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Public Access to Audio Files" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can upload audio" ON storage.objects;
DROP POLICY IF EXISTS "Users can update own audio files" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete own audio files" ON storage.objects;

-- Policy: Allow public read access to audio files
CREATE POLICY "Public Access to Audio Files"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'audio-files');

-- Policy: Allow authenticated users to upload audio files
CREATE POLICY "Authenticated users can upload audio"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'audio-files');

-- Policy: Allow users to update their own uploads
CREATE POLICY "Users can update own audio files"
ON storage.objects FOR UPDATE
TO authenticated
USING (bucket_id = 'audio-files' AND owner = auth.uid());

-- Policy: Allow users to delete their own uploads
CREATE POLICY "Users can delete own audio files"
ON storage.objects FOR DELETE
TO authenticated
USING (bucket_id = 'audio-files' AND owner = auth.uid());
