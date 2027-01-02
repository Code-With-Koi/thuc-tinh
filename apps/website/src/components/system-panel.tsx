'use client';

import { motion, useReducedMotion } from 'framer-motion';

import type { HomeCopy } from '@/lib/content';

export function SystemPanel({ copy }: { copy: HomeCopy }) {
  const reduceMotion = useReducedMotion();

  return (
    <motion.div
      className="system-panel"
      initial={reduceMotion ? false : { opacity: 0, y: 12 }}
      animate={{ opacity: 1, y: 0 }}
      transition={reduceMotion ? { duration: 0 } : { duration: 0.38, ease: [0.23, 1, 0.32, 1] }}
      role="group"
      aria-label={copy.systemLabel}
    >
      <div className="system-panel__topline">
        <span className="system-panel__symbol" aria-hidden="true">T</span>
        <span className="system-panel__label">{copy.systemLabel}</span>
        <span className="system-panel__status">
          <span className="system-panel__status-dot" aria-hidden="true" />
          {copy.systemStatus}
        </span>
      </div>

      <div className="system-panel__art" aria-hidden="true">
        <span className="system-panel__art-ring system-panel__art-ring--outer" />
        <span className="system-panel__art-ring system-panel__art-ring--inner" />
        <span className="system-panel__art-core" />
        <span className="system-panel__art-node system-panel__art-node--one" />
        <span className="system-panel__art-node system-panel__art-node--two" />
        <span className="system-panel__art-node system-panel__art-node--three" />
        <span className="system-panel__art-cross system-panel__art-cross--one" />
        <span className="system-panel__art-cross system-panel__art-cross--two" />
      </div>

      <div className="system-panel__message">
        <span className="eyebrow">{copy.systemHint}</span>
        <p>{copy.systemMessage}</p>
      </div>
      <div className="system-panel__footer" aria-hidden="true">
        <span>STR</span><span>INT</span><span>FIN</span>
        <span className="system-panel__footer-line" />
        <span>001</span>
      </div>
    </motion.div>
  );
}