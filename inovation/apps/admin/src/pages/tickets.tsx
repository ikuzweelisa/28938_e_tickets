import { useState, type FormEvent } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { api, formatDateTime, formatFare } from '../lib/api';
import { EmptyMessage, ErrorMessage, Field, LoadingMessage, PageHeader, Panel, RefreshButton, TicketCard, buttonClassName, inputClassName, toast } from '@eticket/ui';

export default function TicketsPage() {
  const queryClient = useQueryClient();
  const tickets = useQuery({ queryKey: ['tickets'], queryFn: api.tickets });
  const trips = useQuery({ queryKey: ['trips'], queryFn: api.trips });
  const [tripId, setTripId] = useState('');
  const [customerName, setCustomerName] = useState('');
  const [ticketId, setTicketId] = useState<string | null>(null);
  const selected = useQuery({
    queryKey: ['ticket', ticketId],
    queryFn: () => api.ticket(ticketId!),
    enabled: ticketId !== null,
  });
  const booking = useMutation({
    mutationFn: api.bookOnline,
    onSuccess: async (result) => {
      toast.success(`Ticket ${result.ticketId} was issued.`);
      setTicketId(result.ticketId);
      setTripId('');
      setCustomerName('');
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: ['tickets'] }),
        queryClient.invalidateQueries({ queryKey: ['trips'] }),
      ]);
    },
    onError: (error: Error) => {
      toast.error(error.message);
    },
  });

  function submitBooking(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setTicketId(null);
    booking.reset();
    booking.mutate({ tripId: Number(tripId), customerName: customerName.trim() });
  }

  return (
    <div>
      <PageHeader
        title="Tickets"
        description="Review issued tickets and create an online booking."
        action={(
          <RefreshButton
            onClick={() =>
              void Promise.all([
                tickets.refetch(),
                trips.refetch(),
                ...(ticketId ? [selected.refetch()] : []),
              ])
            }
            refreshing={tickets.isFetching || trips.isFetching || selected.isFetching}
          />
        )}
      />
      <div className="grid items-start gap-5 xl:grid-cols-[minmax(0,1.55fr)_minmax(280px,0.8fr)]">
        <Panel title="Issued tickets" description="Ticket details from the read-only ticket view">
          {tickets.error ? <ErrorMessage message={tickets.error.message} /> : null}
          {tickets.isLoading ? <LoadingMessage /> : null}
          {tickets.data?.length === 0 ? <EmptyMessage>No tickets have been issued yet.</EmptyMessage> : null}
          {tickets.data && tickets.data.length > 0 ? (
            <div role="region" aria-label="Issued tickets table" tabIndex={0} className="overflow-x-auto focus-visible:outline-2 focus-visible:outline-primary">
              <table className="w-full min-w-[760px] text-left text-sm">
                <thead className="text-xs text-muted-foreground"><tr className="border-b border-border"><th className="pb-3 pr-4 font-medium">Ticket</th><th className="pb-3 pr-4 font-medium">Passenger</th><th className="pb-3 pr-4 font-medium">Route</th><th className="pb-3 pr-4 font-medium">Departure</th><th className="pb-3 text-right font-medium">Fare (RWF)</th></tr></thead>
                <tbody>{tickets.data.map((ticket) => (
                  <tr key={ticket.TICKET_ID} className="border-b border-border last:border-0">
                    <td className="py-3 pr-4">
                      <button type="button" onClick={() => setTicketId(ticket.TICKET_ID)} className="font-mono text-xs text-primary underline">{ticket.TICKET_ID}</button>
                    </td>
                    <td className="py-3 pr-4 text-foreground">{ticket.CUSTOMER_NAME}</td>
                    <td className="py-3 pr-4">{ticket.ORIGIN} to {ticket.DESTINATION}</td>
                    <td className="py-3 pr-4 text-muted-foreground">{formatDateTime(ticket.DEPARTURE_TIME)}</td>
                    <td className="py-3 text-right tabular-nums">{formatFare(ticket.FARE_RWF)}</td>
                  </tr>
                ))}</tbody>
              </table>
            </div>
          ) : null}
        </Panel>

        <div className="space-y-5">
        <Panel title="Book online" description="The database decides whether the booking can be completed.">
          <form onSubmit={submitBooking} className="space-y-4">
            <Field label="Passenger name">
              <input required value={customerName} onChange={(event) => setCustomerName(event.target.value)} placeholder="Full name" className={inputClassName} />
            </Field>
            <Field label="Trip">
              <select required value={tripId} onChange={(event) => setTripId(event.target.value)} className={inputClassName}>
                <option value="">Select a trip</option>
                {trips.data?.map((trip) => <option key={trip.TRIP_ID} value={trip.TRIP_ID}>#{trip.TRIP_ID} · {trip.ROUTE_NAME} · {formatDateTime(trip.DEPARTURE_TIME)}</option>)}
              </select>
            </Field>
            {trips.error ? <ErrorMessage message={trips.error.message} /> : null}
            {trips.data?.length === 0 ? <EmptyMessage>No trips are available for booking.</EmptyMessage> : null}
            <button type="submit" disabled={booking.isPending || !trips.data?.length} className={`${buttonClassName} w-full`}>
              {booking.isPending ? 'Booking...' : 'Book ticket'}
            </button>
          </form>
        </Panel>
        {ticketId ? (
          <Panel title="Ticket" description="Select a ticket number in the table to view it.">
            {selected.error ? <ErrorMessage message={selected.error.message} /> : null}
            {selected.isLoading ? <LoadingMessage /> : null}
            {selected.data ? <TicketCard ticket={selected.data} /> : null}
          </Panel>
        ) : null}
        </div>
      </div>
    </div>
  );
}
