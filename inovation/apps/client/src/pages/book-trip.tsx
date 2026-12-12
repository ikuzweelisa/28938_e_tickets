import { useState, type FormEvent } from 'react';
import { useMutation, useQuery } from '@tanstack/react-query';
import { ArrowLeftRight, Search } from 'lucide-react';
import { EmptyMessage, ErrorMessage, Field, LoadingMessage, LocationSelect, PageHeader, Panel, RefreshButton, TicketCard, buttonClassName, getRouteLocations, inputClassName, toast } from '@eticket/ui';
import { api, type TripSearchResult } from '../api';

function matches(departureTime: string, date: string, period: string) {
  const value = new Date(departureTime);
  const hour = value.getHours();
  const current = hour < 12 ? 'MORNING' : hour < 17 ? 'AFTERNOON' : 'EVENING';
  // en-CA formats a date as YYYY-MM-DD, the same as a date input
  return value.toLocaleDateString('en-CA') === date && (period === 'ANY' || period === current);
}

export default function BookTripPage() {
  const [origin, setOrigin] = useState('');
  const [destination, setDestination] = useState('');
  const [travelDate, setTravelDate] = useState('');
  const [departure, setDeparture] = useState('ANY');
  const [search, setSearch] = useState<{ origin: string; destination: string; date: string; period: string } | null>(null);
  const [tripId, setTripId] = useState<number | null>(null);
  const [customerName, setCustomerName] = useState('');
  const routes = useQuery({ queryKey: ['routes'], queryFn: api.routes });
  const { origins, destinations } = getRouteLocations(routes.data, origin);
  const defaultTrips = useQuery({
    queryKey: ['trips'],
    queryFn: api.trips,
    enabled: search === null,
  });
  const trips = useQuery({
    queryKey: ['trip-search', search?.origin, search?.destination],
    queryFn: () => api.searchTrips(search!.origin, search!.destination),
    enabled: search !== null,
  });
  const booking = useMutation({
    mutationFn: api.bookOnline,
    onSuccess: (result) => {
      toast.success(`Ticket ${result.ticketId} was issued.`);
      setCustomerName('');
      void defaultTrips.refetch();
      void trips.refetch();
    },
    onError: (error: Error) => {
      toast.error(error.message);
    },
  });
  const ticket = useQuery({
    queryKey: ['ticket', booking.data?.ticketId],
    queryFn: () => api.ticket(booking.data!.ticketId),
    enabled: booking.data !== undefined,
  });

  const routeByName: Record<string, { origin: string; destination: string; fare: number }> = {};
  for (const route of routes.data ?? []) {
    routeByName[`${route.ORIGIN} - ${route.DESTINATION}`] = {
      origin: route.ORIGIN,
      destination: route.DESTINATION,
      fare: route.FARE_RWF,
    };
  }

  const now = Date.now();
  const defaultResults: TripSearchResult[] | undefined = defaultTrips.data
    ?.filter((trip) => trip.SEATS_LEFT > 0 && new Date(trip.DEPARTURE_TIME).getTime() > now)
    .map((trip) => {
      const matched = routeByName[trip.ROUTE_NAME];
      const [fallbackOrigin = trip.ROUTE_NAME, fallbackDestination = ''] = trip.ROUTE_NAME.split(' - ');
      return {
        TRIP_ID: trip.TRIP_ID,
        ORIGIN: matched?.origin ?? fallbackOrigin,
        DESTINATION: matched?.destination ?? fallbackDestination,
        DEPARTURE_TIME: trip.DEPARTURE_TIME,
        FARE: matched?.fare ?? 0,
        SEATS_LEFT: trip.SEATS_LEFT,
      };
    });

  const results = search
    ? trips.data?.filter((trip) => matches(trip.DEPARTURE_TIME, search.date, search.period))
    : defaultResults;
  const activeError = search ? trips.error : defaultTrips.error;
  const isLoadingTrips = search ? trips.isLoading : defaultTrips.isLoading;

  function searchTrips(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setSearch({ origin: origin.trim(), destination: destination.trim(), date: travelDate, period: departure });
    setTripId(null);
    booking.reset();
  }

  function handleOriginChange(nextOrigin: string) {
    setOrigin(nextOrigin);
    if (destination && !getRouteLocations(routes.data, nextOrigin).destinations.includes(destination)) {
      setDestination('');
    }
  }

  function swapRoute() {
    const nextOrigin = origins.includes(destination) ? destination : '';
    const nextDestination =
      nextOrigin && getRouteLocations(routes.data, nextOrigin).destinations.includes(origin) ? origin : '';
    setOrigin(nextOrigin);
    setDestination(nextDestination);
  }

  function bookTrip(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    booking.mutate({ tripId: tripId!, customerName: customerName.trim() });
  }

  return (
    <div>
      <PageHeader
        eyebrow="Passenger portal"
        title="Where are you headed?"
        description="Search intercity departures and choose a trip that works for you."
        action={(
          <RefreshButton
            onClick={() =>
              void Promise.all([
                routes.refetch(),
                search ? trips.refetch() : defaultTrips.refetch(),
              ])
            }
            refreshing={routes.isFetching || (search ? trips.isFetching : defaultTrips.isFetching)}
          />
        )}
      />

      <Panel title="Find your trip" description="Choose your route and travel date to see available departures.">
        <form onSubmit={searchTrips} className="grid items-end gap-3 sm:grid-cols-2 xl:grid-cols-[minmax(0,1fr)_auto_minmax(0,1fr)_minmax(180px,0.9fr)_minmax(150px,0.8fr)_auto]">
          <Field label="From">
            <LocationSelect
              required
              value={origin}
              onChange={handleOriginChange}
              options={origins}
              loading={routes.isLoading}
              placeholder="Select origin"
            />
          </Field>

          <button
            type="button"
            onClick={swapRoute}
            aria-label="Swap origin and destination"
            className="hidden size-10 items-center justify-center border border-border bg-background text-muted-foreground hover:bg-muted focus-visible:outline-2 focus-visible:outline-primary xl:flex"
          >
            <ArrowLeftRight className="size-4" aria-hidden="true" />
          </button>

          <Field label="To">
            <LocationSelect
              required
              value={destination}
              onChange={setDestination}
              options={destinations}
              loading={routes.isLoading}
              placeholder="Select destination"
            />
          </Field>

          <Field label="Travel date">
            <input required type="date" value={travelDate} onChange={(event) => setTravelDate(event.target.value)} className={inputClassName} />
          </Field>

          <Field label="Departure">
            <select value={departure} onChange={(event) => setDeparture(event.target.value)} className={inputClassName}>
              <option value="ANY">Any time</option>
              <option value="MORNING">Morning</option>
              <option value="AFTERNOON">Afternoon</option>
              <option value="EVENING">Evening</option>
            </select>
          </Field>

          <button type="submit" className={`${buttonClassName} w-full sm:col-span-2 xl:col-span-1`}>
            <Search className="size-4" aria-hidden="true" />
            Search trips
          </button>
        </form>
        {routes.error ? <div className="mt-3"><ErrorMessage message={routes.error.message} /></div> : null}
      </Panel>

      <section className="mt-7" aria-labelledby="available-trips-title">
        <div className="mb-4 flex flex-col gap-1 border-b border-border pb-4 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p className="mb-1 text-xs font-medium uppercase tracking-[0.16em] text-primary">Trip options</p>
            <h2 id="available-trips-title" className="text-xl font-semibold tracking-tight text-foreground">Available trips</h2>
          </div>
          <p className="text-sm text-muted-foreground">Live departures only</p>
        </div>

        {activeError ? <ErrorMessage message={activeError.message} /> : null}
        {isLoadingTrips ? <LoadingMessage>Loading available trips...</LoadingMessage> : null}
        {!isLoadingTrips && results?.length === 0 ? (
          <EmptyMessage>
            {search ? 'No departures match that route and date.' : 'No upcoming departures are available right now.'}
          </EmptyMessage>
        ) : null}

        <ul className="space-y-2">
          {results?.map((trip) => (
            <li key={trip.TRIP_ID} className="flex flex-wrap items-center justify-between gap-3 border border-border bg-card px-4 py-3 text-sm">
              <span className="text-foreground">{trip.ORIGIN} to {trip.DESTINATION}</span>
              <span className="text-muted-foreground">{new Intl.DateTimeFormat('en-RW', { dateStyle: 'medium', timeStyle: 'short' }).format(new Date(trip.DEPARTURE_TIME))}</span>
              <span className="text-muted-foreground">{trip.SEATS_LEFT} seats left</span>
              <span className="tabular-nums text-foreground">{new Intl.NumberFormat('en-RW').format(trip.FARE)} RWF</span>
              <button type="button" disabled={trip.SEATS_LEFT < 1} onClick={() => { setTripId(trip.TRIP_ID); booking.reset(); }} className={buttonClassName}>
                {tripId === trip.TRIP_ID ? 'Selected' : 'Select'}
              </button>
            </li>
          ))}
        </ul>

        {tripId !== null ? (
          <Panel title="Book your ticket" description={`Trip ${tripId}`} className="mt-5 max-w-sm">
            <form onSubmit={bookTrip} className="space-y-4">
              <Field label="Passenger name">
                <input required value={customerName} onChange={(event) => setCustomerName(event.target.value)} placeholder="Full name" className={inputClassName} />
              </Field>
              <button type="submit" disabled={booking.isPending} className={`${buttonClassName} w-full`}>
                {booking.isPending ? 'Booking...' : 'Book ticket'}
              </button>
            </form>
            {ticket.error ? <ErrorMessage message={ticket.error.message} /> : null}
            {ticket.data ? <div className="mt-4"><TicketCard ticket={ticket.data} /></div> : null}
          </Panel>
        ) : null}
      </section>
    </div>
  );
}
