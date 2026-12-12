import { Link } from 'react-router-dom';
import { ArrowRight } from 'lucide-react';
import { useQuery } from '@tanstack/react-query';
import { EmptyMessage, ErrorMessage, LoadingMessage, PageHeader, Panel, RefreshButton } from '@eticket/ui';
import { api, formatFare } from '../lib/api';

export default function RoutesPage() {
  const routes = useQuery({ queryKey: ['routes'], queryFn: api.routes });

  return (
    <div>
      <PageHeader
        title="Routes"
        description="Route pairs and their current ticket fares."
        action={(
          <div className="flex flex-wrap items-center gap-2">
            <RefreshButton onClick={() => void routes.refetch()} refreshing={routes.isFetching} />
            <Link to="/trips" className="inline-flex h-10 items-center gap-2 border border-border bg-background px-4 text-sm font-medium text-foreground hover:bg-muted focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary">
              Browse trips <ArrowRight className="size-4" aria-hidden="true" />
            </Link>
          </div>
        )}
      />
      {routes.error ? <div className="mb-5"><ErrorMessage message={routes.error.message} /></div> : null}
      <Panel title="Route fares" description="Read from the current route fare view">
        {routes.isLoading ? <LoadingMessage /> : null}
        {routes.data?.length === 0 ? <EmptyMessage>No routes are available yet.</EmptyMessage> : null}
        {routes.data && routes.data.length > 0 ? (
          <div role="region" aria-label="Route fares table" tabIndex={0} className="overflow-x-auto focus-visible:outline-2 focus-visible:outline-primary">
            <table className="w-full min-w-[480px] text-left text-sm">
              <thead className="text-xs text-muted-foreground">
                <tr className="border-b border-border">
                  <th className="pb-3 pr-4 font-medium">Origin</th>
                  <th className="pb-3 pr-4 font-medium">Destination</th>
                  <th className="pb-3 text-right font-medium">Fare (RWF)</th>
                </tr>
              </thead>
              <tbody>
                {routes.data.map((route) => (
                  <tr key={route.ROUTE_ID} className="border-b border-border last:border-0">
                    <td className="py-3 pr-4 font-medium text-foreground">{route.ORIGIN}</td>
                    <td className="py-3 pr-4 text-foreground">{route.DESTINATION}</td>
                    <td className="py-3 text-right tabular-nums text-foreground">{formatFare(route.FARE_RWF)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        ) : null}
      </Panel>
    </div>
  );
}
