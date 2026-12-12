import type { TicketDetail } from '@eticket/ui';

const API_URL = import.meta.env.VITE_API_URL ?? '/api';

export interface RouteFare {
  ROUTE_ID: number;
  ORIGIN: string;
  DESTINATION: string;
  FARE_RWF: number;
}

export interface TripLoad {
  TRIP_ID: number;
  DEPARTURE_TIME: string;
  PLATE_NO: string;
  ROUTE_NAME: string;
  SEATS: number;
  TICKETS_SOLD: number;
  SEATS_LEFT: number;
  LOAD_PERCENT: number;
}

export interface TripSearchResult {
  TRIP_ID: number;
  ORIGIN: string;
  DESTINATION: string;
  DEPARTURE_TIME: string;
  FARE: number;
  SEATS_LEFT: number;
}

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const response = await fetch(`${API_URL}${path}`, init);
  const body = await response.json().catch(() => null);
  if (!response.ok) {
    const message = body?.message?.message ?? body?.message;
    throw new Error(
      typeof message === 'string' || Array.isArray(message)
        ? String(message)
        : 'Request failed. Check the API connection and try again.',
    );
  }
  return body as T;
}

export const api = {
  routes: () => request<RouteFare[]>('/routes'),
  trips: () => request<TripLoad[]>('/trips'),
  searchTrips: (origin: string, destination: string) =>
    request<TripSearchResult[]>(`/trips/search?${new URLSearchParams({ origin, destination })}`),
  ticket: (ticketId: string) => request<TicketDetail>(`/tickets/${encodeURIComponent(ticketId)}`),
  bookOnline: (body: { tripId: number; customerName: string }) =>
    request<{ ticketId: string }>('/tickets/online', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    }),
};
