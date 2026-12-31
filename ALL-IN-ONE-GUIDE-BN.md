# BengalAssist — All-in-one setup guide (বাংলা)

## এই প্যাকেজে কী আছে
- React + TypeScript + Vite mobile-first frontend foundation
- ২১টি মডিউলের directory/landing UI
- Supabase email/password sign-up, sign-in, sign-out UI
- PostgreSQL schema: profiles, activity, bookmarks, module_records, reports, notifications, payments
- Row Level Security policies; GitHub Pages deployment workflow
- Founder portrait asset (`public/images/owner-portrait.png`)

**সৎ সীমাবদ্ধতা:** এটি একবারে deploy করার মতো full foundation; ২১টি মডিউলের প্রত্যেকটি production-ready workflow নয়। AI provider, SMS OTP, payment gateway, moderation queue, listing search, appointment booking, email/SMS notifications এবং legal compliance-র জন্য আলাদা provider credentials, server-side functions, testing ও approval দরকার। কোনো ZIP এগুলো স্বয়ংক্রিয়ভাবে চালু করতে পারে না।

## A. GitHub repo backup এবং ফাইল কপি
```bash
cd ~/projects/krisnasproject
git status --short
# নিশ্চিত হও backup-before-bengalassist branch আগে push হয়েছে
cp -r ~/projects/krisnasproject-unified/src .
cp -r ~/projects/krisnasproject-unified/supabase .
cp -r ~/projects/krisnasproject-unified/public .
cp ~/projects/krisnasproject-unified/package.json .
cp ~/projects/krisnasproject-unified/index.html .
cp ~/projects/krisnasproject-unified/vite.config.ts .
cp ~/projects/krisnasproject-unified/tsconfig*.json .
cp ~/projects/krisnasproject-unified/.env.example .
cp ~/projects/krisnasproject-unified/.gitignore .
mkdir -p .github/workflows
cp ~/projects/krisnasproject-unified/.github/workflows/deploy.yml .github/workflows/
ls -la .github/workflows
```
**domain-watch.yml এবং deploy.yml দুটোই থাকতে হবে।**

## B. Build and deploy
```bash
npm install
npm run check
git add .
git commit -m "Add BengalAssist unified platform foundation"
git push origin main
```
GitHub repo → Actions: deployment green হয়েছে কি না দেখো। Settings → Pages → Build and deployment source হিসেবে GitHub Actions নির্বাচন করো। Custom domain/DNS record বদলাবে না। `vite.config.ts`-এর base `/` হওয়ায় custom domain root-এর জন্য প্রস্তুত।

## C. Supabase project
1. Supabase dashboard-এ নিজের project তৈরি করো।
2. Project Settings → API থেকে Project URL এবং anon/public key নাও।
3. Authentication → URL Configuration-এ Site URL দাও `https://krisnasproject.omnexlab.site` এবং Redirect URLs-এ একই origin যোগ করো।
4. SQL Editor-এ `supabase/schema.sql`-এর সম্পূর্ণ SQL চালাও।
5. Authentication → Providers → Email চালু রাখো; Email confirmation সেটিং নিজের প্রয়োজন অনুযায়ী করো।
6. Project URL ও anon key দিয়ে repo root-এ `.env.local` তৈরি করো:
```env
VITE_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
VITE_SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_PUBLIC_KEY
```
7. `.env.local` কখনো GitHub-এ push করবে না। তারপর `npm run build`।

## D. Admin তৈরি
1. ওয়েবসাইটে নিজের email দিয়ে sign up করো।
2. Supabase Dashboard → Authentication → Users থেকে নিজের user UUID কপি করো।
3. SQL Editor-এ চালাও (নিজের UUID বসিয়ে):
```sql
update public.profiles set role='admin' where id='YOUR_AUTH_USER_UUID';
```
এটি শুধু role data তৈরি করে; পূর্ণ Admin UI/privileged admin APIs এখনো implement ও security-test করতে হবে। Browser থেকে role নিজে পরিবর্তন করার সুযোগ দেবে না।

## E. Phone OTP, AI এবং payments
- Phone OTP: Supabase Auth phone provider + SMS vendor account, sender configuration, billing/region setup দরকার। শুধু ফোন নম্বর যথেষ্ট নয়।
- AI: provider key শুধুমাত্র Supabase Edge Function/server environment secret-এ রাখবে; browser `VITE_` variable-এ নয়।
- Payments: Razorpay/অনুমোদিত provider merchant onboarding, server-side order creation, webhook signature verification ও refund handling লাগবে। `payments` table শুধু foundation; এটি payment collect করে না।
- Never ask users for OTP, PIN, UPI PIN, card details or passwords.

## F. ২১টি মডিউলের backend status
All modules have frontend discovery cards. `module_records` provides a secure owner-scoped base for records. Each module still needs a typed workflow, validation, storage rules, server functions and tests before claiming live functionality. Suggested slugs: `bengal-assist`, `skill-swap`, `proofly`, `need-radar`, `clone-craft`, `time-capsule`, `lost-link`, `reverse-world`, `what-if`, `dream-map`, `parallel-me`, `object-iq`, `then-and-now`, `bill-bachao`, `scam-lens`, `refund-radar`, `khojlo`, `line-free`, `again-bazar`, `form-rakshak`, `smart-services`.

## G. Security and launch checklist
- RLS enabled and tested with two separate user accounts.
- No service_role key or payment/AI secret in frontend or GitHub.
- Admin assignment only from trusted dashboard/SQL.
- Validate uploads, file size/type, rate-limit public forms, add spam protection.
- Add privacy policy, terms, refund policy, grievance/contact details and consent before collecting personal data.
- Test mobile layout, keyboard, accessibility, slow network and error states.
- Add backups, monitoring and incident process.

## H. Existing repository safety
Keep `.github/workflows/domain-watch.yml`. Do not replace DNS or custom domain settings. Do not delete old files until the new deployment is verified.
