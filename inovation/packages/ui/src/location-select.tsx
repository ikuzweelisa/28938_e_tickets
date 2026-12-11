import { MapPin } from 'lucide-react';

export interface LocationSelectProps {
  value: string;
  onChange: (value: string) => void;
  options: string[];
  placeholder?: string;
  loading?: boolean;
  required?: boolean;
  disabled?: boolean;
  showIcon?: boolean;
  ariaLabel?: string;
}

export function LocationSelect({
  value,
  onChange,
  options,
  placeholder = 'Select location',
  loading = false,
  required = false,
  disabled = false,
  showIcon = true,
  ariaLabel,
}: LocationSelectProps) {
  const emptyLabel = loading ? 'Loading locations...' : placeholder;

  return (
    <span className="flex h-10 w-full items-center border border-border bg-background focus-within:border-primary focus-within:ring-1 focus-within:ring-primary">
      {showIcon ? (
        <MapPin
          className="ml-3 size-4 shrink-0 text-muted-foreground"
          aria-hidden="true"
        />
      ) : null}
      <select
        required={required}
        disabled={disabled || loading}
        aria-label={ariaLabel}
        value={value}
        onChange={(event) => onChange(event.target.value)}
        className={`h-full w-full min-w-0 bg-transparent text-sm text-foreground outline-none disabled:cursor-not-allowed disabled:opacity-50 ${showIcon ? 'pl-2 pr-3' : 'px-3'}`}
      >
        <option value="">{emptyLabel}</option>
        {options.map((location) => (
          <option key={location} value={location}>
            {location}
          </option>
        ))}
      </select>
    </span>
  );
}

export function getRouteLocations(
  routes: readonly { ORIGIN: string; DESTINATION: string }[] | undefined,
  selectedOrigin?: string,
) {
  if (!routes?.length) {
    return { origins: [] as string[], destinations: [] as string[] };
  }
  const origins = Array.from(new Set(routes.map((route) => route.ORIGIN))).sort();
  const destinationPool = selectedOrigin
    ? routes.filter((route) => route.ORIGIN === selectedOrigin)
    : routes;
  const destinations = Array.from(new Set(destinationPool.map((route) => route.DESTINATION))).sort();
  return { origins, destinations };
}
