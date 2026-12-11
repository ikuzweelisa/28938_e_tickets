import { useState, type FormEvent } from 'react';
import { Link } from 'react-router-dom';
import { ArrowLeft, Ticket } from 'lucide-react';
import { Field, InfoMessage, PageHeader, Panel, buttonClassName, inputClassName } from '@eticket/ui';

export default function FindTicketPage() {
  const [ticketNumber, setTicketNumber] = useState('');
  const [searchStarted, setSearchStarted] = useState(false);

  function findTicket(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setSearchStarted(true);
  }

  return (
    <div className="max-w-3xl">
      <PageHeader
        eyebrow="Passenger portal"
        title="Find my ticket"
        description="Look up a booking with the ticket number you received."
        action={(
          <Link to="/" className="inline-flex h-10 items-center gap-2 border border-border bg-background px-4 text-sm font-medium text-foreground hover:bg-muted focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary">
            <ArrowLeft className="size-4" aria-hidden="true" />
            Book a trip
          </Link>
        )}
      />

      <Panel title="Ticket details" description="Enter the ticket number from your booking confirmation.">
        <form onSubmit={findTicket} className="max-w-xl space-y-4">
          <Field label="Ticket number">
            <span className="relative block">
              <Ticket className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-muted-foreground" aria-hidden="true" />
              <input
                required
                inputMode="numeric"
                autoComplete="off"
                value={ticketNumber}
                onChange={(event) => setTicketNumber(event.target.value)}
                placeholder="Enter your ticket number"
                className={`${inputClassName} pl-9 font-mono`}
              />
            </span>
          </Field>

          {searchStarted ? (
            <InfoMessage message="Ticket lookup is not connected yet. No ticket records have been searched." />
          ) : null}

          <button type="submit" className={buttonClassName}>Find ticket</button>
        </form>
      </Panel>
    </div>
  );
}
