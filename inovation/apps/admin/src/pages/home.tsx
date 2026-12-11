import { Link } from 'react-router-dom';
import { ArrowRight, BusFront, Map, TicketCheck } from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import { useQuery } from '@tanstack/react-query';
import { api, formatDateTime, formatFare } from '../lib/api';
import { EmptyMessage, ErrorMessage, LoadingMessage, PageHeader, Panel } from '@eticket/ui';

function Metric({ label, value, note, icon: Icon }: { label: string; value: string; note: string; icon: LucideIcon }) {
  return (
    <div className="border border-border bg-card p-4">
      <div className="flex items-start justify-between gap-3">
        <p className="text-sm text-muted-foreground">{label}</p>
        <Icon className="size-4 text-primary" strokeWidth={1.8} aria-hidden="true" />
      </div>
      <p className="mt-5 text-3xl font-semibold tracking-tight text-foreground">{value}</p>
      <p className="mt-1 text-xs text-muted-foreground">{note}</p>
    </div>
  );
}

function buildMonthlyRevenue(tickets: readonly { ISSUED_AT: string; FARE_RWF: number }[] | undefined) {
  if (!tickets?.length) return [];

  const totals: Record<string, { label: string; revenue: number; count: number }> = {};
  const formatter = new Intl.DateTimeFormat('en-RW', { month: 'short', year: 'numeric' });

  for (const ticket of tickets) {
    const date = new Date(ticket.ISSUED_AT);
    if (Number.isNaN(date.getTime())) continue;
    const key = `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}`;
    const current = totals[key];
    if (current) {
      current.revenue += ticket.FARE_RWF;
      current.count += 1;
    } else {
      totals[key] = {
        label: formatter.format(date),
        revenue: ticket.FARE_RWF,
        count: 1,
      };
    }
  }

  return Object.entries(totals)
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([key, value]) => ({ key, ...value }));
}

export default function HomePage() {
  const routes = useQuery({ queryKey: ['routes'], queryFn: api.routes });
  const trips = useQuery({ queryKey: ['trips'], queryFn: api.trips });
  const tickets = useQuery({ queryKey: ['tickets'], queryFn: api.tickets });
  const firstError = routes.error ?? trips.error ?? tickets.error;
  const monthlyRevenue = buildMonthlyRevenue(tickets.data);
  const maxRevenue = monthlyRevenue.reduce((max, row) => Math.max(max, row.revenue), 0);
  const totalRevenue = monthlyRevenue.reduce((sum, row) => sum + row.revenue, 0);

  return (
    <div>
      <PageHeader
        title="Operations overview"
        description="A live view of routes, departures, and issued tickets."
        action={(
          <Link to="/trips" className="inline-flex h-10 items-center gap-2 bg-primary px-4 text-sm font-medium text-primary-foreground hover:bg-primary/85 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary">
            View trips <ArrowRight className="size-4" aria-hidden="true" />
          </Link>
        )}
      />

      {firstError ? <div className="mb-5"><ErrorMessage message={firstError.message} /></div> : null}

      <div className="grid gap-3 sm:grid-cols-3">
        <Metric label="Routes" value={routes.data ? String(routes.data.length) : '—'} note="Active city pairs" icon={Map} />
        <Metric label="Trips" value={trips.data ? String(trips.data.length) : '—'} note="In the schedule" icon={BusFront} />
        <Metric label="Tickets issued" value={tickets.data ? String(tickets.data.length) : '—'} note="Recorded bookings" icon={TicketCheck} />
      </div>

      <Panel
        title="Monthly revenue"
        description={tickets.data ? `Total recorded income: ${formatFare(totalRevenue)} RWF` : 'Ticket income by month'}
        className="mt-5"
      >
        {tickets.isLoading ? <LoadingMessage /> : null}
        {!tickets.isLoading && monthlyRevenue.length === 0 ? (
          <EmptyMessage>No ticket revenue recorded yet.</EmptyMessage>
        ) : null}
        {monthlyRevenue.length > 0 ? (
          <div role="region" aria-label="Monthly revenue chart" tabIndex={0} className="overflow-x-auto focus-visible:outline-2 focus-visible:outline-primary">
            <div className="flex min-w-[360px] items-end gap-4 pt-6">
              {monthlyRevenue.map((row) => {
                const barHeight = maxRevenue > 0 ? Math.max(12, Math.round((row.revenue / maxRevenue) * 160)) : 12;
                return (
                  <div key={row.key} className="flex min-w-[88px] flex-1 flex-col items-center gap-2">
                    <span className="text-xs font-medium tabular-nums text-foreground">
                      {formatFare(row.revenue)} RWF
                    </span>
                    <div className="flex h-[168px] w-full items-end border-b border-border px-2">
                      <div
                        className="w-full bg-primary"
                        style={{ height: `${barHeight}px` }}
                        title={`${row.label}: ${formatFare(row.revenue)} RWF (${row.count} tickets)`}
                      />
                    </div>
                    <div className="text-center">
                      <p className="text-xs font-medium text-foreground">{row.label}</p>
                      <p className="text-[11px] tabular-nums text-muted-foreground">{row.count} tickets</p>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        ) : null}
      </Panel>

      <div className="mt-5 grid gap-5 xl:grid-cols-[minmax(0,1.65fr)_minmax(260px,0.8fr)]">
        <Panel title="Trip schedule" description="Departures and remaining capacity">
          {trips.isLoading ? <LoadingMessage /> : null}
          {trips.data?.length === 0 ? <EmptyMessage>No trips are listed yet. Add a trip when a bus and route are available.</EmptyMessage> : null}
          {trips.data && trips.data.length > 0 ? (
            <div role="region" aria-label="Trip schedule table" tabIndex={0} className="overflow-x-auto focus-visible:outline-2 focus-visible:outline-primary">
              <table className="w-full min-w-[560px] text-left text-sm">
                <thead className="text-xs text-muted-foreground">
                  <tr className="border-b border-border">
                    <th className="pb-3 pr-4 font-medium">Departure</th>
                    <th className="pb-3 pr-4 font-medium">Route</th>
                    <th className="pb-3 pr-4 font-medium">Bus</th>
                    <th className="pb-3 text-right font-medium">Seats left</th>
                  </tr>
                </thead>
                <tbody>
                  {trips.data.slice(0, 6).map((trip) => (
                    <tr key={trip.TRIP_ID} className="border-b border-border last:border-0">
                      <td className="py-3 pr-4 text-foreground">{formatDateTime(trip.DEPARTURE_TIME)}</td>
                      <td className="py-3 pr-4 text-foreground">{trip.ROUTE_NAME}</td>
                      <td className="py-3 pr-4 text-muted-foreground">{trip.PLATE_NO}</td>
                      <td className="py-3 text-right tabular-nums text-foreground">{trip.SEATS_LEFT}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          ) : null}
        </Panel>

        <Panel title="Quick actions" description="Common work in the ticket office">
          <div className="flex flex-col divide-y divide-border">
            <Link to="/tickets" className="group flex items-center justify-between gap-3 py-3 first:pt-0 last:pb-0">
              <span><span className="block text-sm font-medium text-foreground">Book a ticket</span><span className="mt-1 block text-xs text-muted-foreground">Issue an online booking</span></span>
              <ArrowRight className="size-4 text-muted-foreground group-hover:text-primary" aria-hidden="true" />
            </Link>
            <Link to="/trips" className="group flex items-center justify-between gap-3 py-3">
              <span><span className="block text-sm font-medium text-foreground">Schedule a trip</span><span className="mt-1 block text-xs text-muted-foreground">Assign a bus and route</span></span>
              <ArrowRight className="size-4 text-muted-foreground group-hover:text-primary" aria-hidden="true" />
            </Link>
            <Link to="/buses" className="group flex items-center justify-between gap-3 py-3 last:pb-0">
              <span><span className="block text-sm font-medium text-foreground">Register a bus</span><span className="mt-1 block text-xs text-muted-foreground">Add a vehicle to the fleet</span></span>
              <ArrowRight className="size-4 text-muted-foreground group-hover:text-primary" aria-hidden="true" />
            </Link>
          </div>
        </Panel>
      </div>
    </div>
  );
}
