import { Body, Controller, Get, Post } from '@nestjs/common';
import { CreateBusDto } from './dto/create-bus.dto';
import { BusesService } from './buses.service';

@Controller('buses')
export class BusesController {
  constructor(private readonly busesService: BusesService) {}

  @Get()
  findAll() {
    return this.busesService.findAll();
  }

  @Get('types')
  findTypes() {
    return this.busesService.findTypes();
  }

  @Post()
  create(@Body() body: CreateBusDto) {
    return this.busesService.create(body);
  }
}
