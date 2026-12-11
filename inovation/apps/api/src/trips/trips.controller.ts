import { Body, Controller, Get, Post, Query } from '@nestjs/common';
import { CreateTripDto } from './dto/create-trip.dto';
import { SearchTripsDto } from './dto/search-trips.dto';
import { TripsService } from './trips.service';

@Controller('trips')
export class TripsController {
  constructor(private readonly tripsService: TripsService) {}

  @Get()
  findAll() {
    return this.tripsService.findAll();
  }

  @Get('search')
  search(@Query() query: SearchTripsDto) {
    return this.tripsService.search(query);
  }

  @Post()
  create(@Body() body: CreateTripDto) {
    return this.tripsService.create(body);
  }
}
