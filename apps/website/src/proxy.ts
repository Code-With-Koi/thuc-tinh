import { NextResponse, type NextRequest } from 'next/server';

import { legacyRedirects } from './lib/site';

export function proxy(request: NextRequest) {
  const pathname = request.nextUrl.pathname;
  const legacyTarget = legacyRedirects[pathname];

  if (legacyTarget) {
    const redirectUrl = request.nextUrl.clone();
    redirectUrl.pathname = legacyTarget;
    return NextResponse.redirect(redirectUrl, 308);
  }

  if (pathname === '/vi' || pathname.startsWith('/vi/')) {
    if (request.headers.get('x-site-internal-locale') === 'vi') {
      const forwardedHeaders = new Headers(request.headers);
      forwardedHeaders.delete('x-site-internal-locale');
      forwardedHeaders.set('x-site-locale', 'vi');
      return NextResponse.next({ request: { headers: forwardedHeaders } });
    }

    const redirectUrl = request.nextUrl.clone();
    redirectUrl.pathname = pathname.slice(3) || '/';
    return NextResponse.redirect(redirectUrl, 308);
  }

  const locale = pathname === '/en' || pathname.startsWith('/en/') ? 'en' : 'vi';
  const forwardedHeaders = new Headers(request.headers);
  forwardedHeaders.set('x-site-locale', locale);

  if (locale === 'en') {
    return NextResponse.next({ request: { headers: forwardedHeaders } });
  }

  const rewriteUrl = request.nextUrl.clone();
  rewriteUrl.pathname = `/vi${pathname === '/' ? '' : pathname}`;
  forwardedHeaders.set('x-site-internal-locale', 'vi');
  return NextResponse.rewrite(rewriteUrl, { request: { headers: forwardedHeaders } });
}

export const config = {
  matcher: ['/((?!api|_next/static|_next/image|favicon.ico|.*\\..*).*)'],
};