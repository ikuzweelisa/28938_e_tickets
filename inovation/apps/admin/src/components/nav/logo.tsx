import { BrandMark } from '@eticket/ui';
import { Link } from 'react-router-dom';

export function Logo() {
  return (
    <Link to="/" aria-label="E-ticket home" className="flex items-center focus-visible:outline-2 focus-visible:outline-primary">
      <BrandMark />
    </Link>
  );
}
