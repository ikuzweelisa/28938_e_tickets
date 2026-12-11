import { useEffect, useState, type FormEvent } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Plus, X } from 'lucide-react';
import { api } from '../lib/api';
import {
  EmptyMessage,
  ErrorMessage,
  Field,
  LoadingMessage,
  PageHeader,
  Panel,
  SuccessMessage,
  buttonClassName,
  inputClassName,
  secondaryButtonClassName,
} from '@eticket/ui';

export default function BusesPage() {
  const queryClient = useQueryClient();
  const buses = useQuery({ queryKey: ['buses'], queryFn: api.buses });
  const busTypes = useQuery({ queryKey: ['bus-types'], queryFn: api.busTypes });
  const companies = useQuery({ queryKey: ['companies'], queryFn: api.companies });
  const [dialogOpen, setDialogOpen] = useState(false);
  const [plateNo, setPlateNo] = useState('');
  const [busTypeId, setBusTypeId] = useState('');
  const [companyId, setCompanyId] = useState('');
  const [createdBusId, setCreatedBusId] = useState<number | null>(null);

  const createBus = useMutation({
    mutationFn: api.createBus,
    onSuccess: async (result) => {
      setCreatedBusId(result.busId);
      setPlateNo('');
      setBusTypeId('');
      setCompanyId('');
      setDialogOpen(false);
      await queryClient.invalidateQueries({ queryKey: ['buses'] });
    },
  });

  useEffect(() => {
    if (!dialogOpen) return;
    function onKeyDown(event: KeyboardEvent) {
      if (event.key === 'Escape') {
        setDialogOpen(false);
      }
    }
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [dialogOpen]);

  function openDialog() {
    createBus.reset();
    setDialogOpen(true);
  }

  function submitBus(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setCreatedBusId(null);
    createBus.mutate({
      plateNo: plateNo.trim(),
      busTypeId: Number(busTypeId),
      companyId: Number(companyId),
    });
  }

  return (
    <div>
      <PageHeader
        title="Buses"
        description="Registered vehicles across the intercity fleet."
        action={
          <button type="button" onClick={openDialog} className={buttonClassName}>
            <Plus className="size-4" aria-hidden="true" />
            Add new bus
          </button>
        }
      />

      {buses.error ? <div className="mb-5"><ErrorMessage message={buses.error.message} /></div> : null}
      {createdBusId !== null ? <div className="mb-5"><SuccessMessage message={`Bus ${createdBusId} was registered.`} /></div> : null}

      <Panel
        title="Fleet directory"
        description={buses.data ? `${buses.data.length} buses` : 'Read-only bus records'}
      >
        {buses.isLoading ? <LoadingMessage /> : null}
        {buses.data?.length === 0 ? <EmptyMessage>No buses are registered yet.</EmptyMessage> : null}
        {buses.data && buses.data.length > 0 ? (
          <div role="region" aria-label="Fleet directory table" tabIndex={0} className="overflow-x-auto focus-visible:outline-2 focus-visible:outline-primary">
            <table className="w-full min-w-[640px] text-left text-sm">
              <thead className="text-xs text-muted-foreground">
                <tr className="border-b border-border">
                  <th className="pb-3 pr-4 font-medium">Bus ID</th>
                  <th className="pb-3 pr-4 font-medium">Plate number</th>
                  <th className="pb-3 pr-4 font-medium">Company</th>
                  <th className="pb-3 pr-4 font-medium">Bus type</th>
                  <th className="pb-3 font-medium">Seats</th>
                </tr>
              </thead>
              <tbody>
                {buses.data.map((bus) => (
                  <tr key={bus.BUS_ID} className="border-b border-border last:border-0">
                    <td className="py-3 pr-4 tabular-nums text-muted-foreground">{bus.BUS_ID}</td>
                    <td className="py-3 pr-4 font-medium text-foreground">{bus.PLATE_NO}</td>
                    <td className="py-3 pr-4 text-foreground">{bus.COMPANY_NAME}</td>
                    <td className="py-3 pr-4 text-foreground">{bus.TYPE_NAME}</td>
                    <td className="py-3 tabular-nums text-foreground">{bus.SEATS}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        ) : null}
      </Panel>

      {dialogOpen ? (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/70 p-4"
          onClick={() => setDialogOpen(false)}
        >
          <div
            role="dialog"
            aria-modal="true"
            aria-labelledby="add-bus-title"
            className="w-full max-w-lg border border-border bg-card shadow-lg"
            onClick={(event) => event.stopPropagation()}
          >
            <div className="flex items-start justify-between border-b border-border px-4 py-3">
              <div>
                <h2 id="add-bus-title" className="text-sm font-semibold text-foreground">Add new bus</h2>
                <p className="mt-1 text-xs text-muted-foreground">
                  Database rules validate the plate, company, and bus type.
                </p>
              </div>
              <button
                type="button"
                aria-label="Close dialog"
                onClick={() => setDialogOpen(false)}
                className="inline-flex size-8 items-center justify-center text-muted-foreground hover:bg-muted hover:text-foreground focus-visible:outline-2 focus-visible:outline-primary"
              >
                <X className="size-4" aria-hidden="true" />
              </button>
            </div>

            <form onSubmit={submitBus} className="grid gap-4 p-4 sm:grid-cols-2">
              <div className="sm:col-span-2">
                <Field label="Plate number">
                  <input
                    required
                    autoFocus
                    value={plateNo}
                    onChange={(event) => setPlateNo(event.target.value)}
                    placeholder="RAB 123 A"
                    className={inputClassName}
                  />
                </Field>
              </div>
              <Field label="Bus type">
                <select
                  required
                  value={busTypeId}
                  onChange={(event) => setBusTypeId(event.target.value)}
                  className={inputClassName}
                >
                  <option value="">{busTypes.isLoading ? 'Loading bus types...' : 'Select bus type'}</option>
                  {busTypes.data?.map((type) => (
                    <option key={type.BUS_TYPE_ID} value={type.BUS_TYPE_ID}>
                      {type.TYPE_NAME} ({type.SEATS} seats)
                    </option>
                  ))}
                </select>
              </Field>
              <Field label="Company">
                <select
                  required
                  value={companyId}
                  onChange={(event) => setCompanyId(event.target.value)}
                  className={inputClassName}
                >
                  <option value="">{companies.isLoading ? 'Loading companies...' : 'Select company'}</option>
                  {companies.data?.map((company) => (
                    <option key={company.COMPANY_ID} value={company.COMPANY_ID}>
                      {company.COMPANY_NAME}
                    </option>
                  ))}
                </select>
              </Field>
              {busTypes.error ? (
                <div className="sm:col-span-2">
                  <ErrorMessage message={busTypes.error.message} />
                </div>
              ) : null}
              {companies.error ? (
                <div className="sm:col-span-2">
                  <ErrorMessage message={companies.error.message} />
                </div>
              ) : null}
              {createBus.error ? (
                <div className="sm:col-span-2">
                  <ErrorMessage message={createBus.error.message} />
                </div>
              ) : null}
              <div className="flex justify-end gap-2 sm:col-span-2">
                <button
                  type="button"
                  onClick={() => setDialogOpen(false)}
                  className={secondaryButtonClassName}
                >
                  Cancel
                </button>
                <button type="submit" disabled={createBus.isPending} className={buttonClassName}>
                  {createBus.isPending ? 'Registering...' : 'Register bus'}
                </button>
              </div>
            </form>
          </div>
        </div>
      ) : null}
    </div>
  );
}
