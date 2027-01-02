export const locales = ['vi', 'en'] as const;

export type Locale = (typeof locales)[number];

export const pageSlugs = [
  'home',
  'about',
  'terms',
  'privacy-policy',
  'rights-and-responsibilities',
  'faq',
] as const;

export type PageSlug = (typeof pageSlugs)[number];

export const legacyRedirects: Record<string, string> = {
  '/thong-tin': '/about',
  '/dieu-khoan': '/terms',
  '/chinh-sach': '/privacy-policy',
  '/quyen-va-nghia-vu': '/rights-and-responsibilities',
  '/cau-hoi-thuong-gap': '/faq',
};

export function isLocale(value: string): value is Locale {
  return locales.includes(value as Locale);
}

export function pageFromSegments(segments: string[] | undefined): PageSlug | null {
  if (!segments || segments.length === 0) {
    return 'home';
  }

  if (segments.length === 1 && pageSlugs.includes(segments[0] as PageSlug)) {
    return segments[0] as PageSlug;
  }

  return null;
}

export function localizedPath(locale: Locale, page: PageSlug): string {
  const suffix = page === 'home' ? '' : `/${page}`;
  return locale === 'en' ? `/en${suffix}` : suffix || '/';
}

export function alternatePaths(page: PageSlug): Record<string, string> {
  return {
    vi: localizedPath('vi', page),
    en: localizedPath('en', page),
    'x-default': localizedPath('vi', page),
  };
}

export function siteOrigin(): URL {
  const configuredOrigin = process.env.NEXT_PUBLIC_SITE_URL;
  return new URL(configuredOrigin || 'http://localhost:3000');
}