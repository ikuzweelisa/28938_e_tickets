import { useQuery } from '@tanstack/react-query';
import { EmptyMessage, ErrorMessage, LoadingMessage, PageHeader, Panel, RefreshButton } from '@eticket/ui';
import { api, formatDateTime } from '../lib/api';

export default function AuditLogsPage() {
  const auditLogs = useQuery({ queryKey: ['audit-logs'], queryFn: api.auditLogs });

  return (
    <div>
      <PageHeader
        title="Audit log"
        description="Database rule decisions and recorded DML attempts."
        action={<RefreshButton onClick={() => void auditLogs.refetch()} refreshing={auditLogs.isFetching} />}
      />
      {auditLogs.error ? <div className="mb-5"><ErrorMessage message={auditLogs.error.message} /></div> : null}
      <Panel
        title="Recorded activity"
        description={auditLogs.data ? `${auditLogs.data.length} entries, newest first` : 'Read-only audit records'}
      >
        {auditLogs.isLoading ? <LoadingMessage /> : null}
        {auditLogs.data?.length === 0 ? <EmptyMessage>No audit records are available.</EmptyMessage> : null}
        {auditLogs.data && auditLogs.data.length > 0 ? (
          <div role="region" aria-label="Audit log table" tabIndex={0} className="overflow-x-auto focus-visible:outline-2 focus-visible:outline-primary">
            <table className="w-full min-w-[1050px] text-left text-sm">
              <thead className="text-xs text-muted-foreground">
                <tr className="border-b border-border">
                  <th className="pb-3 pr-4 font-medium">Time</th>
                  <th className="pb-3 pr-4 font-medium">User</th>
                  <th className="pb-3 pr-4 font-medium">Object</th>
                  <th className="pb-3 pr-4 font-medium">Operation</th>
                  <th className="pb-3 pr-4 font-medium">Result</th>
                  <th className="pb-3 pr-4 font-medium">Simulated</th>
                  <th className="pb-3 pr-4 font-medium">Host</th>
                  <th className="pb-3 font-medium">Reason</th>
                </tr>
              </thead>
              <tbody>
                {auditLogs.data.map((entry) => (
                  <tr key={entry.AUDIT_ID} className="border-b border-border align-top last:border-0">
                    <td className="whitespace-nowrap py-3 pr-4 text-foreground">{formatDateTime(entry.ACTION_TIME)}</td>
                    <td className="py-3 pr-4 text-foreground">{entry.DB_USER}</td>
                    <td className="py-3 pr-4 text-foreground">{entry.TABLE_NAME}</td>
                    <td className="py-3 pr-4 text-foreground">{entry.OPERATION}</td>
                    <td className={`py-3 pr-4 font-medium ${entry.RESULT === 'DENIED' ? 'text-red-300' : 'text-primary'}`}>{entry.RESULT === 'DENIED' ? 'Denied' : 'Allowed'}</td>
                    <td className="py-3 pr-4 text-foreground">{entry.SIMULATED === 'Y' ? 'Yes' : 'No'}</td>
                    <td className="py-3 pr-4 text-muted-foreground">{entry.CLIENT_HOST ?? '—'}</td>
                    <td className="max-w-[360px] whitespace-normal py-3 text-muted-foreground">{entry.REASON ?? '—'}</td>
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
