import type { Metadata } from 'next';
import { notFound } from 'next/navigation';

import { InformationPage } from '@/components/information-page';
import { LandingPage } from '@/components/landing-page';
import { SiteFrame } from '@/components/site-shell';
import { copy } from '@/lib/content';
import {
  alternatePaths,
  isLocale,
  localizedPath,
  pageFromSegments,
  type Locale,
  type PageSlug,
} from '@/lib/site';

type RouteParams = Promise<{ locale: string; segments?: string[] }>;

export async function generateMetadata({
  params,
}: {
  params: RouteParams;
}): Promise<Metadata> {
  const { locale: rawLocale, segments } = await params;
  if (!isLocale(rawLocale)) {
    return {};
  }

  const locale: Locale = rawLocale;
  const page = pageFromSegments(segments);
  if (!page) {
    return {};
  }

  const text = copy[locale];
  const title = getPageTitle(locale, page);
  const description = page === 'home' ? text.home.description : text.pages[page].description;

  return {
    title,
    description,
    alternates: {
      canonical: localizedPath(locale, page),
      languages: alternatePaths(page),
    },
    openGraph: {
      title,
      description,
      siteName: 'Thức Tỉnh',
      type: 'website',
      locale: locale === 'vi' ? 'vi_VN' : 'en_US',
    },
  };
}

export default async function WebsitePage({
  params,
}: {
  params: RouteParams;
}) {
  const { locale: rawLocale, segments } = await params;
  if (!isLocale(rawLocale)) {
    notFound();
  }

  const locale: Locale = rawLocale;
  const page = pageFromSegments(segments);
  if (!page) {
    notFound();
  }

  const content = page === 'home'
    ? <LandingPage locale={locale} />
    : <InformationPage
        locale={locale}
        page={page as Exclude<PageSlug, 'home'>}
        content={copy[locale].pages[page as Exclude<PageSlug, 'home'>]}
      />;

  return <SiteFrame locale={locale} currentPage={page}>{content}</SiteFrame>;
}

function getPageTitle(locale: Locale, page: PageSlug): string {
  if (page !== 'home') {
    return copy[locale].pages[page].title;
  }

  return locale === 'vi'
    ? 'Nhiệm vụ đời thực, tiến trình RPG'
    : 'Real-life quests, RPG progress';
}