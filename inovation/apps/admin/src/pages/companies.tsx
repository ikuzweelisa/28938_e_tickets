import { useState, type FormEvent } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Plus } from 'lucide-react';
import {
  Dialog,
  EmptyMessage,
  ErrorMessage,
  Field,
  LoadingMessage,
  PageHeader,
  Panel,
  RefreshButton,
  buttonClassName,
  inputClassName,
  secondaryButtonClassName,
  toast,
} from '@eticket/ui';
import { api } from '../lib/api';

export default function CompaniesPage() {
  const queryClient = useQueryClient();
  const companies = useQuery({ queryKey: ['companies'], queryFn: api.companies });
  const [dialogOpen, setDialogOpen] = useState(false);
  const [companyName, setCompanyName] = useState('');

  const createCompany = useMutation({
    mutationFn: api.createCompany,
    onSuccess: async (result) => {
      toast.success(`Company ${result.companyId} was registered.`);
      setCompanyName('');
      setDialogOpen(false);
      await queryClient.invalidateQueries({ queryKey: ['companies'] });
    },
    onError: (error: Error) => {
      toast.error(error.message);
    },
  });

  function openDialog() {
    createCompany.reset();
    setDialogOpen(true);
  }

  function submitCompany(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    createCompany.mutate({ companyName: companyName.trim() });
  }

  return (
    <div>
      <PageHeader
        title="Companies"
        description="Companies operating buses in the intercity network."
        action={(
          <div className="flex flex-wrap items-center gap-2">
            <RefreshButton onClick={() => void companies.refetch()} refreshing={companies.isFetching} />
            <button type="button" onClick={openDialog} className={buttonClassName}>
              <Plus className="size-4" aria-hidden="true" />
              Add new company
            </button>
          </div>
        )}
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

      <Dialog
        open={dialogOpen}
        onClose={() => setDialogOpen(false)}
        title="Add new company"
        description="Register a bus operator in the network."
      >
        <form onSubmit={submitCompany} className="space-y-4 p-4">
          <Field label="Company name">
            <input
              required
              autoFocus
              value={companyName}
              onChange={(event) => setCompanyName(event.target.value)}
              placeholder="HORIZON EXPRESS"
              className={inputClassName}
            />
          </Field>
          <div className="flex justify-end gap-2">
            <button
              type="button"
              onClick={() => setDialogOpen(false)}
              className={secondaryButtonClassName}
            >
              Cancel
            </button>
            <button type="submit" disabled={createCompany.isPending} className={buttonClassName}>
              {createCompany.isPending ? 'Registering...' : 'Register company'}
            </button>
          </div>
        </form>
      </Dialog>
    </div>
  );
}
