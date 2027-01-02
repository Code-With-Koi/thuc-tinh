import type { HTMLAttributes, ReactNode } from 'react';

type CardProps = HTMLAttributes<HTMLElement> & {
  children: ReactNode;
};

export function Card({ className = '', children, ...props }: CardProps) {
  return (
    <section
      className={`rounded-2xl border border-outline-variant bg-surface-container ${className}`}
      {...props}
    >
      {children}
    </section>
  );
}