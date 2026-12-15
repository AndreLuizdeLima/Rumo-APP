import { Global, Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { CarteiraContexto } from './carteira-contexto';
import { CarteiraGuard } from './carteira.guard';
import { CarteiraTransacaoService } from './carteira-transacao.service';
import { CarteirasController } from './carteiras.controller';
import { CarteirasService } from './carteiras.service';
import { Carteira } from './entities/carteira.entity';
import { MembroCarteira } from './entities/membro-carteira.entity';

/** Global para que JwtAuthGuard e CarteiraGuard resolvam em qualquer módulo. */
@Global()
@Module({
  imports: [TypeOrmModule.forFeature([Carteira, MembroCarteira])],
  controllers: [CarteirasController],
  providers: [
    CarteiraContexto,
    CarteiraGuard,
    CarteirasService,
    CarteiraTransacaoService,
  ],
  exports: [
    CarteiraContexto,
    CarteiraGuard,
    CarteirasService,
    CarteiraTransacaoService,
  ],
})
export class CarteirasModule {}
