import { Injectable } from "@nestjs/common";
import * as oracledb from "oracledb";
import { DatabaseService } from "../database/database.service";

@Injectable()
export class AuditLogsService {
  constructor(private readonly database: DatabaseService) {}

  async findAll() {
    const connection = await this.database.getConnection();

    try {
      const result = await connection.execute(
        "SELECT audit_id, db_user, os_user, client_host, module, action_time, rule_date, simulated, table_name, operation, result, reason FROM vw_audit_log ORDER BY action_time DESC, audit_id DESC",
        [],
        { outFormat: oracledb.OUT_FORMAT_OBJECT },
      );
      return result.rows ?? [];
    } finally {
      await connection.close();
    }
  }
}
