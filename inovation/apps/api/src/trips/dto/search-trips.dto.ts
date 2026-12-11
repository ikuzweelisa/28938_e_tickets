import { IsNotEmpty, IsOptional, IsString } from 'class-validator';

export class SearchTripsDto {
  @IsString()
  @IsNotEmpty()
  origin!: string;

  @IsString()
  @IsNotEmpty()
  destination!: string;

  @IsOptional()
  @IsString()
  sortBy?: string;
}
