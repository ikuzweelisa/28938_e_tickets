import { Injectable } from '@nestjs/common';
import * as oracledb from 'oracledb';
import { DatabaseService } from '../database/database.service';
import { CreateBusDto } from './dto/create-bus.dto';

@Injectable()
export class BusesService {
  constructor(private readonly database: DatabaseService) {}

  async findAll() {
    const connection = await this.database.getConnection();

    try {
      const result = await connection.execute(
        'SELECT bus_id, plate_no, bus_type_id, type_name, seats, company_id, company_name FROM vw_buses ORDER BY company_name, plate_no',
        [],
        { outFormat: oracledb.OUT_FORMAT_OBJECT },
      );
      return result.rows ?? [];
    } finally {
      await connection.close();
    }
  }

  async findTypes() {
    const connection = await this.database.getConnection();

    try {
      const result = await connection.execute(
        'SELECT bus_type_id, type_name, seats FROM vw_bus_types ORDER BY seats, type_name',
        [],
        { outFormat: oracledb.OUT_FORMAT_OBJECT },
      );
      return result.rows ?? [];
    } finally {
      await connection.close();
    }
  }

  async create(body: CreateBusDto) {
    const connection = await this.database.getConnection();

    try {
      const result = await connection.execute(
        'BEGIN sp_add_bus(:plateNo, :busTypeId, :companyId, :busId); END;',
        {
          plateNo: body.plateNo,
          busTypeId: body.busTypeId,
          companyId: body.companyId,
          busId: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER },
        },
        { autoCommit: true },
      );
      return { busId: (result.outBinds as { busId: number }).busId };
    } finally {
      await connection.close();
    }
  }
}
