import Link from 'next/link';
import type { ReactNode } from 'react';

import { copy } from '@/lib/content';
import { localizedPath, pageSlugs, type Locale, type PageSlug } from '@/lib/site';

type SiteHeaderProps = {
  locale: Locale;
  currentPage: PageSlug;
};

const navigationPages = [
  'about',
  'faq',
  'terms',
  'privacy-policy',
  'rights-and-responsibilities',
] as const;

export function SiteHeader({ locale, currentPage }: SiteHeaderProps) {
  const text = copy[locale];
  const otherLocale = locale === 'vi' ? 'en' : 'vi';

  return (
    <>
      <div className="preview-notice" role="status">
        {text.previewNotice}
      </div>
      <header className="site-header">
        <div className="site-header__inner">
          <Link
            className="brand"
            href={localizedPath(locale, 'home')}
            aria-label={locale === 'vi' ? 'Thức Tỉnh — trang chủ' : 'Thức Tỉnh — home'}
          >
            <span className="brand__mark" aria-hidden="true">T</span>
            <span className="brand__copy">
              <span className="brand__name">Thức Tỉnh</span>
              <span className="brand__tagline">{text.brandTagline}</span>
            </span>
          </Link>

          <nav className="desktop-nav" aria-label={locale === 'vi' ? 'Điều hướng chính' : 'Main navigation'}>
            {navigationPages.slice(0, 3).map((page) => (
              <NavLink key={page} locale={locale} page={page} currentPage={currentPage} />
            ))}
            <Link
              className="language-switch"
              href={localizedPath(otherLocale, currentPage)}
              hrefLang={otherLocale}
              lang={otherLocale}
              aria-label={otherLocale === 'en' ? 'Switch to English' : 'Chuyển sang tiếng Việt'}
            >
              {otherLocale === 'en' ? 'EN' : 'VI'}
            </Link>
          </nav>

          <details className="mobile-nav">
            <summary aria-label={locale === 'vi' ? 'Mở điều hướng' : 'Open navigation'}>
              <svg aria-hidden="true" viewBox="0 0 24 24" fill="none">
                <path d="M4 7h16M4 12h16M4 17h16" />
              </svg>
            </summary>
            <nav aria-label={locale === 'vi' ? 'Điều hướng chính' : 'Main navigation'}>
              {navigationPages.map((page) => (
                <NavLink key={page} locale={locale} page={page} currentPage={currentPage} />
              ))}
              <Link
                className="mobile-nav__language"
                href={localizedPath(otherLocale, currentPage)}
                hrefLang={otherLocale}
                lang={otherLocale}
              >
                {otherLocale === 'en' ? 'English' : 'Tiếng Việt'}
              </Link>
            </nav>
          </details>
        </div>
      </header>
    </>
  );
}

function NavLink({
  locale,
  page,
  currentPage,
}: {
  locale: Locale;
  page: Exclude<PageSlug, 'home'>;
  currentPage: PageSlug;
}) {
  return (
    <Link
      className="nav-link"
      href={localizedPath(locale, page)}
      aria-current={currentPage === page ? 'page' : undefined}
    >
      {copy[locale].navigation[page]}
    </Link>
  );
}

export function SiteFooter({ locale }: { locale: Locale }) {
  const text = copy[locale];

  return (
    <footer className="site-footer">
      <div className="site-footer__inner">
        <div className="site-footer__brand">
          <Link className="brand" href={localizedPath(locale, 'home')}>
            <span className="brand__mark" aria-hidden="true">T</span>
            <span className="brand__copy">
              <span className="brand__name">Thức Tỉnh</span>
              <span className="brand__tagline">{text.brandTagline}</span>
            </span>
          </Link>
          <p>{text.footerDescription}</p>
          <p className="site-footer__note">{text.footerLegal}</p>
        </div>

        <nav className="footer-links" aria-label={locale === 'vi' ? 'Thông tin' : 'Information'}>
          {pageSlugs.filter((page) => page !== 'home').map((page) => (
            <Link key={page} href={localizedPath(locale, page)}>
              {text.navigation[page]}
            </Link>
          ))}
        </nav>

        <div className="site-footer__bottom">
          <span>© {new Date().getFullYear()} Thức Tỉnh</span>
          <span>{locale === 'vi' ? 'Được thiết kế nguyên bản.' : 'An original project identity.'}</span>
        </div>
      </div>
    </footer>
  );
}

export function SiteFrame({
  locale,
  currentPage,
  children,
}: {
  locale: Locale;
  currentPage: PageSlug;
  children: ReactNode;
}) {
  const skipLabel = locale === 'vi' ? 'Bỏ qua điều hướng' : 'Skip navigation';

  return (
    <div className="site-root">
      <a className="skip-link" href="#main-content">{skipLabel}</a>
      <SiteHeader locale={locale} currentPage={currentPage} />
      <main id="main-content" tabIndex={-1}>
        {children}
      </main>
      <SiteFooter locale={locale} />
    </div>
  );
}