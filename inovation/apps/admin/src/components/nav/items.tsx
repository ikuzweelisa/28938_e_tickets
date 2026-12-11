import { NavLink } from 'react-router-dom';
import { Building2, BusFront, ChartNoAxesColumn, Map, ScanLine, ShieldCheck, Tickets } from 'lucide-react';
import { cn } from '../../lib/cn';

const navData = [
  { title: 'Overview', url: '/', icon: ChartNoAxesColumn },
  { title: 'Routes', url: '/routes', icon: Map },
  { title: 'Trips', url: '/trips', icon: BusFront },
  { title: 'Tickets', url: '/tickets', icon: Tickets },
  { title: 'Scan ticket', url: '/scan', icon: ScanLine },
  { title: 'Buses', url: '/buses', icon: BusFront },
  { title: 'Companies', url: '/companies', icon: Building2 },
  { title: 'Audit log', url: '/audit-logs', icon: ShieldCheck },
];

export function NavElements({ compact = false }: { compact?: boolean }) {
  return (
    <nav aria-label="Main navigation" className={compact ? 'px-2' : 'p-2'}>
      {!compact ? (
        <p className="flex h-8 items-center px-2 text-xs font-medium text-muted-foreground">Workspace</p>
      ) : null}
      <ul className={cn('gap-1 text-sm', compact ? 'grid grid-cols-3 py-1' : 'flex w-full flex-col')}>
        {navData.map(({ title, url, icon: Icon }) => (
          <li key={title} className="relative">
            <NavLink
              to={url}
              end={url === '/'}
              className={({ isActive }) => cn(
                'flex h-10 items-center gap-2 px-3 text-left outline-none hover:bg-muted/60 focus-visible:outline-2 focus-visible:outline-primary [&_svg]:size-4 [&_svg]:shrink-0',
                isActive ? 'bg-primary/15 font-medium text-primary before:absolute before:inset-y-0 before:left-0 before:w-0.5 before:bg-primary' : '',
                compact ? 'h-9 px-3' : '',
              )}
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
