import { CalendarDays } from 'lucide-react';
import { useLocation } from 'react-router-dom';
import { Logo } from './logo';

const pageNames: Record<string, string> = {
  '/': 'Overview',
  '/routes': 'Routes',
  '/trips': 'Trips',
  '/tickets': 'Tickets',
  '/scan': 'Scan ticket',
  '/buses': 'Buses',
  '/companies': 'Companies',
  '/audit-logs': 'Audit log',
};

export function Header() {
  const { pathname } = useLocation();
  const pageName = pageNames[pathname] ?? 'Overview';

  return (
    <header className="flex h-16 shrink-0 items-center justify-between gap-3 border-b border-border bg-card px-4 lg:px-6">
      <div className="flex min-w-0 items-center gap-3">
        <div className="md:hidden"><Logo /></div>
        <p className="hidden truncate text-sm font-medium text-foreground md:block">{pageName}</p>
        <span className="hidden h-4 w-px bg-border sm:block" />
        <p className="hidden text-xs text-muted-foreground sm:block">Ticketing operations</p>
      </div>
      <div className="flex items-center gap-2 text-xs text-muted-foreground">
        <CalendarDays className="size-4" aria-hidden="true" />
        <span>{new Intl.DateTimeFormat('en-RW', { dateStyle: 'long' }).format(new Date())}</span>
      </div>
    </header>
  );
}
