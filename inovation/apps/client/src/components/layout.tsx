import { CalendarDays, Map, Ticket } from 'lucide-react';
import { Link, NavLink, Outlet, useLocation } from 'react-router-dom';
import { BrandMark } from '@eticket/ui';

const pageNames: Record<string, string> = {
  '/': 'Book a trip',
  '/book': 'Book a trip',
  '/find-ticket': 'Find my ticket',
};

const items = [
  { title: 'Book a trip', url: '/', icon: Map },
  { title: 'Find my ticket', url: '/find-ticket', icon: Ticket },
];

function Navigation({ compact = false }: { compact?: boolean }) {
  return (
    <nav aria-label="Passenger navigation" className={compact ? 'px-2' : 'p-2'}>
      {!compact ? <p className="flex h-8 items-center px-2 text-xs font-medium text-muted-foreground">Passenger portal</p> : null}
      <ul className={compact ? 'grid grid-cols-2 gap-1 py-1' : 'flex w-full flex-col gap-1'}>
        {items.map(({ title, url, icon: Icon }) => (
          <li key={title} className="relative">
            <NavLink
              to={url}
              end={url === '/'}
              className={({ isActive }) => [
                'flex h-10 items-center gap-2 px-3 text-sm text-muted-foreground outline-none hover:bg-muted/60 hover:text-foreground focus-visible:outline-2 focus-visible:outline-primary [&_svg]:size-4 [&_svg]:shrink-0',
                isActive ? 'bg-primary/15 font-medium text-primary before:absolute before:inset-y-0 before:left-0 before:w-0.5 before:bg-primary' : '',
                compact ? 'h-9 px-2' : '',
              ].join(' ')}
            >
              <Icon strokeWidth={1.8} aria-hidden="true" />
              <span>{title}</span>
            </NavLink>
          </li>
        ))}
      </ul>
    </nav>
  );
}

function Sidebar() {
  return (
    <aside className="hidden h-svh w-64 shrink-0 flex-col border-r border-border bg-card text-foreground md:flex">
      <div className="flex h-16 items-center border-b border-border px-4">
        <Link to="/" aria-label="E-ticket home" className="focus-visible:outline-2 focus-visible:outline-primary">
          <BrandMark />
        </Link>
      </div>
      <div className="min-h-0 flex-1 overflow-auto">
        <Navigation />
      </div>
      <div className="p-3">
        <div className="border border-border bg-background px-3 py-3">
          <p className="text-xs font-medium text-foreground">Intercity bus ticketing</p>
          <p className="mt-1 text-xs text-muted-foreground">Passenger portal</p>
        </div>
      </div>
    </aside>
  );
}

function Header() {
  const { pathname } = useLocation();
  const pageName = pageNames[pathname] ?? 'Passenger portal';

  return (
    <header className="flex h-16 shrink-0 items-center justify-between gap-3 border-b border-border bg-card px-4 lg:px-6">
      <div className="flex min-w-0 items-center gap-3">
        <Link to="/" aria-label="E-ticket home" className="md:hidden focus-visible:outline-2 focus-visible:outline-primary">
          <BrandMark />
        </Link>
        <p className="hidden truncate text-sm font-medium text-foreground md:block">{pageName}</p>
        <span className="hidden h-4 w-px bg-border sm:block" />
        <p className="hidden text-xs text-muted-foreground sm:block">Passenger portal</p>
      </div>
      <div className="flex items-center gap-2 text-xs text-muted-foreground">
        <CalendarDays className="size-4" aria-hidden="true" />
        <span>{new Intl.DateTimeFormat('en-RW', { dateStyle: 'medium' }).format(new Date())}</span>
      </div>
    </header>
  );
}

export function ClientLayout() {
  return (
    <div className="flex min-h-svh w-full bg-background">
      <Sidebar />
      <div className="flex min-w-0 flex-1 flex-col bg-background">
        <Header />
        <div className="border-b border-border bg-card md:hidden">
          <Navigation compact />
        </div>
        <main className="mx-auto w-full max-w-[1344px] flex-1 bg-muted/50 px-3 py-5 sm:px-6 sm:py-7 lg:px-8">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
