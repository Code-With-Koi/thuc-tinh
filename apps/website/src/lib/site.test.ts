import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';

import {
  alternatePaths,
  legacyRedirects,
  localizedPath,
  pageFromSegments,
} from './site.ts';
import { copy } from './content.ts';

describe('website locale routes', () => {
  it('uses unprefixed Vietnamese paths and /en for English', () => {
    assert.equal(localizedPath('vi', 'home'), '/');
    assert.equal(localizedPath('vi', 'privacy-policy'), '/privacy-policy');
    assert.equal(localizedPath('en', 'home'), '/en');
    assert.equal(localizedPath('en', 'privacy-policy'), '/en/privacy-policy');
  });

  it('maps only known page slugs and returns home for the locale root', () => {
    assert.equal(pageFromSegments(undefined), 'home');
    assert.equal(pageFromSegments([]), 'home');
    assert.equal(pageFromSegments(['rights-and-responsibilities']), 'rights-and-responsibilities');
    assert.equal(pageFromSegments(['unknown']), null);
    assert.equal(pageFromSegments(['about', 'extra']), null);
  });

  it('provides language alternates for the matching page', () => {
    assert.deepEqual(alternatePaths('faq'), {
      vi: '/faq',
      en: '/en/faq',
      'x-default': '/faq',
    });
  });

  it('redirects every previous Vietnamese slug to the new default-locale route', () => {
    assert.deepEqual(Object.values(legacyRedirects), [
      '/about',
      '/terms',
      '/privacy-policy',
      '/rights-and-responsibilities',
      '/faq',
    ]);
    assert.ok(Object.values(legacyRedirects).every((path) => !path.startsWith('/en/')));
  });
});

describe('localized website copy', () => {
  it('provides non-empty Vietnamese and English content for every public page', () => {
    for (const locale of ['vi', 'en'] as const) {
      const localizedCopy = copy[locale];
      assert.ok(localizedCopy.home.title.length > 0);

      for (const page of [
        'about',
        'terms',
        'privacy-policy',
        'rights-and-responsibilities',
        'faq',
      ] as const) {
        const pageCopy = localizedCopy.pages[page];
        assert.ok(pageCopy.title.length > 0, `${locale}/${page} needs a title`);
        assert.ok(pageCopy.description.length > 0, `${locale}/${page} needs a description`);
        assert.ok(pageCopy.intro.length > 0, `${locale}/${page} needs an introduction`);
      }

      assert.match(localizedCopy.pages.faq.faqs?.[0]?.question ?? '', /.+/);
    }

    assert.match(copy.vi.pages.terms.intro, /BẢN NHÁP/);
    assert.match(copy.en.pages.terms.intro, /DRAFT/);
    assert.match(copy.vi.pages['privacy-policy'].intro, /BẢN NHÁP/);
    assert.match(copy.en.pages['privacy-policy'].intro, /DRAFT/);
  });
});

describe('semantic color tokens', () => {
  it('mirror the approved Flutter palette and meet WCAG AA text contrast', () => {
    const css = readFileSync(new URL('../app/[locale]/globals.css', import.meta.url), 'utf8');
    const lightBlock = css.match(/:root\s*\{([\s\S]*?)\n\}/)?.[1];
    const darkBlock = css.match(/@media \(prefers-color-scheme: dark\)\s*\{\s*:root\s*\{([\s\S]*?)\n  \}\s*\}/)?.[1];

    assert.ok(lightBlock);
    assert.ok(darkBlock);

    const light = parseTokens(lightBlock);
    const dark = parseTokens(darkBlock);
    assert.equal(light.primary, '#174ea6');
    assert.equal(light.background, '#f4f7fc');
    assert.equal(dark.primary, '#8fc7ff');
    assert.equal(dark.background, '#071421');

    for (const tokens of [light, dark]) {
      for (const [foreground, background] of [
        ['on-surface', 'background'],
        ['on-surface-variant', 'background'],
        ['on-surface', 'surface-container'],
        ['on-surface-variant', 'surface-container'],
        ['primary', 'background'],
        ['secondary', 'background'],
        ['tertiary', 'background'],
        ['on-primary', 'primary'],
        ['on-primary-container', 'primary-container'],
      ]) {
        assert.ok(
          contrastRatio(tokens[foreground], tokens[background]) >= 4.5,
          `${foreground} on ${background} must meet 4.5:1`,
        );
      }
    }
  });
});

function parseTokens(block: string): Record<string, string> {
  return Object.fromEntries(
    [...block.matchAll(/--([\w-]+):\s*(#[\da-fA-F]{6});/g)].map(([, name, value]) => [name, value.toLowerCase()]),
  );
}

function contrastRatio(foreground: string | undefined, background: string | undefined): number {
  assert.ok(foreground && background, 'referenced semantic token must be defined');
  const luminance = (color: string) => {
    const channels = color.match(/[\da-f]{2}/gi)?.map((channel) => parseInt(channel, 16) / 255) ?? [];
    const linear = channels.map((channel) => channel <= 0.04045
      ? channel / 12.92
      : ((channel + 0.055) / 1.055) ** 2.4);
    return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2];
  };

  const values = [luminance(foreground), luminance(background)].sort((a, b) => b - a);
  return (values[0] + 0.05) / (values[1] + 0.05);
}