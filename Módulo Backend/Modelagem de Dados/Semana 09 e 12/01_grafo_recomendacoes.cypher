// Modelagem do grafo de recomendacoes — e-commerce ficticio de roupas
// Execute no Neo4j Browser ou com: cypher-shell -u neo4j -f 01_grafo_recomendacoes.cypher

CREATE CONSTRAINT usuario_id_unico IF NOT EXISTS
FOR (u:Usuario)
REQUIRE u.id IS UNIQUE;

CREATE CONSTRAINT produto_id_unico IF NOT EXISTS
FOR (p:Produto)
REQUIRE p.id IS UNIQUE;

MERGE (ana:Usuario {id: 'U001'}) SET ana.nome = 'Ana';
MERGE (bruno:Usuario {id: 'U002'}) SET bruno.nome = 'Bruno';
MERGE (carla:Usuario {id: 'U003'}) SET carla.nome = 'Carla';
MERGE (diego:Usuario {id: 'U004'}) SET diego.nome = 'Diego';
MERGE (elisa:Usuario {id: 'U005'}) SET elisa.nome = 'Elisa';

MERGE (camiseta:Produto {id: 'P001'}) SET camiseta.nome = 'Camiseta';
MERGE (calca:Produto {id: 'P002'}) SET calca.nome = 'Calça jeans';
MERGE (bone:Produto {id: 'P003'}) SET bone.nome = 'Boné';
MERGE (tenis:Produto {id: 'P004'}) SET tenis.nome = 'Tênis';

// A amizade é armazenada uma vez por par; as consultas usam padrão sem seta.
MATCH (a:Usuario {id: 'U001'}), (b:Usuario {id: 'U002'})
MERGE (a)-[:AMIGO_DE]->(b);
MATCH (a:Usuario {id: 'U002'}), (b:Usuario {id: 'U003'})
MERGE (a)-[:AMIGO_DE]->(b);
MATCH (a:Usuario {id: 'U003'}), (b:Usuario {id: 'U004'})
MERGE (a)-[:AMIGO_DE]->(b);
MATCH (a:Usuario {id: 'U004'}), (b:Usuario {id: 'U005'})
MERGE (a)-[:AMIGO_DE]->(b);

MATCH (u:Usuario {id: 'U001'}), (p:Produto {id: 'P002'})
MERGE (u)-[:COMPROU]->(p);
MATCH (u:Usuario {id: 'U002'}), (p:Produto {id: 'P001'})
MERGE (u)-[:COMPROU]->(p);
MATCH (u:Usuario {id: 'U002'}), (p:Produto {id: 'P002'})
MERGE (u)-[:COMPROU]->(p);
MATCH (u:Usuario {id: 'U002'}), (p:Produto {id: 'P003'})
MERGE (u)-[:COMPROU]->(p);
MATCH (u:Usuario {id: 'U003'}), (p:Produto {id: 'P001'})
MERGE (u)-[:COMPROU]->(p);
MATCH (u:Usuario {id: 'U003'}), (p:Produto {id: 'P002'})
MERGE (u)-[:COMPROU]->(p);
MATCH (u:Usuario {id: 'U004'}), (p:Produto {id: 'P002'})
MERGE (u)-[:COMPROU]->(p);
MATCH (u:Usuario {id: 'U004'}), (p:Produto {id: 'P004'})
MERGE (u)-[:COMPROU]->(p);
MATCH (u:Usuario {id: 'U005'}), (p:Produto {id: 'P003'})
MERGE (u)-[:COMPROU]->(p);
MATCH (u:Usuario {id: 'U005'}), (p:Produto {id: 'P004'})
MERGE (u)-[:COMPROU]->(p);

// 1. Amigos de amigos (dois saltos) que compraram o produto P001.
MATCH (origem:Usuario {id: 'U001'})-[:AMIGO_DE*2]-(recomendado:Usuario)
      -[:COMPROU]->(produto:Produto {id: 'P001'})
WHERE origem <> recomendado
  AND NOT (origem)-[:AMIGO_DE]-(recomendado)
RETURN DISTINCT recomendado.id AS usuarioId,
       recomendado.nome AS usuario,
       produto.id AS produtoId,
       produto.nome AS produto;

// 2. Recomendacao colaborativa: produtos comprados por quem compartilha compras
// com U001; exclui produtos que U001 ja comprou.
MATCH (alvo:Usuario {id: 'U001'})-[:COMPROU]->(interesse:Produto)
      <-[:COMPROU]-(outro:Usuario)-[:COMPROU]->(recomendado:Produto)
WHERE alvo <> outro
  AND NOT (alvo)-[:COMPROU]->(recomendado)
RETURN recomendado.id AS produtoId,
       recomendado.nome AS produto,
       count(DISTINCT outro) AS compradoresEmComum,
       collect(DISTINCT interesse.nome) AS interessesCompartilhados
ORDER BY compradoresEmComum DESC, produto ASC;
