import { useEffect, useState } from 'react';
import { Download } from 'lucide-react';
import { jsPDF } from 'jspdf';
import QRCode from 'qrcode';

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
  USED_AT: string | null;
}

function ticketRows(ticket: TicketDetail): [string, string][] {
  const dateTime = new Intl.DateTimeFormat('en-RW', { dateStyle: 'medium', timeStyle: 'short' });
  return [
    ['Passenger', ticket.CUSTOMER_NAME],
    ['Route', `${ticket.ORIGIN} to ${ticket.DESTINATION}`],
    ['Departure', dateTime.format(new Date(ticket.DEPARTURE_TIME))],
    ['Company', ticket.COMPANY_NAME],
    ['Bus', ticket.PLATE_NO],
    ['Fare', `${new Intl.NumberFormat('en-RW').format(ticket.FARE_RWF)} RWF`],
    ['Status', ticket.USED_AT ? `Used on ${dateTime.format(new Date(ticket.USED_AT))}` : 'Not used'],
  ];
}

function downloadPdf(ticket: TicketDetail, qrCode: string) {
  const pdf = new jsPDF({ format: 'a6' });
  pdf.setFontSize(16);
  pdf.text('E-ticket', 10, 14);
  pdf.setFontSize(10);
  ticketRows(ticket).forEach(([label, value], index) => {
    pdf.text(`${label}: ${value}`, 10, 26 + index * 7);
  });
  pdf.addImage(qrCode, 'PNG', 27, 76, 50, 50);
  pdf.text(ticket.TICKET_ID, 52, 128, { align: 'center' });
  pdf.save(`ticket-${ticket.TICKET_ID}.pdf`);
}

export function TicketCard({ ticket }: { ticket: TicketDetail }) {
  const [qrCode, setQrCode] = useState('');

  useEffect(() => {
    let active = true;
    void QRCode.toDataURL(ticket.TICKET_ID, { width: 400, margin: 1 }).then((url) => {
      if (active) setQrCode(url);
    });
    return () => {
      active = false;
    };
  }, [ticket.TICKET_ID]);

  return (
    <div className="space-y-4 border border-border bg-background p-4 text-sm">
      <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-1">
        {ticketRows(ticket).map(([label, value]) => (
          <div key={label} className="contents">
            <dt className="text-muted-foreground">{label}</dt>
            <dd className="text-foreground">{value}</dd>
          </div>
        ))}
      </dl>
      <div className="flex flex-col items-center gap-2">
        {qrCode ? <img src={qrCode} alt={`QR code for ticket ${ticket.TICKET_ID}`} className="size-40" /> : <div className="size-40" />}
        <p className="font-mono text-xs text-muted-foreground">{ticket.TICKET_ID}</p>
      </div>
      <button
        type="button"
        disabled={!qrCode}
        onClick={() => downloadPdf(ticket, qrCode)}
        className="inline-flex h-10 w-full items-center justify-center gap-2 bg-primary px-4 font-medium text-primary-foreground hover:bg-primary/85 disabled:opacity-50"
      >
        <Download className="size-4" aria-hidden="true" />
        Download PDF
      </button>
    </div>
  );
}
