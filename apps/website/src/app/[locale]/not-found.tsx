import { headers } from 'next/headers';
import Link from 'next/link';

import { SiteFrame } from '@/components/site-shell';
import { copy } from '@/lib/content';
import { localizedPath, type Locale } from '@/lib/site';

export default async function NotFound() {
  const requestHeaders = await headers();
  const locale: Locale = requestHeaders.get('x-site-locale') === 'en' ? 'en' : 'vi';
  const text = copy[locale].notFound;

  return (
    <SiteFrame locale={locale} currentPage="home">
      <section className="not-found section-wrap">
        <p className="eyebrow">ERROR · 404</p>
        <h1>{text.title}</h1>
        <p>{text.description}</p>
        <Link className="inline-link" href={localizedPath(locale, 'home')}>
          {text.homeAction}<span aria-hidden="true">→</span>
        </Link>
      </section>
    </SiteFrame>
  );
}