export const focusClass =
  'focus-visible:outline-2 focus-visible:outline-offset-3 focus-visible:outline-accent';

export const linkClass = `text-accent underline underline-offset-3 hover:decoration-2 ${focusClass}`;

export const paragraphClass = 'my-3 max-w-[66ch] text-pretty';

export const literalCodeClass =
  'rounded bg-panel px-1 py-0.5 font-mono text-[0.92em] text-ink wrap-anywhere';

export const topSectionClass = 'mt-10 border-t border-line pt-9 [&>header:first-child_h2]:mt-0';

export const exampleClass =
  'grid min-w-0 items-start gap-x-8 @min-[56rem]:grid-cols-[minmax(0,2fr)_minmax(0,3fr)] @min-[56rem]:[&>figure]:mt-0';

export const stepsClass =
  'my-3 max-w-[66ch] list-decimal space-y-2 pl-5 marker:font-semibold marker:text-accent';

export const subheadingClass = 'mt-6 mb-2 text-base/6 font-semibold tracking-tight';
