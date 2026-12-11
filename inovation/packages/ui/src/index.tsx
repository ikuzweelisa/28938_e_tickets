import type { ReactNode } from 'react';
import { AlertCircle, CircleCheck, Info } from 'lucide-react';

export function PageHeader({
  title,
  description,
  action,
  eyebrow = 'E-ticket operations',
}: {
  title: string;
  description: string;
  action?: ReactNode;
  eyebrow?: string;
}) {
  return (
    <div className="mb-6 flex flex-col gap-4 border-b border-border pb-5 sm:flex-row sm:items-end sm:justify-between">
      <div>
        <p className="mb-2 text-xs font-medium uppercase tracking-[0.16em] text-primary">{eyebrow}</p>
        <h1 className="text-2xl font-semibold tracking-tight text-foreground">{title}</h1>
        <p className="mt-1 text-sm text-muted-foreground">{description}</p>
      </div>
      {action}
    </div>
  );
}

export function Panel({
  title,
  description,
  children,
  className = '',
}: {
  title: string;
  description?: string;
  children: ReactNode;
  className?: string;
}) {
  return (
    <section className={`min-w-0 border border-border bg-card ${className}`}>
      <div className="border-b border-border px-4 py-3">
        <h2 className="text-sm font-semibold text-foreground">{title}</h2>
        {description ? <p className="mt-1 text-xs text-muted-foreground">{description}</p> : null}
      </div>
      <div className="p-4">{children}</div>
    </section>
  );
}

export function ErrorMessage({ message }: { message: string }) {
  return (
    <div role="alert" className="flex gap-2 border border-red-900/70 bg-red-950/30 px-3 py-3 text-sm text-red-200">
      <AlertCircle className="mt-0.5 size-4 shrink-0" aria-hidden="true" />
      <span>{message}</span>
    </div>
  );
}

export function SuccessMessage({ message }: { message: string }) {
  return (
    <div role="status" className="flex gap-2 border border-primary/40 bg-primary/10 px-3 py-3 text-sm text-foreground">
      <CircleCheck className="mt-0.5 size-4 shrink-0 text-primary" aria-hidden="true" />
      <span>{message}</span>
    </div>
  );
}

export function InfoMessage({ message }: { message: string }) {
  return (
    <div role="status" className="flex gap-2 border border-border bg-muted/50 px-3 py-3 text-sm text-muted-foreground">
      <Info className="mt-0.5 size-4 shrink-0 text-primary" aria-hidden="true" />
      <span>{message}</span>
    </div>
  );
}

export function EmptyMessage({ children }: { children: ReactNode }) {
  return <p className="border border-dashed border-border px-4 py-8 text-center text-sm text-muted-foreground">{children}</p>;
}

export function LoadingMessage({ children = 'Loading records...' }: { children?: ReactNode }) {
  return <p role="status" className="py-8 text-center text-sm text-muted-foreground">{children}</p>;
}

export function Field({
  label,
  children,
}: {
  label: string;
  children: ReactNode;
}) {
  return (
    <label className="flex min-w-0 flex-col gap-1.5 text-sm">
      <span className="font-medium text-foreground">{label}</span>
      {children}
    </label>
  );
}

export function BrandMark({ src = '/logo_light.png' }: { src?: string }) {
  return (
    <span className="block h-12 w-32 shrink-0 overflow-hidden bg-white">
      <img src={src} alt="E-ticket" className="h-full w-full object-cover object-center" />
    </span>
  );
}

export const inputClassName = 'h-10 w-full border border-border bg-background px-3 text-sm text-foreground outline-none placeholder:text-muted-foreground focus:border-primary focus:ring-1 focus:ring-primary';
export const buttonClassName = 'inline-flex h-10 items-center justify-center gap-2 border border-transparent bg-primary px-4 text-sm font-medium text-primary-foreground hover:bg-primary/85 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary disabled:cursor-not-allowed disabled:opacity-50';
export const secondaryButtonClassName = 'inline-flex h-10 items-center justify-center gap-2 border border-border bg-background px-4 text-sm font-medium text-foreground hover:bg-muted focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary disabled:cursor-not-allowed disabled:opacity-50';

export { TicketCard, type TicketDetail } from './ticket-card';
export { LocationSelect, getRouteLocations, type LocationSelectProps } from './location-select';
