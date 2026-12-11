import type { ButtonHTMLAttributes } from "react";
import { cn } from "../lib/cn";

interface Props extends ButtonHTMLAttributes<HTMLButtonElement> {}

export const Button = ({
  className,
  type = "button",
  ...props
}: Props) => {
  return (
    <button
      type={type}
      className={cn(
        "inline-flex h-10 shrink-0 cursor-pointer items-center justify-center gap-1.5 border border-transparent bg-primary px-2.5 text-sm font-medium whitespace-nowrap text-primary-foreground hover:bg-primary/80 disabled:pointer-events-none disabled:opacity-50",
        className,
      )}
      {...props}
    />
  );
};
