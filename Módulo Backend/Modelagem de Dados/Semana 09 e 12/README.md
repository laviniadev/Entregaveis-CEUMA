# Semana 09 e 12 — Grafo de recomendações e cache de carrinho

## Escopo e cenário

Esta entrega usa um e-commerce fictício de roupas. Os dados são sintéticos e servem para demonstrar consultas, não representam clientes ou compras reais.

Os arquivos desta semana ficam juntos nesta pasta:

- `01_grafo_recomendacoes.cypher` — restrições, nós, relacionamentos e consultas Neo4j.
- `02_cache_carrinho.redis` — comandos Redis para adicionar, ler, expirar, alterar e invalidar um carrinho.

## Parte 1 — Modelo de grafo

### Nós

- `Usuario`: propriedades `id` e `nome`.
- `Produto`: propriedades `id` e `nome`.

### Relacionamentos

- `(:Usuario)-[:AMIGO_DE]->(:Usuario)`: conexão de amizade. Cada conexão de exemplo é armazenada uma vez; as consultas usam o padrão sem seta (`-[:AMIGO_DE]-`) para tratar a amizade como bidirecional.
- `(:Usuario)-[:COMPROU]->(:Produto)`: registra uma compra do usuário em direção ao produto.

O script usa `MERGE` com IDs para que os nós e relacionamentos não sejam duplicados ao reexecutar a modelagem. As constraints garantem IDs únicos.

## Parte 2 — Consultas do grafo

A consulta de amigos de amigos percorre exatamente dois relacionamentos `AMIGO_DE`, encontra quem comprou o produto P001 e exclui o usuário de origem e amigos diretos. Com os dados de exemplo, Carla (U003) é amiga de Ana (U001) a dois saltos e comprou a Camiseta (P001).

A segunda consulta recomenda produtos comprados por outras pessoas que compraram algo que o usuário-alvo também comprou. Ela exclui produtos que o usuário já comprou e ordena pela quantidade de compradores em comum. É uma recomendação colaborativa simplificada, não um sistema de produção.

## Parte 3 — Cache de carrinho no Redis

### Convenção de chaves

- Usuário autenticado: `cart:user:{userId}`, por exemplo `cart:user:U001`.
- Visitante sem conta: `cart:session:{sessionId}`; use um identificador de sessão aleatório, não dados pessoais na chave.

Cada chave é um **Hash**. O campo é o ID do produto e o valor é a quantidade (inteiro armazenado como texto), por exemplo `P001 → 3`. Isso permite alterar a quantidade de um item sem reescrever o carrinho inteiro. O preço e os detalhes do produto devem ser relidos do catálogo no checkout; o cache não é a fonte de verdade para preços nem para pedidos confirmados.

O script demonstra:

- `HSET`: adicionar produto/quantidade;
- `HINCRBY`: incrementar a quantidade;
- `HGETALL`: ler todo o carrinho;
- `EXPIRE`/`TTL`: definir e verificar TTL de 24 horas (`86400` segundos), limitando carrinhos abandonados;
- `HDEL`: remover um produto do carrinho;
- `DEL`: invalidar o carrinho após checkout confirmado.

**Checkout:** primeiro confirme a gravação do pedido no banco principal; depois exclua `cart:user:{id}`. Se o pagamento falhar, não descarte o carrinho. O TTL cobre abandono; a invalidação remove o cache após compra concluída.

## Parte 4 — Reflexão

**Por que Neo4j para “amigos de amigos”?** Um banco de grafos representa nós e relações diretamente. A consulta percorre relações de amizade por dois saltos sem construir uma sequência de JOINs de tabelas associativas. Isso costuma tornar consultas relacionais profundas mais naturais e pode reduzir o custo de navegação conforme a rede cresce. Não significa que um grafo seja sempre mais rápido: consultas tabulares e transações convencionais podem se encaixar melhor em bancos relacionais.

**Por que Redis para o carrinho?** Redis mantém dados em memória e oferece leituras/escritas de baixa latência, reduzindo acessos repetidos ao banco principal enquanto o usuário edita o carrinho. O TTL descarta dados abandonados automaticamente. Redis é cache temporário, não substitui a persistência durável do pedido: no checkout, o pedido deve ser gravado no banco principal antes de invalidar o carrinho.

## Como executar

Em um Neo4j local com usuário autenticado, a partir desta pasta:

```bash
cypher-shell -u neo4j -f 01_grafo_recomendacoes.cypher
```

O `cypher-shell` solicitará a senha configurada localmente. No Neo4j Browser, também é possível abrir e executar o arquivo Cypher por blocos.

Com Redis local na porta padrão:

```bash
redis-cli < 02_cache_carrinho.redis
```

O arquivo Redis é uma sequência de comandos para uma sessão/ambiente de demonstração. Os comandos `DEL` no final simulam o checkout e deixam o carrinho vazio.

## Verificação executada

Os dois arquivos foram executados em instâncias temporárias, sem persistência compartilhada com sistemas reais:

- **Neo4j 5.26.34:** o Cypher foi executado duas vezes. Após a segunda execução, `MERGE` manteve 5 usuários, 4 produtos, 4 relações `AMIGO_DE` e 10 relações `COMPROU`, sem duplicar os dados. A consulta de amigos de amigos para Ana (U001) e Camiseta (P001) retornou Carla (U003). A consulta colaborativa retornou P001 com 2 compradores em comum e P003/P004 com 1.
- **Redis 7.4.12:** os comandos foram executados em sequência. O Hash foi lido, a quantidade de P001 aumentou de 2 para 3, `EXPIRE` definiu o TTL de 86400 segundos, e a simulação de checkout removeu a chave (`EXISTS` retornou 0).

A demonstração usa dados fictícios e instâncias temporárias; rode os scripts no ambiente do curso para repetir os resultados.

## Repositório

Os materiais ficam em uma única pasta local e no repositório da disciplina: <https://github.com/MirnaPenaforte/Entregaveis-Semanais-Banco-de-dados/tree/master/Semana%2009%20e%2012>.
