import { Link } from 'react-router-dom';
import { ArrowRight, BusFront, Map, TicketCheck } from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import { useQuery } from '@tanstack/react-query';
import { api, formatDateTime } from '../lib/api';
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

export default function HomePage() {
  const routes = useQuery({ queryKey: ['routes'], queryFn: api.routes });
  const trips = useQuery({ queryKey: ['trips'], queryFn: api.trips });
  const tickets = useQuery({ queryKey: ['tickets'], queryFn: api.tickets });
  const firstError = routes.error ?? trips.error ?? tickets.error;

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

      <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-4">
        <Metric label="Routes" value={routes.data ? String(routes.data.length) : '—'} note="Active city pairs" icon={Map} />
        <Metric label="Trips" value={trips.data ? String(trips.data.length) : '—'} note="In the schedule" icon={BusFront} />
        <Metric label="Seats available" value={trips.data ? String(trips.data.reduce((sum, trip) => sum + trip.SEATS_LEFT, 0)) : '—'} note="Across listed trips" icon={BusFront} />
        <Metric label="Tickets issued" value={tickets.data ? String(tickets.data.length) : '—'} note="Recorded bookings" icon={TicketCheck} />
      </div>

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
