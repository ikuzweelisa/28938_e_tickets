import { Type } from 'class-transformer';
import { IsInt, IsNotEmpty, IsString } from 'class-validator';

export class BookOnlineDto {
  @Type(() => Number)
  @IsInt()
  tripId!: number;

  @IsString()
  @IsNotEmpty()
  customerName!: string;
}
