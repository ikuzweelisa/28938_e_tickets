import { useEffect, useRef, useState, type FormEvent } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import QrScanner from "qr-scanner";
import {
  Field,
  PageHeader,
  Panel,
  TicketCard,
  buttonClassName,
  inputClassName,
  secondaryButtonClassName,
  toast,
} from "@eticket/ui";
import { api } from "../lib/api";

export default function ScanPage() {
  const queryClient = useQueryClient();
  const videoRef = useRef<HTMLVideoElement>(null);
  const [scanning, setScanning] = useState(false);
  const [ticketNumber, setTicketNumber] = useState("");
  const scan = useMutation({
    mutationFn: api.useTicket,
    onSuccess: () => {
      toast.success("Ticket accepted. The passenger can board.");
      return queryClient.invalidateQueries({ queryKey: ["tickets"] });
    },
    onError: (error: Error) => {
      toast.error(error.message);
    },
  });
  const { mutate } = scan;

  useEffect(() => {
    if (!scanning) return;
    let handled = false;
    const scanner = new QrScanner(
      videoRef.current!,
      (result) => {
        if (handled) return;
        handled = true;
        setScanning(false);
        mutate(result.data);
      },
      { returnDetailedScanResult: true },
    );
    scanner.start().catch(() => {
      toast.error(
        "The camera could not be opened. Allow camera access or type the ticket number.",
      );
      setScanning(false);
    });
    return () => scanner.destroy();
  }, [scanning, mutate]);

  function startCamera() {
    scan.reset();
    setScanning(true);
  }

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setScanning(false);
    mutate(ticketNumber.trim());
    setTicketNumber("");
  }

  return (
    <div>
      <PageHeader
        title="Scan ticket"
        description="Scan the QR code at boarding. Each ticket can be used once."
      />
      <div className="grid items-start gap-5 xl:grid-cols-2">
        <Panel
          title="Scanner"
          description="Use the camera or type the ticket number."
        >
          <div className="space-y-4">
            <video
              ref={videoRef}
              muted
              className={
                scanning
                  ? "aspect-video w-full bg-black object-cover"
                  : "hidden"
              }
            />
            {scanning ? (
              <button
                type="button"
                onClick={() => setScanning(false)}
                className={secondaryButtonClassName}
              >
                Stop camera
              </button>
            ) : (
              <button
                type="button"
                onClick={startCamera}
                className={buttonClassName}
              >
                Start camera
              </button>
            )}
            <form onSubmit={submit} className="space-y-3">
              <Field label="Ticket number">
                <input
                  required
                  inputMode="numeric"
                  value={ticketNumber}
                  onChange={(event) => setTicketNumber(event.target.value)}
                  className={`${inputClassName} font-mono`}
                />
              </Field>
              <button
                type="submit"
                disabled={scan.isPending}
                className={secondaryButtonClassName}
              >
                Mark as used
              </button>
            </form>
          </div>
        </Panel>

        <Panel title="Result">
          <div className="space-y-4">
            {scan.data ? <TicketCard ticket={scan.data} /> : null}
            {!scan.data ? (
              <p className="text-sm text-muted-foreground">
                No ticket scanned yet.
              </p>
            ) : null}
          </div>
        </Panel>
      </div>
    </div>
  );
}
