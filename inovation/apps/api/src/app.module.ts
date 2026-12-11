import { Module } from '@nestjs/common';
import { AuditLogsModule } from './audit-logs/audit-logs.module';
import { BusesModule } from './buses/buses.module';
import { CompaniesModule } from './companies/companies.module';
import { DatabaseModule } from './database/database.module';
import { RoutesModule } from './routes/routes.module';
import { TicketsModule } from './tickets/tickets.module';
import { TripsModule } from './trips/trips.module';

@Module({
  imports: [DatabaseModule, RoutesModule, TripsModule, BusesModule, TicketsModule, CompaniesModule, AuditLogsModule],
})
export class AppModule {}
