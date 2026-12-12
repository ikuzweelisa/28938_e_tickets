import { Navigate, Route, Routes } from 'react-router-dom';
import { Toaster } from '@eticket/ui';
import { ClientLayout } from './components/layout';
import BookTripPage from './pages/book-trip';
import FindTicketPage from './pages/find-ticket';

export default function App() {
  return (
    <>
      <Routes>
        <Route element={<ClientLayout />}>
          <Route index element={<BookTripPage />} />
          <Route path="book" element={<BookTripPage />} />
          <Route path="find-ticket" element={<FindTicketPage />} />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Route>
      </Routes>
      <Toaster />
    </>
  );
}
