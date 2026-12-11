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

export interface TicketDetail {
  TICKET_ID: string;
  ISSUED_AT: string;
  CUSTOMER_NAME: string;
  COMPANY_NAME: string;
  PLATE_NO: string;
  ORIGIN: string;
  DESTINATION: string;
  FARE_RWF: number;
  DEPARTURE_TIME: string;
  CASHIER_NAME: string;
}

export interface Company {
  COMPANY_ID: number;
  COMPANY_NAME: string;
}

export interface Bus {
  BUS_ID: number;
  PLATE_NO: string;
  BUS_TYPE_ID: number;
  TYPE_NAME: string;
  SEATS: number;
  COMPANY_ID: number;
  COMPANY_NAME: string;
}

export interface BusType {
  BUS_TYPE_ID: number;
  TYPE_NAME: string;
  SEATS: number;
}

export interface AuditLogEntry {
  AUDIT_ID: number;
  DB_USER: string;
  OS_USER: string | null;
  CLIENT_HOST: string | null;
  MODULE: string | null;
  ACTION_TIME: string;
  RULE_DATE: string;
  SIMULATED: 'Y' | 'N';
  TABLE_NAME: string;
  OPERATION: string;
  RESULT: 'ALLOWED' | 'DENIED';
  REASON: string | null;
}

interface ApiErrorBody {
  message?: string | string[] | { message?: string };
}

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const response = await fetch(`${API_URL}${path}`, {
    ...init,
    headers: {
      ...(init?.body ? { 'Content-Type': 'application/json' } : {}),
      ...init?.headers,
    },
  });

  const body: unknown = await response.json().catch(() => null);
  if (!response.ok) {
    const errorBody = body as ApiErrorBody | null;
    const message = errorBody?.message;
    const detail = Array.isArray(message)
      ? message.join(', ')
      : typeof message === 'string'
        ? message
        : 'Request failed. Check the API connection and try again.';
    throw new Error(detail);
  }

  return body as T;
}

export const api = {
  routes: () => request<RouteFare[]>('/routes'),
  trips: () => request<TripLoad[]>('/trips'),
  searchTrips: (origin: string, destination: string, sortBy: string) => {
    const params = new URLSearchParams({ origin, destination, sortBy });
    return request<TripSearchResult[]>(`/trips/search?${params.toString()}`);
  },
  tickets: () => request<TicketDetail[]>('/tickets'),
  buses: () => request<Bus[]>('/buses'),
  busTypes: () => request<BusType[]>('/buses/types'),
  companies: () => request<Company[]>('/companies'),
  auditLogs: () => request<AuditLogEntry[]>('/audit-logs'),
  createTrip: (body: { busId: number; routeId: number; departureTime: string }) =>
    request<{ tripId: number }>('/trips', {
      method: 'POST',
      body: JSON.stringify(body),
    }),
  createBus: (body: { plateNo: string; busTypeId: number; companyId: number }) =>
    request<{ busId: number }>('/buses', {
      method: 'POST',
      body: JSON.stringify(body),
    }),
  bookOnline: (body: { tripId: number; customerName: string }) =>
    request<{ ticketId: string }>('/tickets/online', {
      method: 'POST',
      body: JSON.stringify(body),
    }),
};

export function formatDateTime(value: string): string {
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return value;
  return new Intl.DateTimeFormat('en-RW', {
    dateStyle: 'medium',
    timeStyle: 'short',
  }).format(date);
}

export function formatFare(value: number): string {
  return new Intl.NumberFormat('en-RW', { maximumFractionDigits: 0 }).format(value);
}
