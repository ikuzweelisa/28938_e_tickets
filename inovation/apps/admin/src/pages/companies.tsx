import { useQuery } from '@tanstack/react-query';
import { EmptyMessage, ErrorMessage, LoadingMessage, PageHeader, Panel } from '@eticket/ui';
import { api } from '../lib/api';

export default function CompaniesPage() {
  const companies = useQuery({ queryKey: ['companies'], queryFn: api.companies });

  return (
    <div>
      <PageHeader
        title="Companies"
        description="Companies operating buses in the intercity network."
      />
      {companies.error ? <div className="mb-5"><ErrorMessage message={companies.error.message} /></div> : null}
      <Panel
        title="Company directory"
        description={companies.data ? `${companies.data.length} companies` : 'Read-only company records'}
      >
        {companies.isLoading ? <LoadingMessage /> : null}
        {companies.data?.length === 0 ? <EmptyMessage>No companies are available.</EmptyMessage> : null}
        {companies.data && companies.data.length > 0 ? (
          <div role="region" aria-label="Company directory table" tabIndex={0} className="overflow-x-auto focus-visible:outline-2 focus-visible:outline-primary">
            <table className="w-full min-w-[440px] text-left text-sm">
              <thead className="text-xs text-muted-foreground">
                <tr className="border-b border-border">
                  <th className="pb-3 pr-4 font-medium">Company ID</th>
                  <th className="pb-3 font-medium">Company name</th>
                </tr>
              </thead>
              <tbody>
                {companies.data.map((company) => (
                  <tr key={company.COMPANY_ID} className="border-b border-border last:border-0">
                    <td className="py-3 pr-4 tabular-nums text-muted-foreground">{company.COMPANY_ID}</td>
                    <td className="py-3 font-medium text-foreground">{company.COMPANY_NAME}</td>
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
