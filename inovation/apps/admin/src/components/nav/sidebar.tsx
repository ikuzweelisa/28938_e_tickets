import { NavElements } from './items';
import { Logo } from './logo';

export function Sidebar() {
  return (
    <aside className="hidden h-svh w-64 shrink-0 flex-col border-r border-border bg-card text-foreground md:flex">
      <div className="flex h-16 items-center border-b border-border px-4">
        <Logo />
      </div>
      <div className="min-h-0 flex-1 overflow-auto">
        <NavElements />
      </div>
      <div className="p-3">
        <div className="border border-border bg-background px-3 py-3">
          <p className="text-xs font-medium text-foreground">Intercity bus ticketing</p>
          <p className="mt-1 text-xs text-muted-foreground">AUCA · Wednesday Group C</p>
        </div>
      </div>
    </aside>
  );
}
