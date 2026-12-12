import type { CSSProperties } from 'react';
import {
  CircleCheck,
  Info,
  LoaderCircle,
  OctagonX,
  TriangleAlert,
} from 'lucide-react';
import { Toaster as Sonner, type ToasterProps } from 'sonner';

export function Toaster({ ...props }: ToasterProps) {
  return (
    <Sonner
      theme="dark"
      position="bottom-right"
      className="toaster group"
      icons={{
        success: <CircleCheck className="size-4 text-primary" aria-hidden="true" />,
        info: <Info className="size-4 text-primary" aria-hidden="true" />,
        warning: <TriangleAlert className="size-4 text-amber-400" aria-hidden="true" />,
        error: <OctagonX className="size-4 text-red-400" aria-hidden="true" />,
        loading: <LoaderCircle className="size-4 animate-spin text-muted-foreground" aria-hidden="true" />,
      }}
      style={
        {
          '--normal-bg': 'hsl(var(--card))',
          '--normal-text': 'hsl(var(--foreground))',
          '--normal-border': 'hsl(var(--border))',
          '--border-radius': '0px',
        } as CSSProperties
      }
      toastOptions={{
        classNames: {
          toast:
            'group toast rounded-none border border-border bg-card text-foreground shadow-lg font-sans',
          description: 'text-xs text-muted-foreground',
          actionButton: 'rounded-none bg-primary text-primary-foreground',
          cancelButton: 'rounded-none bg-muted text-muted-foreground',
          error: 'border-red-900/70 bg-red-950/90 text-red-100',
          success: 'border-primary/40 bg-card text-foreground',
        },
      }}
      {...props}
    />
  );
}
