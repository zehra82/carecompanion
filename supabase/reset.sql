-- CareCompanion AI: reset the demo data for a clean start (for example before the December 17 demo).
-- Paste into Supabase: SQL Editor, New query, then Run. Supabase may ask you to confirm,
-- because this empties the tables: that is what it is for.
-- Only you can run this, because only you are signed in to the Supabase dashboard.
-- The app itself cannot delete anything.

truncate table public.requests, public.checkins, public.signups, public.wishes, public.feedback;

-- Put back the three made-up starting requests (same as in setup.sql).
insert into public.requests (resident_id, category, details, urgent, status, created_at) values
  ('r3', 'Plumbing',     'Bathroom sink drips all night.',        false, 'asg',  now() - interval '5 hours'),
  ('r6', 'Lights',       'Hallway light outside my door is out.', false, 'new',  now() - interval '90 minutes'),
  ('r1', 'Heating / AC', 'Room feels cold in the morning.',       false, 'done', now() - interval '26 hours');

-- Tip: feedback from classmates is emptied too. To keep it, first open Table Editor, feedback,
-- and export it as CSV, or copy it with the app's "Copy all feedback" button.
