import { Injectable } from '@nestjs/common';
import * as oracledb from 'oracledb';
import { DatabaseService } from '../database/database.service';
import { BookOnlineDto } from './dto/book-online.dto';

@Injectable()
export class TicketsService {
  constructor(private readonly database: DatabaseService) {}

  async findAll() {
    const connection = await this.database.getConnection();

    try {
      const result = await connection.execute(
        'SELECT ticket_id, issued_at, customer_name, company_name, plate_no, origin, destination, fare_rwf, departure_time, cashier_name FROM vw_ticket_details ORDER BY issued_at DESC',
        [],
        {
          outFormat: oracledb.OUT_FORMAT_OBJECT,
          fetchInfo: { TICKET_ID: { type: oracledb.STRING } },
        },
      );
      return result.rows ?? [];
    } finally {
      await connection.close();
    }
  }

  async bookOnline(body: BookOnlineDto) {
    const connection = await this.database.getConnection();

    try {
      const result = await connection.execute(
        "DECLARE v_ticket_id NUMBER; BEGIN sp_book_online(:tripId, :customerName, v_ticket_id); :ticketId := TO_CHAR(v_ticket_id, 'FM999999999999999999'); END;",
        {
          tripId: body.tripId,
          customerName: body.customerName,
          ticketId: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 18 },
        },
        { autoCommit: true },
      );
      return { ticketId: (result.outBinds as { ticketId: string }).ticketId };
    } finally {
      await connection.close();
    }
  }
}
