# DEPLOY INSTRUCTIONS (Arabic & English)

1. Apply SQL migrations to your Supabase project:
   - Using Supabase SQL Editor: open each file in supabase/migrations/ and run them in order.
   - Or install supabase CLI and run: `supabase db push` or `supabase migrate deploy`.

2. Set environment variables in your .env (or Vercel/Netlify dashboard):
   VITE_SUPABASE_URL=https://your-project-ref.supabase.co
   VITE_SUPABASE_ANON_KEY=your-anon-key

3. Do NOT add service_role key to frontend env. Use service role only on backend for admin tasks.

4. Run the app locally:
   npm install
   npm run dev

5. Test RPCs and flows (see TEST_REPORT.md)

(Arabic)
ارجع الى الملف README-CHANGES.md و TEST_REPORT.md لاختبار الوظائف وتطبيق المخططات في Supabase.
