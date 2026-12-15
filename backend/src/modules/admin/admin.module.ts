import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AuthModule } from '@/core/auth/auth.module';
import { UsersModule } from '@/core/users/users.module';
import { AdminController } from './admin.controller';
import { AdminService } from './admin.service';
import { AuditoriaAdmin } from './entities/auditoria-admin.entity';

@Module({
  imports: [
    TypeOrmModule.forFeature([AuditoriaAdmin]),
    AuthModule,
    UsersModule,
  ],
  controllers: [AdminController],
  providers: [AdminService],
})
export class AdminModule {}
