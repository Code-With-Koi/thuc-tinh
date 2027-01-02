# Thức Tỉnh website

Workspace Next.js tĩnh/server-rendered, độc lập với Flutter và Supabase.

## Local development

Requires Node.js `24.13.0` and npm `11.6.2`.

```powershell
npm ci
npm run dev
```

Run checks with `npm test`, `npm run typecheck`, `npm run lint`, and `npm run build`.

Vietnamese is the default locale at unprefixed paths. English uses `/en`; both locales share English slugs. Copy on legal, privacy, and rights pages is intentionally marked as a draft pending owner review. The site origin, store links, support contact, hosting disclosure, and WebView integration remain unconfigured; do not publish or connect the app until their release gates are satisfied.

Set `NEXT_PUBLIC_SITE_URL` to the approved HTTPS origin before the production build. It is intentionally blank in `.env.example` until the owner selects a domain.