import type { Metadata } from 'next';

import { isLocale, siteOrigin } from '@/lib/site';
import './globals.css';

export const metadata: Metadata = {
  metadataBase: siteOrigin(),
  title: {
    default: 'Thức Tỉnh — Nhiệm vụ đời thực, tiến trình RPG',
    template: '%s | Thức Tỉnh',
  },
  description: 'Thức Tỉnh kết nối nhiệm vụ đời thực, tiến trình nhân vật và câu chuyện.',
  applicationName: 'Thức Tỉnh',
};

export default async function LocaleLayout({
  children,
  params,
}: Readonly<{
  children: React.ReactNode;
  params: Promise<{ locale: string }>;
}>) {
  const { locale: rawLocale } = await params;
  const locale = isLocale(rawLocale) ? rawLocale : 'vi';

  return (
    <html lang={locale}>
      <body>{children}</body>
    </html>
  );
}