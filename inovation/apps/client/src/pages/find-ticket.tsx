import { useState, type FormEvent } from 'react';
import { useQuery } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import { ArrowLeft, Ticket } from 'lucide-react';
import { ErrorMessage, Field, LoadingMessage, PageHeader, Panel, RefreshButton, TicketCard, buttonClassName, inputClassName } from '@eticket/ui';
import { api } from '../api';

export default function FindTicketPage() {
  const [ticketNumber, setTicketNumber] = useState('');
  const [searchId, setSearchId] = useState<string | null>(null);
  const ticket = useQuery({
    queryKey: ['ticket', searchId],
    queryFn: () => api.ticket(searchId!),
    enabled: searchId !== null,
  });

  function findTicket(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setSearchId(ticketNumber.trim());
  }

  return (
    <div className="max-w-3xl">
      <PageHeader
        eyebrow="Passenger portal"
        title="Find my ticket"
        description="Look up a booking with the ticket number you received."
        action={(
          <div className="flex flex-wrap items-center gap-2">
            <RefreshButton
              onClick={() => void ticket.refetch()}
              refreshing={ticket.isFetching}
              disabled={searchId === null}
            />
            <Link to="/" className="inline-flex h-10 items-center gap-2 border border-border bg-background px-4 text-sm font-medium text-foreground hover:bg-muted focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary">
              <ArrowLeft className="size-4" aria-hidden="true" />
              Book a trip
            </Link>
          </div>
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

          {ticket.error ? <ErrorMessage message={ticket.error.message} /> : null}
          {ticket.isLoading ? <LoadingMessage>Looking for your ticket...</LoadingMessage> : null}

          <button type="submit" className={buttonClassName}>Find ticket</button>
        </form>
        {ticket.data ? <div className="mt-5 max-w-sm"><TicketCard ticket={ticket.data} /></div> : null}
      </Panel>
    </div>
  );
}
