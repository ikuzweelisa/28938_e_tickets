import { Injectable } from '@nestjs/common';
import * as oracledb from 'oracledb';
import { DatabaseService } from '../database/database.service';

@Injectable()
export class CompaniesService {
  constructor(private readonly database: DatabaseService) {}

  async findAll() {
    const connection = await this.database.getConnection();

    try {
      const result = await connection.execute(
        'SELECT company_id, company_name FROM vw_companies ORDER BY company_name',
        [],
        { outFormat: oracledb.OUT_FORMAT_OBJECT },
      );
      return result.rows ?? [];
    } finally {
      await connection.close();
    }
  }
}
