import { Body, Controller, Get, Post } from '@nestjs/common';
import { BookOnlineDto } from './dto/book-online.dto';
import { TicketsService } from './tickets.service';

@Controller('tickets')
export class TicketsController {
  constructor(private readonly ticketsService: TicketsService) {}

  @Get()
  findAll() {
    return this.ticketsService.findAll();
  }

  @Post('online')
  bookOnline(@Body() body: BookOnlineDto) {
    return this.ticketsService.bookOnline(body);
  }
}
