import type { InformationPageCopy } from '@/lib/content';
import type { Locale, PageSlug } from '@/lib/site';

import { FaqList } from './faq-list';

export function InformationPage({
  locale,
  page,
  content,
}: {
  locale: Locale;
  page: Exclude<PageSlug, 'home'>;
  content: InformationPageCopy;
}) {
  const sectionEyebrow = locale === 'vi' ? 'THỨC TỈNH · THÔNG TIN' : 'THỨC TỈNH · INFORMATION';
  const isDraft = ['terms', 'privacy-policy', 'rights-and-responsibilities'].includes(page);

  return (
    <article className="information-page section-wrap">
      <header className="information-page__header">
        <p className="eyebrow"><span className="eyebrow__marker" />{sectionEyebrow}</p>
        <h1>{content.title}</h1>
        <p className="information-page__description">{content.description}</p>
      </header>

      {isDraft && (
        <aside className="draft-callout" aria-label={locale === 'vi' ? 'Thông báo bản nháp' : 'Draft notice'}>
          <span className="draft-callout__icon" aria-hidden="true">!</span>
          <div>
            <strong>{locale === 'vi' ? 'Nội dung đang ở dạng bản nháp' : 'Draft content'}</strong>
            <p>{locale === 'vi'
              ? 'Chủ dự án cần rà soát nội dung và đối chiếu với implementation trước khi công bố.'
              : 'The project owner must review this text against the implementation before publication.'}</p>
          </div>
        </aside>
      )}

      <p className="information-page__intro">{content.intro}</p>

      {content.sections.map((section, index) => (
        <section className="prose-section" key={section.title}>
          <span className="prose-section__number">{String(index + 1).padStart(2, '0')}</span>
          <div>
            <h2>{section.title}</h2>
            {section.paragraphs?.map((paragraph) => <p key={paragraph}>{paragraph}</p>)}
            {section.bullets && (
              <ul>
                {section.bullets.map((item) => <li key={item}>{item}</li>)}
              </ul>
            )}
          </div>
        </section>
      ))}

      {content.faqs && <FaqList items={content.faqs} />}
    </article>
  );
}