import type { AnchorHTMLAttributes, ReactNode } from 'react';

type ButtonLinkProps = AnchorHTMLAttributes<HTMLAnchorElement> & {
  href: string;
  variant?: 'primary' | 'secondary' | 'text';
  children: ReactNode;
};

const variantClasses = {
  primary: 'bg-primary text-on-primary hover:brightness-110',
  secondary: 'border border-outline-variant bg-surface-container text-on-surface hover:border-primary',
  text: 'text-on-surface-variant hover:text-primary',
};

export function ButtonLink({
  href,
  variant = 'primary',
  className = '',
  children,
  ...props
}: ButtonLinkProps) {
  return (
    <a
      href={href}
      className={`inline-flex min-h-12 items-center justify-center gap-2 rounded-xl px-5 py-3 text-sm font-semibold transition-colors focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary ${variantClasses[variant]} ${className}`}
      {...props}
    >
      {children}
    </a>
  );
}