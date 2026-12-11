import { Injectable } from '@nestjs/common';
import * as oracledb from 'oracledb';
import { DatabaseService } from '../database/database.service';

@Injectable()
export class RoutesService {
  constructor(private readonly database: DatabaseService) {}

  async findAll() {
    const connection = await this.database.getConnection();

    try {
      const result = await connection.execute(
        'SELECT route_id, origin, destination, fare_rwf FROM vw_route_fares ORDER BY origin, destination',
        [],
        { outFormat: oracledb.OUT_FORMAT_OBJECT },
      );
      return result.rows ?? [];
    } finally {
      await connection.close();
    }
  }
}
