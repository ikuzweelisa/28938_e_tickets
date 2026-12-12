import { Injectable } from '@nestjs/common';
import * as oracledb from 'oracledb';
import { DatabaseService } from '../database/database.service';
import { CreateTripDto } from './dto/create-trip.dto';
import { SearchTripsDto } from './dto/search-trips.dto';

@Injectable()
export class TripsService {
  constructor(private readonly database: DatabaseService) {}

  async findAll() {
    const connection = await this.database.getConnection();

    try {
      const result = await connection.execute(
        'SELECT trip_id, departure_time, plate_no, route_name, seats, tickets_sold, seats_left, load_percent FROM vw_trip_load ORDER BY departure_time DESC, trip_id DESC',
        [],
        { outFormat: oracledb.OUT_FORMAT_OBJECT },
      );
      return result.rows ?? [];
    } finally {
      await connection.close();
    }
  }

  async search(query: SearchTripsDto) {
    const connection = await this.database.getConnection();
    let resultSet: oracledb.ResultSet<Record<string, unknown>> | undefined;

    try {
      const result = await connection.execute(
        'BEGIN :trips := fn_search_trips(:origin, :destination, :sortBy); END;',
        {
          trips: { dir: oracledb.BIND_OUT, type: oracledb.CURSOR },
          origin: query.origin,
          destination: query.destination,
          sortBy: query.sortBy ?? 'DEPARTURE',
        },
        { outFormat: oracledb.OUT_FORMAT_OBJECT },
      );
      resultSet = (result.outBinds as {
        trips: oracledb.ResultSet<Record<string, unknown>>;
      }).trips;
      return await resultSet.getRows();
    } finally {
      await resultSet?.close();
      await connection.close();
    }
  }

  async create(body: CreateTripDto) {
    const connection = await this.database.getConnection();

    try {
      const result = await connection.execute(
        'BEGIN sp_add_trip(:busId, :routeId, TO_DATE(:departureTime, \'YYYY-MM-DD"T"HH24:MI\'), :tripId); END;',
        {
          busId: body.busId,
          routeId: body.routeId,
          departureTime: body.departureTime,
          tripId: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER },
        },
        { autoCommit: true },
      );
      return { tripId: (result.outBinds as { tripId: number }).tripId };
    } finally {
      await connection.close();
    }
  }
}
