import Link from 'next/link';

import { FaqList } from '@/components/faq-list';
import { ButtonLink } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { copy } from '@/lib/content';
import { localizedPath, type Locale } from '@/lib/site';
import { SystemPanel } from './system-panel';

export function LandingPage({ locale }: { locale: Locale }) {
  const text = copy[locale].home;
  const audienceIntro = locale === 'vi' ? 'THIẾT KẾ CÓ TRÁCH NHIỆM' : 'DESIGNED WITH CARE';

  return (
    <>
      <section className="hero section-wrap">
        <div className="hero__copy">
          <p className="eyebrow"><span className="eyebrow__marker" />{text.eyebrow}</p>
          <h1>{text.title}</h1>
          <p className="hero__description">{text.description}</p>
          <div className="hero__actions">
            <ButtonLink href="#how-it-works">{text.primaryAction}<span aria-hidden="true">↗</span></ButtonLink>
            <ButtonLink href={localizedPath(locale, 'faq')} variant="secondary">{text.secondaryAction}</ButtonLink>
          </div>
          <p className="hero__release-note">
            {locale === 'vi'
              ? 'Chưa có liên kết tải ứng dụng được xác nhận.'
              : 'No approved app download link is available yet.'}
          </p>
        </div>
        <SystemPanel copy={text} />
      </section>

      <section className="process-section section-wrap" id="how-it-works">
        <SectionHeading
          eyebrow={text.processEyebrow}
          title={text.processTitle}
          description={text.processDescription}
        />
        <div className="step-grid">
          {text.steps.map((step) => (
            <Card className="step-card" key={step.number}>
              <span className="step-card__number">{step.number}</span>
              <div className="step-card__line" aria-hidden="true" />
              <h3>{step.title}</h3>
              <p>{step.description}</p>
            </Card>
          ))}
        </div>
      </section>

      <section className="profile-section section-wrap">
        <div className="profile-section__heading">
          <div>
            <p className="eyebrow">{text.statsEyebrow}</p>
            <h2>{text.statsTitle}</h2>
          </div>
          <p className="profile-section__caption">
            {locale === 'vi' ? 'Các chỉ số được tính ở phía máy chủ.' : 'Attributes are calculated server-side.'}
          </p>
        </div>
        <div className="attribute-grid">
          {text.stats.map((stat, index) => (
            <Card className={`attribute-card attribute-card--${index + 1}`} key={stat.code}>
              <span className="attribute-card__code">{stat.code}</span>
              <div>
                <h3>{stat.label}</h3>
                <p>{stat.description}</p>
              </div>
              <span className="attribute-card__arrow" aria-hidden="true">↗</span>
            </Card>
          ))}
        </div>
      </section>

      <section className="feature-section section-wrap">
        <SectionHeading
          eyebrow={text.featuresEyebrow}
          title={text.featuresTitle}
          description={text.featuresDescription}
        />
        <div className="feature-grid">
          {text.features.map((feature, index) => (
            <Card className="feature-card" key={feature.title}>
              <span className="feature-card__index">0{index + 1}</span>
              <div className="feature-card__accent" aria-hidden="true" />
              <h3>{feature.title}</h3>
              <p>{feature.description}</p>
            </Card>
          ))}
        </div>
      </section>

      <section className="audience-section section-wrap" aria-labelledby="audience-title">
        <div className="audience-section__mark" aria-hidden="true">16+</div>
        <div>
          <p className="eyebrow">{audienceIntro}</p>
          <h2 id="audience-title">{text.audienceTitle}</h2>
          <p>{text.audienceDescription}</p>
        </div>
        <Link className="audience-section__link" href={localizedPath(locale, 'rights-and-responsibilities')}>
          {copy[locale].navigation['rights-and-responsibilities']}<span aria-hidden="true">→</span>
        </Link>
      </section>

      <section className="home-faq section-wrap">
        <SectionHeading eyebrow={text.faqEyebrow} title={text.faqTitle} />
        <FaqList items={text.faqs} />
        <Link className="inline-link" href={localizedPath(locale, 'faq')}>
          {text.faqLink}<span aria-hidden="true">→</span>
        </Link>
      </section>
    </>
  );
}

function SectionHeading({
  eyebrow,
  title,
  description,
}: {
  eyebrow: string;
  title: string;
  description?: string;
}) {
  return (
    <div className="section-heading">
      <p className="eyebrow">{eyebrow}</p>
      <h2>{title}</h2>
      {description && <p>{description}</p>}
    </div>
  );
}