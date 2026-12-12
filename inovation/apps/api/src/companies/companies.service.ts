import { Injectable } from '@nestjs/common';
import * as oracledb from 'oracledb';
import { DatabaseService } from '../database/database.service';
import { CreateCompanyDto } from './dto/create-company.dto';

@Injectable()
export class CompaniesService {
  constructor(private readonly database: DatabaseService) {}

  async findAll() {
    const connection = await this.database.getConnection();

    try {
      const result = await connection.execute(
        'SELECT company_id, company_name FROM vw_companies ORDER BY company_id DESC',
        [],
        { outFormat: oracledb.OUT_FORMAT_OBJECT },
      );
      return result.rows ?? [];
    } finally {
      await connection.close();
    }
  }

  async create(body: CreateCompanyDto) {
    const connection = await this.database.getConnection();

    try {
      const result = await connection.execute(
        'BEGIN sp_add_company(:companyName, :companyId); END;',
        {
          companyName: body.companyName,
          companyId: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER },
        },
        { autoCommit: true },
      );
      return { companyId: (result.outBinds as { companyId: number }).companyId };
    } finally {
      await connection.close();
    }
  }
}
