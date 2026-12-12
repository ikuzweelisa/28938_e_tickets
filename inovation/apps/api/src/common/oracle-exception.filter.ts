import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
} from '@nestjs/common';
import type { Request, Response } from 'express';

@Catch()
export class OracleExceptionFilter implements ExceptionFilter {
  catch(exception: unknown, host: ArgumentsHost): void {
    const context = host.switchToHttp();
    const response = context.getResponse<Response>();
    const request = context.getRequest<Request>();

    if (exception instanceof HttpException) {
      const status = exception.getStatus();
      response.status(status).json({
        statusCode: status,
        message: exception.getResponse(),
        path: request.url,
      });
      return;
    }

    const errorMessage = exception instanceof Error ? exception.message : '';
    const oracleMessage = errorMessage
      .split('\n')
      .find((line) => /^ORA-\d{5}:/.test(line) && !line.startsWith('ORA-06512:'));

    if (oracleMessage) {
      const cleanMessage = oracleMessage.replace(/\bORA-\d{5}:\s*/g, '').trim();
      response.status(HttpStatus.BAD_REQUEST).json({
        statusCode: HttpStatus.BAD_REQUEST,
        message: cleanMessage || 'Request could not be completed by the database.',
        path: request.url,
      });
      return;
    }

    response.status(HttpStatus.INTERNAL_SERVER_ERROR).json({
      statusCode: HttpStatus.INTERNAL_SERVER_ERROR,
      message: 'Internal server error',
      path: request.url,
    });
  }
}
