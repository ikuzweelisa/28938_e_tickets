import { Outlet } from 'react-router-dom';
import { Header } from './nav/header';
import { NavElements } from './nav/items';
import { Sidebar } from './nav/sidebar';

export default function Layout() {
  return (
    <div className="flex min-h-svh w-full bg-background">
      <Sidebar />
      <div className="flex min-w-0 flex-1 flex-col bg-background">
        <Header />
        <div className="border-b border-border bg-card md:hidden">
          <NavElements compact />
        </div>
        <main className="mx-auto w-full max-w-[1344px] flex-1 bg-muted/50 px-3 py-5 sm:px-6 sm:py-7 lg:px-8">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
