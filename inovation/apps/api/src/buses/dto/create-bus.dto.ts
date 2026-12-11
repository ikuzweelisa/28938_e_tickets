import { Type } from 'class-transformer';
import { IsInt, IsNotEmpty, IsString } from 'class-validator';

export class CreateBusDto {
  @IsString()
  @IsNotEmpty()
  plateNo!: string;

  @Type(() => Number)
  @IsInt()
  busTypeId!: number;

  @Type(() => Number)
  @IsInt()
  companyId!: number;
}
