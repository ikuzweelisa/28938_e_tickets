import { Type } from 'class-transformer';
import { IsInt, IsNotEmpty, IsString } from 'class-validator';

export class CreateTripDto {
  @Type(() => Number)
  @IsInt()
  busId!: number;

  @Type(() => Number)
  @IsInt()
  routeId!: number;

  @IsString()
  @IsNotEmpty()
  departureTime!: string;
}
