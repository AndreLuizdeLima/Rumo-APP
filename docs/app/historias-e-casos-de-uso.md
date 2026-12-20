# Rumo: histórias de usuário e casos de uso

19/12/2026 · Andre Luiz de Lima · origem: https://claude.ai/artifact/SgsFrPt7ZavtMC8h2L48bC

## Escopo da v1

A primeira versão do Rumo é um app mobile em **Flutter e Dart**. Ela cobre cinco coisas: cadastro e acesso, carteiras (com banco opcional), tipos de despesa e receita, lançamentos de entrada e saída que alteram o saldo na hora, e transferências entre carteiras.

O app usa o vocabulário do usuário, e cada termo corresponde a algo que o backend já tem:

| No app | No backend | Observação |
| --- | --- | --- |
| Carteira | `Conta` (`/contas`) | Tipo corrente, poupança, dinheiro ou investimento. Falta o campo **banco** (ver ajustes no backend). |
| Tipo de despesa ou receita | `Categoria` (`/categorias`) | Nível único, sem subtipos: Gasolina é um tipo ao lado de Transporte. |
| Lançamento | `Transacao` do tipo `ENTRADA` ou `SAIDA` | Valor sempre positivo; o tipo define se entra ou sai. |
| Transferência | `Transacao` do tipo `TRANSFERENCIA` | Sai de uma carteira e entra em outra no mesmo registro. |
| (não aparece) | `Carteira` do backend | Agrupa os dados do usuário. Cada usuário tem uma, criada no cadastro, e o app não precisa mostrá-la. |

A “carteira” do usuário corresponde à `Conta` do backend porque a transferência só funciona entre contas do mesmo grupo de dados. Assim, nenhuma regra do backend precisa mudar para a v1, só o campo de banco.

A v1 funciona com internet. O uso offline fica para depois, mas o app já gera o ID de cada registro para que um reenvio não duplique o lançamento.

Prioridades: **Must** é obrigatório na v1, **Should** entra se der tempo e **Could** fica para a versão seguinte.

## Histórias de usuário

A v1 tem 22 histórias em 5 épicos: 19 Must, 2 Should e 1 Could. O ator é sempre o usuário do app, ou o visitante antes do cadastro.

### E1. Cadastro e acesso

| ID | Prioridade | História | Critérios de aceite | Backend |
| --- | --- | --- | --- | --- |
| HU01 | Must | Como visitante, quero me cadastrar com nome, e-mail e senha para começar a usar o Rumo. | Nome até 100 caracteres; e-mail válido e único; senha com no mínimo 8 caracteres; e-mail já usado mostra erro claro; ao concluir, entro logado e vou para “Crie sua primeira carteira”. | Pronto |
| HU02 | Must | Como usuário, quero entrar com e-mail e senha. | Erro genérico para credencial inválida; após 10 tentativas por minuto aparece aviso para aguardar. | Pronto |
| HU03 | Must | Como usuário, quero continuar logado ao reabrir o app. | Renovação automática do acesso a cada 15 min; sessão vale 30 dias; ao expirar, volto ao login. | Pronto |
| HU04 | Must | Como usuário, quero sair da conta. | Tokens apagados do aparelho; volto ao login. | Só no app |
| HU05 | Must | Como usuário, quero excluir minha conta e meus dados. | Pede a senha e confirma; apaga tudo; exigido pela App Store e pelo Google Play para apps com cadastro. | Pronto |
| HU06 | Could (fora da v1) | Como usuário, quero redefinir a senha quando esquecê-la. | Código ou link por e-mail com validade curta; não revela se o e-mail existe. | **Falta** |

### E2. Carteiras

| ID | Prioridade | História | Critérios de aceite | Backend |
| --- | --- | --- | --- | --- |
| HU07 | Must | Como usuário, quero criar uma ou mais carteiras para separar onde meu dinheiro está. | Nome obrigatório (até 100); tipo: conta corrente, poupança, dinheiro ou investimento; cor e ícone opcionais; saldo inicial opcional, que vira um lançamento “Saldo inicial”. | Pronto |
| HU08 | Must | Como usuário, quero informar em qual banco a carteira está, ou deixar sem banco. | Campo opcional; lista dos bancos mais usados com busca; carteira do tipo dinheiro não pede banco; o banco aparece no card da carteira. | **Falta o campo** |
| HU09 | Must | Como usuário, quero ver minhas carteiras com o saldo de cada uma e o total. | Saldo calculado pelos lançamentos; total soma as carteiras marcadas para entrar no total. | Pronto |
| HU10 | Should | Como usuário, quero editar nome, tipo, banco, cor e ícone de uma carteira. | Saldo inicial não é editável aqui. | Pronto (falta só o banco) |
| HU11 | Should | Como usuário, quero remover uma carteira que não uso mais. | Sem lançamentos: excluir. Com lançamentos: arquivar, mantendo o histórico. | Pronto |

### E3. Tipos de despesa e receita

| ID | Prioridade | História | Critérios de aceite | Backend |
| --- | --- | --- | --- | --- |
| HU12 | Must | Como usuário, quero já ter tipos básicos de despesa e receita prontos. | 6 tipos padrão, todos editáveis: Alimentação, Moradia e Transporte (despesa); Salário, Freelance e Rendimentos (receita). | Pronto (criados no cadastro) |
| HU13 | Must | Como usuário, quero cadastrar meus próprios tipos, como Gasolina. | Nome até 60; escolho despesa ou receita; todos os tipos ficam no mesmo nível, sem subtipos; nome repetido no mesmo sentido mostra aviso. | Pronto |
| HU14 | Must | Como usuário, quero criar um tipo novo no meio de um lançamento, quando ele não existe. | No seletor de tipo há “+ Novo tipo”; o tipo nasce com o mesmo sentido do lançamento (despesa ou receita) e já fica selecionado; o lançamento em edição não se perde. | Pronto |
| HU15 | Must | Como usuário, quero renomear ou arquivar tipos. | Tipo com lançamentos só pode ser arquivado; arquivado some do seletor. | Pronto |

### E4. Lançamentos

| ID | Prioridade | História | Critérios de aceite | Backend |
| --- | --- | --- | --- | --- |
| HU16 | Must | Como usuário, quero lançar uma saída: valor, carteira, tipo de despesa e descrição. | Valor maior que zero com até 2 casas; data padrão hoje, sem data futura; tipo de despesa obrigatório. | Pronto |
| HU17 | Must | Como usuário, quero lançar uma entrada: valor, carteira, tipo de receita e descrição. | Mesmas regras da HU16 com tipo de receita. | Pronto |
| HU18 | Must | Como usuário, quero ver o saldo da carteira mudar assim que lanço. | Após salvar, saldo da carteira e total atualizados sem reabrir a tela. | Pronto |
| HU19 | Must | Como usuário, quero ver os lançamentos de uma carteira. | Lista do mais recente ao mais antigo, com valor, tipo, descrição e data; entradas em verde e saídas em vermelho; rolagem paginada. | Pronto |
| HU20 | Must | Como usuário, quero excluir um lançamento feito por engano. | Confirmação; o saldo volta na hora. | Pronto |
| HU21 | Must | Como usuário, quero editar um lançamento. | Mesmas validações da criação; saldo recalculado. | Pronto |

### E5. Transferências

| ID | Prioridade | História | Critérios de aceite | Backend |
| --- | --- | --- | --- | --- |
| HU22 | Must | Como usuário, quero transferir um valor de uma carteira para outra. | Origem e destino diferentes; sem tipo de despesa; o saldo de uma diminui e o da outra aumenta no mesmo instante; não conta como gasto nem receita; aparece nas duas listas. | Pronto |

## Casos de uso

Seis casos de uso cobrem a v1, na ordem em que o usuário os encontra.

| ID | Caso de uso | Histórias | Endpoints |
| --- | --- | --- | --- |
| UC01 | Cadastrar-se | HU01 | `POST /auth/cadastro` |
| UC02 | Entrar, manter sessão e sair | HU02 a HU05 | `POST /auth/login`, `POST /auth/refresh`, `DELETE /usuarios/me` |
| UC03 | Criar carteira | HU07 a HU11 | `POST /contas`, `GET /contas/saldos` |
| UC04 | Lançar entrada ou saída | HU12 a HU18 | `POST /transacoes`, `POST /categorias` |
| UC05 | Transferir entre carteiras | HU22 | `POST /transacoes` |
| UC06 | Consultar e corrigir lançamentos | HU19 a HU21 | `GET /transacoes?contaId=`, `PATCH` e `DELETE /transacoes/:id` |

### UC01. Cadastrar-se

- **Ator:** visitante.
- **Pós-condição:** usuário criado e logado, com os tipos padrão e a carteira “Dinheiro” que o backend cria hoje no cadastro.

1. O visitante toca em “Criar conta” e informa nome, e-mail e senha.
2. O app valida os campos e envia o cadastro.
3. O backend cria o usuário e os tipos padrão e devolve os tokens.
4. O app guarda os tokens e abre “Crie sua primeira carteira” (UC03).

Exceções:

- **2a.** Campo inválido: erro no campo, sem enviar.
- **3a.** E-mail já cadastrado: o app oferece “Entrar”.
- **3b.** Muitas tentativas (429) ou sem internet: mensagem e opção de tentar de novo.

### UC02. Entrar, manter sessão e sair

- **Ator:** usuário.

1. O usuário informa e-mail e senha; o app guarda os tokens e abre a tela de carteiras.
2. Quando uma chamada volta 401, o app renova o acesso uma vez e repete a chamada.
3. Ao tocar em “Sair”, o app apaga os tokens e volta ao login.

Exceções:

- **1a.** Credencial inválida ou conta desativada: “E-mail ou senha inválidos”.
- **2a.** Renovação falhou (sessão de 30 dias expirada ou conta desativada): volta ao login.
- **A.** Excluir conta: em Perfil, o usuário confirma com a senha; o app apaga os dados locais e volta ao início.

### UC03. Criar carteira

- **Ator:** usuário logado.
- **Pós-condição:** carteira listada com o saldo informado.

1. O usuário toca em “Nova carteira”.
2. Informa o nome e escolhe o tipo (conta corrente, poupança, dinheiro ou investimento).
3. Opcionalmente escolhe o banco na lista ou marca “Sem banco”.
4. Opcionalmente informa o saldo atual da carteira.
5. O app envia a carteira; se houver saldo, o backend cria o lançamento “Saldo inicial”.
6. O app volta à lista e mostra a carteira com o saldo e o total atualizado.

Exceções:

- **3a.** Tipo dinheiro: o campo banco fica oculto.
- **3b.** Banco não está na lista: o usuário digita o nome.
- **5a.** Erro de validação ou de rede: o formulário continua preenchido para nova tentativa.

### UC04. Lançar entrada ou saída

- **Ator:** usuário logado com ao menos uma carteira.
- **Pós-condição:** lançamento salvo e saldo da carteira atualizado.

1. O usuário toca em “+” e escolhe Saída ou Entrada.
2. Digita o valor.
3. Escolhe a carteira (vem pré-selecionada a última usada).
4. Escolhe o tipo, com os de despesa para saída e os de receita para entrada.
5. Escreve a descrição; a data vem como hoje e pode ser alterada para um dia passado.
6. O app gera o ID, valida e envia o lançamento.
7. O app mostra o novo saldo da carteira na mesma tela.

Fluxos alternativos e exceções:

- **4a.** O tipo não existe: o usuário toca em “+ Novo tipo”, informa só o nome (por exemplo Gasolina). O app cria o tipo com o mesmo sentido do lançamento, seleciona-o e volta ao passo 5 com os dados preservados.
- **6a.** Data futura ou valor inválido: erro no campo.
- **6b.** Falha de rede: o app reenvia com o mesmo ID, sem duplicar.
- **6c.** A carteira ou o tipo foi arquivado em outro aparelho (400): o app pede para escolher outro.

### UC05. Transferir entre carteiras

- **Ator:** usuário logado com ao menos duas carteiras.
- **Pós-condição:** saldo da origem diminui e o do destino aumenta no mesmo valor.

1. O usuário toca em “+” e escolhe Transferência.
2. Informa o valor, a carteira de origem e a de destino.
3. Descrição opcional; o app sugere “Transferência para \<destino>”.
4. O app envia uma única transação de transferência.
5. Os dois saldos são atualizados e a transferência aparece na lista das duas carteiras.

Exceções:

- **2a.** Origem igual ao destino: o app não deixa escolher a mesma carteira.
- **2b.** Só existe uma carteira: o app sugere criar outra (UC03).

### UC06. Consultar e corrigir lançamentos

- **Ator:** usuário logado.

1. O usuário toca em uma carteira e vê seus lançamentos, do mais recente ao mais antigo.
2. Toca em um lançamento para ver os detalhes.
3. Escolhe “Excluir”, confirma, e o saldo volta na hora.

Alternativos:

- **3a.** Editar: o app abre o formulário do UC04 preenchido e salva as mudanças.
- **3b.** Lançamento “Saldo inicial”: pode ser excluído ou editado como os demais.

## Regras de negócio e requisitos não funcionais

As regras já estão no backend; o app também as valida antes de enviar, para mostrar o erro no campo.

| ID | Regra |
| --- | --- |
| RN01 | O saldo da carteira não é digitado: é o saldo inicial mais as entradas, menos as saídas, mais ou menos as transferências. |
| RN02 | O valor de um lançamento é sempre positivo, com até 2 casas; o sentido vem de Entrada ou Saída. |
| RN03 | Saída usa só a carteira de origem; entrada usa só a de destino; transferência usa as duas, diferentes. |
| RN04 | Entrada e saída exigem um tipo compatível (receita ou despesa); transferência não tem tipo. |
| RN05 | A data do lançamento não pode ser futura (fuso de São Paulo). |
| RN06 | Carteira ou tipo com lançamentos não é excluído, só arquivado. |
| RN07 | Tipos têm um único nível, sem subtipos. Despesa ou receita é escolhido na criação e não muda depois. |
| RN08 | Cada usuário só vê os próprios dados; o administrador nunca vê carteiras nem valores. |

| ID | Requisito não funcional |
| --- | --- |
| RNF01 | App em Flutter e Dart para Android e iOS. |
| RNF02 | Lançar uma despesa leva no máximo 3 toques além de digitar valor e descrição. |
| RNF03 | Dinheiro tratado como decimal exato (pacote `decimal`, nunca `double`) e exibido em R$ no formato brasileiro. |
| RNF04 | Tokens guardados com `flutter_secure_storage` (Keychain no iOS e Keystore no Android). |
| RNF05 | Cada registro nasce com UUID gerado no app, para que um reenvio não duplique. |
| RNF06 | Interface em português, com as cores do Rumo, contraste AA e rótulos de acessibilidade. |

## Ajustes no backend, fora da v1 e decisões

Para a v1, o backend precisa de dois ajustes obrigatórios: o campo de banco na carteira e os tipos em nível único. O resto já existe.

| Ajuste | Prioridade | Proposta |
| --- | --- | --- |
| Banco da carteira (HU08) | Must | Colunas opcionais `bancoCodigo` (código COMPE, 3 dígitos) e `bancoNome` (até 100) em `conta`, com migration e DTOs de criação e edição. O app traz a lista de bancos; nome livre cobre banco fora da lista. |
| Recuperar senha (HU06) | Depois da v1 | Pedido de código por e-mail e redefinição com token de uso único. Exige um serviço de e-mail. |
| Mensagem de conta desativada | Could | Hoje login e renovação respondem igual para conta desativada; um código próprio deixaria o app explicar. |
| Tipos em nível único | Must | Trocar o seed do cadastro (hoje 10 de despesa e 4 de receita, com Mercado e Restaurantes como subtipos de Alimentação) pelos 6 tipos da HU12, sem subtipos, e recusar categoriaPaiId nos DTOs. A coluna pode ficar no banco, sem uso, até haver real necessidade. |

Fica fora da v1, mesmo com suporte no backend: resumo mensal com gráfico por tipo, uso offline com sincronização, ajuste de saldo e filtros e busca no extrato. Fora do backend também: orçamento por tipo, metas, lançamentos recorrentes, cartão de crédito com fatura e carteira compartilhada.

Decisões tomadas em 19/12/2026:

| Tema | Decisão |
| --- | --- |
| Dados criados no cadastro | O cadastro cria a carteira “Dinheiro” e tipos básicos, com 3 de despesa e 3 de receita, todos editáveis pelo usuário (HU12 e HU15). |
| Tipos | Nível único, sem subtipos. |
| Editar lançamento | Entra na v1 (HU21, Must). |
| Datas futuras | Não entram na v1; a data continua limitada a hoje (RN05). |
| Recuperar senha | Não entra na v1: primeiro validar o app com usuários (HU06). |
