import { useState, type FormEvent } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Plus } from 'lucide-react';
import { api, formatDateTime, formatFare } from '../lib/api';
import { Dialog, EmptyMessage, ErrorMessage, Field, LoadingMessage, LocationSelect, PageHeader, Panel, RefreshButton, buttonClassName, getRouteLocations, inputClassName, secondaryButtonClassName, toast } from '@eticket/ui';

export default function TripsPage() {
  const queryClient = useQueryClient();
  const trips = useQuery({ queryKey: ['trips'], queryFn: api.trips });
  const routes = useQuery({ queryKey: ['routes'], queryFn: api.routes });
  const buses = useQuery({ queryKey: ['buses'], queryFn: api.buses });
  const [origin, setOrigin] = useState('');
  const [destination, setDestination] = useState('');
  const { origins, destinations } = getRouteLocations(routes.data, origin);
  const [sortBy, setSortBy] = useState('DEPARTURE');
  const [search, setSearch] = useState<{ origin: string; destination: string; sortBy: string } | null>(null);
  const searchResults = useQuery({
    queryKey: ['trip-search', search],
    queryFn: () => api.searchTrips(search!.origin, search!.destination, search!.sortBy),
    enabled: search !== null,
  });
  const [dialogOpen, setDialogOpen] = useState(false);
  const [busId, setBusId] = useState('');
  const [routeId, setRouteId] = useState('');
  const [departureTime, setDepartureTime] = useState('');
  const createTrip = useMutation({
    mutationFn: api.createTrip,
    onSuccess: async (result) => {
      toast.success(`Trip ${result.tripId} was scheduled.`);
      setBusId('');
      setRouteId('');
      setDepartureTime('');
      setDialogOpen(false);
      await queryClient.invalidateQueries({ queryKey: ['trips'] });
    },
    onError: (error: Error) => {
      toast.error(error.message);
    },
  });

  function openDialog() {
    createTrip.reset();
    setDialogOpen(true);
  }

  function handleOriginChange(nextOrigin: string) {
    setOrigin(nextOrigin);
    if (destination && !getRouteLocations(routes.data, nextOrigin).destinations.includes(destination)) {
      setDestination('');
    }
  }

  function submitSearch(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setSearch({ origin: origin.trim(), destination: destination.trim(), sortBy });
  }

  function submitTrip(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    createTrip.mutate({
      busId: Number(busId),
      routeId: Number(routeId),
      departureTime,
    });
  }

  const rows = search ? searchResults.data : trips.data;
  const hasRows = Boolean(rows?.length);

  return (
    <div>
      <PageHeader
        title="Trips"
        description="Search departures, review capacity, and schedule a bus on a route."
        action={(
          <div className="flex flex-wrap items-center gap-2">
            <RefreshButton
              onClick={() =>
                void Promise.all([
                  trips.refetch(),
                  routes.refetch(),
                  buses.refetch(),
                  ...(search ? [searchResults.refetch()] : []),
                ])
              }
              refreshing={trips.isFetching || routes.isFetching || buses.isFetching || searchResults.isFetching}
            />
            <button type="button" onClick={openDialog} className={buttonClassName}>
              <Plus className="size-4" aria-hidden="true" />
              Schedule a trip
            </button>
          </div>
        )}
      />

      <div className="space-y-5">
        <Panel title="Find a departure" description="Search uses the database trip search function.">
            <form onSubmit={submitSearch} className="grid gap-3 sm:grid-cols-2 xl:grid-cols-[1fr_1fr_150px_auto] xl:items-end">
              <Field label="Origin">
                <LocationSelect
                  required
                  value={origin}
                  onChange={handleOriginChange}
                  options={origins}
                  loading={routes.isLoading}
                  placeholder="Select origin"
                />
              </Field>
              <Field label="Destination">
                <LocationSelect
                  required
                  value={destination}
                  onChange={setDestination}
                  options={destinations}
                  loading={routes.isLoading}
                  placeholder="Select destination"
                />
              </Field>
              <Field label="Sort by">
                <select value={sortBy} onChange={(event) => setSortBy(event.target.value)} className={inputClassName}>
                  <option value="DEPARTURE">Departure</option>
                  <option value="SEATS">Seats left</option>
                  <option value="FARE">Fare</option>
                </select>
              </Field>
              <button type="submit" className={buttonClassName}>Search trips</button>
            </form>
          </Panel>

          <Panel title={search ? 'Matching departures' : 'Trip schedule'} description={search ? 'Upcoming departures matching this route.' : 'Departure time, route, bus, and remaining seats.'}>
            {search && searchResults.error ? <ErrorMessage message={searchResults.error.message} /> : null}
            {!search && trips.error ? <ErrorMessage message={trips.error.message} /> : null}
            {search && searchResults.isLoading ? <LoadingMessage /> : null}
            {!search && trips.isLoading ? <LoadingMessage /> : null}
            {search && searchResults.data?.length === 0 ? <EmptyMessage>No upcoming departures match that route.</EmptyMessage> : null}
            {!search && trips.data?.length === 0 ? <EmptyMessage>No trips are listed yet.</EmptyMessage> : null}
            {hasRows ? (
              <div role="region" aria-label={search ? 'Trip search results' : 'Scheduled trips table'} tabIndex={0} className="overflow-x-auto focus-visible:outline-2 focus-visible:outline-primary">
                <table className="w-full min-w-[620px] text-left text-sm">
                  <thead className="text-xs text-muted-foreground"><tr className="border-b border-border"><th className="pb-3 pr-4 font-medium">Departure</th><th className="pb-3 pr-4 font-medium">Route</th><th className="pb-3 pr-4 font-medium">Bus</th><th className="pb-3 pr-4 text-right font-medium">Capacity</th><th className="pb-3 text-right font-medium">Load</th></tr></thead>
                  <tbody>{rows!.map((trip) => (
                    <tr key={trip.TRIP_ID} className="border-b border-border last:border-0">
                      <td className="py-3 pr-4">{formatDateTime(trip.DEPARTURE_TIME)}</td>
                      <td className="py-3 pr-4">{'ROUTE_NAME' in trip ? trip.ROUTE_NAME : `${trip.ORIGIN} to ${trip.DESTINATION}`}</td>
                      <td className="py-3 pr-4 text-muted-foreground">{'PLATE_NO' in trip ? trip.PLATE_NO : '—'}</td>
                      <td className="py-3 pr-4 text-right tabular-nums">{'TICKETS_SOLD' in trip && 'SEATS' in trip ? `${trip.TICKETS_SOLD}/${trip.SEATS}` : trip.SEATS_LEFT}</td>
                      <td className="py-3 text-right tabular-nums">{'LOAD_PERCENT' in trip ? `${trip.LOAD_PERCENT}%` : `${trip.SEATS_LEFT} left`}</td>
                    </tr>
                  ))}</tbody>
                </table>
              </div>
            ) : null}
            {search ? <button type="button" className={`${secondaryButtonClassName} mt-4`} onClick={() => setSearch(null)}>Show all trips</button> : null}
          </Panel>
      </div>

      <Dialog
        open={dialogOpen}
        onClose={() => setDialogOpen(false)}
        title="Schedule a trip"
        description="The database validates the bus, route, departure time, and scheduling rules."
      >
        <form onSubmit={submitTrip} className="space-y-4 p-4">
          <Field label="Bus">
            <select required value={busId} onChange={(event) => setBusId(event.target.value)} className={inputClassName}>
              <option value="">{buses.isLoading ? 'Loading buses...' : 'Select a bus'}</option>
              {buses.data?.map((bus) => (
                <option key={bus.BUS_ID} value={bus.BUS_ID}>
                  {bus.PLATE_NO} · {bus.COMPANY_NAME} ({bus.SEATS} seats)
                </option>
              ))}
            </select>
          </Field>
          <Field label="Route">
            <select required value={routeId} onChange={(event) => setRouteId(event.target.value)} className={inputClassName}>
              <option value="">Select a route</option>
              {routes.data?.map((route) => <option key={route.ROUTE_ID} value={route.ROUTE_ID}>{route.ORIGIN} to {route.DESTINATION} · {formatFare(route.FARE_RWF)} RWF</option>)}
            </select>
          </Field>
          <Field label="Departure time">
            <input required type="datetime-local" value={departureTime} onChange={(event) => setDepartureTime(event.target.value)} className={inputClassName} />
          </Field>
          {buses.error ? <ErrorMessage message={buses.error.message} /> : null}
          {routes.error ? <ErrorMessage message={routes.error.message} /> : null}
          <div className="flex justify-end gap-2">
            <button type="button" onClick={() => setDialogOpen(false)} className={secondaryButtonClassName}>
              Cancel
            </button>
            <button type="submit" disabled={createTrip.isPending || !routes.data?.length || !buses.data?.length} className={buttonClassName}>
              {createTrip.isPending ? 'Scheduling...' : 'Schedule trip'}
            </button>
          </div>
        </form>
      </Dialog>
    </div>
  );
}
