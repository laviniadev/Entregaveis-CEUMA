# Arquitetura de dados de um ERP — Semana 13

## Contextos delimitados

Cada contexto é responsável pelos seus dados e pelas suas regras. Os identificadores de cliente, produto e pedido permitem relacionar as informações sem compartilhar tabelas ou coleções entre contextos.

| Contexto | Limite e entidades principais | SGBD e justificativa |
|---|---|---|
| Vendas | Mantém a sessão do **Carrinho**, seus itens e a intenção de compra do cliente. A conclusão gera um **Pedido** durável. | **Redis**, chave-valor em memória, oferece acesso rápido ao carrinho e TTL para remover sessões abandonadas. É armazenamento temporário: o pedido concluído deve ser salvo em armazenamento durável antes de retirar o carrinho. |
| Estoque | Responsável por **Produto**, suas especificações e quantidade disponível. Decide se há unidades suficientes para uma venda. | **MongoDB**, orientado a documentos: um celular pode ter tela e bateria, enquanto uma camiseta tem tamanho e cor. Atributos diferentes ficam no próprio documento, sem exigir tabelas adicionais para cada categoria. |
| Financeiro | Responsável por **Fatura** e **Conta do cliente**, incluindo valores, saldo e registros financeiros. | **PostgreSQL**, relacional: transações ACID, restrições e valores decimais exatos ajudam a preservar a consistência das operações financeiras. |

## Como executar os exemplos

Use instâncias de teste. Os comandos abaixo partem da pasta `entregavel13`; PostgreSQL, MongoDB e Redis precisam estar disponíveis e em execução. Ajuste conexão, usuário e autenticação para o seu ambiente.

### Financeiro — PostgreSQL

```bash
psql -d erp_teste -f financeiro/faturas.sql
psql -d erp_teste -f financeiro/transacao.sql
```

Crie antes o banco de testes `erp_teste`. Em um banco vazio, `faturas.sql` insere duas faturas e a soma é **400,00**. O bônus cria uma conta com saldo de 100,00 e tenta debitar 150,00: a exceção é esperada, a transação é abortada, `COMMIT` resulta em rollback e a consulta final mostra saldo 100,00. Para observar sucesso, troque os dois valores `150.00` por um valor não superior ao saldo. O `UPDATE` condicional é atômico e evita que débitos concorrentes gastem o mesmo saldo.

Os exemplos usam IDs fixos e `ON CONFLICT DO NOTHING`: para repetir os resultados iniciais, use um banco vazio. O script de faturas soma todas as faturas existentes, inclusive outras já cadastradas. Não use `psql -v ON_ERROR_STOP=1` no exemplo de falha se quiser que ele execute também a consulta final.

### Estoque — MongoDB

```bash
mongosh estoque/produtos.js
```

O script grava dois documentos no banco `erp_estoque` e apresenta suas especificações diferentes. Os IDs fixos permitem repetir o exemplo, mas sobrescrevem os campos de exemplo desses dois produtos.

### Vendas — Redis

```bash
redis-cli < vendas/carrinho.redis
```

O hash da sessão associa produtos a quantidades. A leitura mostra os itens e `TTL` mostra o tempo restante, próximo de 3.600 segundos. O script atualiza a chave de exemplo `carrinho:semana13:cliente:1`, que expira após uma hora; campos preexistentes nessa chave não são removidos.

## Integração assíncrona

1. Ao finalizar a compra, Vendas valida a solicitação e registra o pedido de forma durável junto de um evento `PedidoCriado` em uma outbox na mesma transação. Só depois remove o carrinho do Redis. Um publicador envia o evento da outbox a uma fila ou broker.
2. Estoque consome o evento e tenta reservar as quantidades com atualizações condicionais. Emite `EstoqueReservado` ou `EstoqueInsuficiente`. Se vários produtos estiverem envolvidos, a reserva deve ser atômica ou compensada caso algum item falhe.
3. Após `EstoqueReservado`, Financeiro consome o evento e registra a fatura em sua própria transação, emitindo o resultado. Se estoque ou faturamento falhar, o pedido é cancelado ou fica pendente e reservas feitas são liberadas por eventos de compensação.

Os eventos incluem ID único e ID do pedido; consumidores registram eventos processados para evitar efeitos duplicados em reentregas. Retentativas e uma fila de erros tratam falhas. Os contextos ficam temporariamente inconsistentes até a conclusão do fluxo; não existe uma transação ACID única envolvendo os três bancos. A outbox e o armazenamento durável do pedido são componentes propostos para uma aplicação real, não implementados nestes scripts.

## Reflexão: persistência poliglota

Persistência poliglota é usar diferentes tecnologias de armazenamento no mesmo sistema, escolhidas conforme as necessidades de cada contexto. Um carrinho exige acesso rápido e expiração; um catálogo precisa acomodar atributos variados; faturas e saldos exigem integridade e transações. Um único banco pode atender a vários desses casos, mas pode tornar a modelagem ou a operação menos adequada para alguns padrões de acesso. Usar bancos diferentes também traz custos de operação, integração e consistência entre contextos.

O teorema CAP trata do compromisso entre consistência e disponibilidade **durante uma partição de rede**; ele não classifica automaticamente PostgreSQL, MongoDB ou Redis como CP ou AP em qualquer configuração. As garantias concretas dependem da configuração e das decisões da aplicação.

## Repositório

[Repositório no GitHub](https://github.com/pedrolcsdev/techx) — a pasta `banco-de-dados/entregavel13` estará disponível no GitHub após o envio das alterações.
