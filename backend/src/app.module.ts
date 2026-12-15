import { Module } from '@nestjs/common';
import { ConfigModule, ConfigType } from '@nestjs/config';
import { ThrottlerModule } from '@nestjs/throttler';
import { TypeOrmModule, TypeOrmModuleOptions } from '@nestjs/typeorm';
import { ClsModule } from 'nestjs-cls';
import appConfig from './config/app.config';
import databaseConfig from './config/database.config';
import financeiroConfig from './config/financeiro.config';
import { AuthModule } from './core/auth/auth.module';
import { CarteirasModule } from './core/carteiras/carteiras.module';
import { UsersModule } from './core/users/users.module';
import { ENTIDADES } from './database/entidades';
import { HealthController } from './health.controller';
import { AdminModule } from './modules/admin/admin.module';
import { FinanceiroModule } from './modules/financeiro/financeiro.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      load: [appConfig, financeiroConfig],
    }),
    ClsModule.forRoot({ global: true, middleware: { mount: true } }),
    ThrottlerModule.forRootAsync({
      imports: [ConfigModule.forFeature(appConfig)],
      inject: [appConfig.KEY],
      useFactory: (config: ConfigType<typeof appConfig>) => ({
        throttlers: [
          {
            name: 'auth',
            ttl: config.authRateTtlMs,
            limit: config.authRateLimit,
          },
        ],
      }),
    }),
    TypeOrmModule.forRootAsync({
      imports: [ConfigModule.forFeature(databaseConfig)],
      inject: [databaseConfig.KEY],
      useFactory: (
        config: ConfigType<typeof databaseConfig>,
      ): TypeOrmModuleOptions => ({
        type: 'postgres',
        host: config.host,
        port: config.port,
        username: config.username,
        password: config.password,
        database: config.database,
        entities: ENTIDADES,
        synchronize: config.synchronize,
      }),
    }),
    CarteirasModule,
    AuthModule,
    UsersModule,
    FinanceiroModule,
    AdminModule,
  ],
  controllers: [HealthController],
})
export class AppModule {}
