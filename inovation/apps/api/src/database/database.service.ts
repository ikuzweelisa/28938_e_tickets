import { Injectable, OnModuleDestroy, OnModuleInit } from "@nestjs/common";
import * as oracledb from "oracledb";
import { env } from "../config/env";

@Injectable()
export class DatabaseService implements OnModuleInit, OnModuleDestroy {
  private pool: oracledb.Pool | undefined;

  async onModuleInit(): Promise<void> {
    this.pool = await oracledb.createPool({
      user: env.DB_USER,
      password: env.DB_PASSWORD,
      connectString: env.DB_CONNECT_STRING,
      poolMin: 1,
      poolMax: 5,
      poolIncrement: 1,
    });
  }

  async onModuleDestroy(): Promise<void> {
    await this.pool?.close(10);
  }

  async getConnection(): Promise<oracledb.Connection> {
    if (!this.pool) {
      throw new Error("The Oracle connection pool is not available.");
    }

    return this.pool.getConnection();
  }
}
