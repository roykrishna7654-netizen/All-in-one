# BengalAssist Unified Starter

এই প্যাকেজটি `royk6376-eng/krisnasproject` repository-এর জন্য Vite + React + TypeScript ভিত্তিক GitHub Pages-compatible frontend starter।

## অন্তর্ভুক্ত
- ২১টি মডিউলের responsive homepage, search ও category filter
- Dark navy / blue / purple design
- Founder portrait asset path
- Supabase client placeholder
- Profiles, bookmarks ও activity-এর প্রাথমিক SQL schema এবং RLS
- GitHub Actions Pages deployment workflow

## সতর্কতা
এটি সম্পূর্ণ ২১টি মডিউলের backend নয়। UI foundation প্রস্তুত; প্রত্যেক মডিউলের বাস্তব workflow, AI, payments, messaging, moderation, notifications ও admin operations পরবর্তী ধাপে implement ও test করতে হবে। GitHub Pages static hosting; server-side API routes চালায় না।

## GitHub-এ আপলোড
1. প্রথমে বর্তমান repository backup/branch করো।
2. ZIP extract করে ফাইলগুলো repository root-এ রাখো।
3. বিদ্যমান `.github/workflows/domain-watch.yml` মুছে ফেলবে না; নতুন workflow-এর সঙ্গে conflict হলে আগে inspect করো।
4. `vite.config.ts`-এ `base: '/krisnasproject/'` আছে—repository নাম বদলালে এটি বদলাতে হবে।
5. GitHub → Settings → Pages → Build and deployment → GitHub Actions নির্বাচন করো।
6. Commit/push to `main`; Actions tab-এ deployment সফল হয়েছে কিনা যাচাই করো।
7. Custom domain `krisnasproject.omnexlab.site` এবং DNS settings অকারণে পরিবর্তন করবে না।

## Local run
`npm install` তারপর `npm run dev`. Production build check: `npm run build`.

## Supabase
Supabase project তৈরি করে SQL Editor-এ `supabase/schema.sql` review করে run করো। `.env.local`-এ `VITE_SUPABASE_URL` এবং `VITE_SUPABASE_ANON_KEY` রাখো। Service-role key কখনো frontend বা GitHub-এ রাখবে না।

## Portrait
তোমার ছবি `public/images/owner-portrait.png` নামে রাখা হয়েছে। Public repository-তে দিলে ছবিটি সবার কাছে দৃশ্যমান হবে।


সম্পূর্ণ Backend/Auth/Database setup-এর জন্য `ALL-IN-ONE-GUIDE-BN.md` পড়ো।
