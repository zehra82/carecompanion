# CareCompanion AI

A demo phone web app for an assisted living community. ARCH 326 final project (Tool track).
All residents and data are made up. Please don't type real names or personal information.

Live: https://zehra82.github.io/carecompanion/

Demo codes: resident 0214 · staff 1111 · family 2222 (pretend codes, not real security).

- `index.html`: the app.
- `config.js`: the Supabase address and publishable key. Both are public on purpose: the database's
  row level security lets this key read and add demo rows and change a request's status, nothing else.
- Voice uses the browser's built-in speech tools (no AI, no key). Speech-to-text is done by the
  browser maker (Apple or Google). Talk answers come from today's schedule by fixed keyword rules.
- `supabase/setup.sql`: creates the tables and rules. `supabase/reset.sql`: clean start before a demo.
