import { useState, type FormEvent } from 'react';
import { ArrowLeftRight, MapPin, Search } from 'lucide-react';
import { EmptyMessage, Field, InfoMessage, PageHeader, Panel, buttonClassName, inputClassName } from '@eticket/ui';

export default function BookTripPage() {
  const [origin, setOrigin] = useState('');
  const [destination, setDestination] = useState('');
  const [travelDate, setTravelDate] = useState('');
  const [departure, setDeparture] = useState('ANY');
  const [searchStarted, setSearchStarted] = useState(false);

  function searchTrips(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setSearchStarted(true);
  }

  function swapRoute() {
    setOrigin(destination);
    setDestination(origin);
  }

  return (
    <div>
      <PageHeader
        eyebrow="Passenger portal"
        title="Where are you headed?"
        description="Search intercity departures and choose a trip that works for you."
      />

      <Panel title="Find your trip" description="Choose your route and travel date to see available departures.">
        <form onSubmit={searchTrips} className="grid items-end gap-3 sm:grid-cols-2 xl:grid-cols-[minmax(0,1fr)_auto_minmax(0,1fr)_minmax(180px,0.9fr)_minmax(150px,0.8fr)_auto]">
          <Field label="From">
            <span className="relative block">
              <MapPin className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-muted-foreground" aria-hidden="true" />
              <input required value={origin} onChange={(event) => setOrigin(event.target.value)} placeholder="City or station" className={`${inputClassName} pl-9`} />
            </span>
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
            <span className="relative block">
              <MapPin className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-muted-foreground" aria-hidden="true" />
              <input required value={destination} onChange={(event) => setDestination(event.target.value)} placeholder="City or station" className={`${inputClassName} pl-9`} />
            </span>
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
      </Panel>

      <section className="mt-7" aria-labelledby="available-trips-title">
        <div className="mb-4 flex flex-col gap-1 border-b border-border pb-4 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p className="mb-1 text-xs font-medium uppercase tracking-[0.16em] text-primary">Trip options</p>
            <h2 id="available-trips-title" className="text-xl font-semibold tracking-tight text-foreground">Available trips</h2>
          </div>
          <p className="text-sm text-muted-foreground">Live departures only</p>
        </div>

        {searchStarted ? (
          <InfoMessage message="Trip search is not connected yet. No sample departures are shown." />
        ) : (
          <EmptyMessage>Enter your route and travel date to search for current departures.</EmptyMessage>
        )}
      </section>
    </div>
  );
}
