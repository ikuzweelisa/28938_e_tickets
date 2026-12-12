import { Navigate, Route, Routes } from 'react-router-dom';
import { Toaster } from '@eticket/ui';
import Layout from './components/layout';
import AuditLogsPage from './pages/audit-logs';
import BusesPage from './pages/buses';
import CompaniesPage from './pages/companies';
import HomePage from './pages/home';
import RoutesPage from './pages/routes';
import ScanPage from './pages/scan';
import TicketsPage from './pages/tickets';
import TripsPage from './pages/trips';

function App() {
  return (
    <>
      <Routes>
        <Route element={<Layout />}>
          <Route index element={<HomePage />} />
          <Route path="routes" element={<RoutesPage />} />
          <Route path="trips" element={<TripsPage />} />
          <Route path="tickets" element={<TicketsPage />} />
          <Route path="scan" element={<ScanPage />} />
          <Route path="buses" element={<BusesPage />} />
          <Route path="companies" element={<CompaniesPage />} />
          <Route path="audit-logs" element={<AuditLogsPage />} />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Route>
      </Routes>
      <Toaster />
    </>
  );
}

export default App;
