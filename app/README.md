# Rumo mobile

App Flutter para Android e iOS, identificado como `com.rumo.app`. Implementação baseada em `../docs/app/prompt-app-flutter-rumo.md` e no código do protótipo. O prompt de construção prevalece sobre os documentos anteriores (Resultados entra na v1; dinheiro usa centavos inteiros).

## Estado da validação

O app foi compilado em modo debug no iPhone 17 Pro simulado (iOS 26.5). Um teste de integração com a API e o PostgreSQL locais passou por cadastro, criação de carteira e lançamento, com conferência do saldo e de Resultados.

Os fontes nativos Android/iOS estão incluídos. O lockfile do Flutter registra as versões usadas na validação. O Gradle wrapper e os ícones definitivos podem ser gerados com o script abaixo. A compilação Android e a assinatura para distribuição ainda estão pendentes.

## Preparação

Requer Flutter stable com Dart >= 3.8 e Flutter >= 3.32. Para iOS: Xcode e CocoaPods. Para Android: SDK Android e JDK 17. O backend usa PostgreSQL e continua separado do app.

Quando começar a etapa de execução, a partir da raiz do repositório:

```bash
cd app
bash scripts/preparar.sh
```

O script obtém o wrapper oficial de um projeto temporário, instala os pacotes, gera os ícones com `assets/brand/icon.png` e formata os fontes. Preserva os arquivos de aplicação e as configurações nativas escritas neste projeto. Não inicia testes nem executa o app.

Antes de usar as telas, o backend precisa aplicar a nova migration `BancoOpcionalConta1797700000000`, pelo fluxo já existente (`backend/`, `npm run build` e `npm run deploy:database`, com as variáveis daquele ambiente). A migration só adiciona os dois campos opcionais de banco. O novo seed de seis tipos vale para novos cadastros; tipos, subtipos e histórico existentes não são apagados nem remodelados.

## Execução local

Backend local em `http://localhost:3000`, sem prefixo `/api`. Com o Xcode completo selecionado e o simulador iniciado, execute dentro de `app/`:

```bash
# Simulador iOS
flutter pub get
flutter run --dart-define-from-file=env/dev.json

# Emulador Android
flutter run --dart-define-from-file=env/dev.android.json
```

Se `xcode-select -p` retornar `/Library/Developer/CommandLineTools`, selecione o Xcode em **Xcode > Settings > Locations > Command Line Tools** ou execute `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`. Os plugins iOS são integrados pelo CocoaPods.

No iPhone/Android físico, crie outro arquivo JSON com `API_URL` apontando ao backend acessível pelo aparelho. No iOS, abra `ios/Runner.xcworkspace` para selecionar a equipe de assinatura ao usar aparelho físico. O HTTP local é permitido pelo ATS no iOS e apenas no manifest de debug do Android. Produção exige HTTPS no app.

A configuração de produção não deve apontar a um domínio de exemplo:

```bash
cp env/prod.example.json env/prod.json
# Edite API_URL antes de usar.
```

## Organização

- `lib/domain/models`: domínio independente da interface e do HTTP.
- `lib/data/services`: Dio, armazenamento seguro e preferências.
- `lib/data/services/api`: conversão manual dos contratos JSON.
- `lib/data/repositories`: acesso aos recursos com `Result<T>`.
- `lib/ui`: telas e ViewModels com ChangeNotifier, organizadas por funcionalidade.
- `lib/ui/core/tema`: temas claro/escuro e extensão de cores.
- `lib/routing`: autenticação, três abas preservadas e rotas de formulário.

As Views recebem as ViewModels por Provider nas rotas. O Dio centraliza JWT, `X-Carteira-Id` e uma renovação compartilhada por chamadas simultâneas. Uma troca de sessão descarta os navegadores das abas. Logout apaga tokens e a última carteira, preservando a preferência de tema do aparelho.

Carteiras usam `/contas`; tipos usam `/categorias`; lançamentos usam `/transacoes`. A carteira invisível de `/carteiras` é somente o contexto de isolamento do backend.

Criações financeiras recebem UUID gerado antes do envio e preservado em novas tentativas. Edições enviam `If-Unmodified-Since`; conflitos de versão recarregam os dados. Exclusão de carteira/tipo em uso oferece arquivamento após a recusa da API. Alterações financeiras notificam as telas de saldos e Resultados.

Valores monetários ficam em centavos `int`; conversões e operações usam intermediários `BigInt` para detectar limites, sem arredondamento por ponto flutuante. O limite nativo é 9.223.372.036.854.775.807 centavos, inferior ao máximo teórico do backend. Somente proporções e coordenadas visuais dos gráficos usam `double`. Datas de negócio seguem São Paulo (UTC-3).

Resultados exclui transferências e saldos iniciais dos totais e usa lançamentos confirmados. O saldo confirmado e a variação das operações pendentes aparecem separadamente nas carteiras.

### Offline no Android e iOS

Entre com internet e aguarde a primeira sincronização. O SQLite guarda o perfil, as contas, os tipos e o histórico do mês atual e dos dois anteriores. A cópia local é separada por usuário, API e carteira e fica disponível ao reabrir o app com a sessão restaurada.

Receitas e despesas novas, com contas e tipos existentes, podem ser gravadas offline. O app mantém a fila ao fechar e tenta sincronizá-la em primeiro plano. O botão **Sincronizar agora** permite solicitar um envio manual. A fila também mostra lançamentos rejeitados e permite ajustá-los ou descartá-los. Se o login expirar, as pendências voltam a ficar acessíveis ao autenticar o mesmo usuário.

Transferências, alterações de cadastros e edição ou exclusão de lançamentos sincronizados exigem conexão.

## Fora deste código

Recuperação de senha, ampliação do escopo offline, filtros de extrato, orçamento, recorrência, publicação nas lojas e configurações de assinatura de distribuição. A futura validação deve abranger dependências, compilação, contratos em uma API com a migration aplicada, navegação e comparação visual com o protótipo.
