import { Body, Controller, Get, Param, Post } from '@nestjs/common';
import { BookOnlineDto } from './dto/book-online.dto';
import { TicketsService } from './tickets.service';

@Controller('tickets')
export class TicketsController {
  constructor(private readonly ticketsService: TicketsService) {}

  @Get()
  findAll() {
    return this.ticketsService.findAll();
  }

  @Get(':ticketId')
  findOne(@Param('ticketId') ticketId: string) {
    return this.ticketsService.findOne(ticketId);
  }

  @Post(':ticketId/use')
  use(@Param('ticketId') ticketId: string) {
    return this.ticketsService.use(ticketId);
  }

  @Post('online')
  bookOnline(@Body() body: BookOnlineDto) {
    return this.ticketsService.bookOnline(body);
  }
}
