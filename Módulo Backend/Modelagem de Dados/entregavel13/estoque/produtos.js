// Execute com mongosh em uma instância de testes.
const estoque = db.getSiblingDB('erp_estoque');
estoque.produtos.updateOne(
  { _id: 'celular-1' },
  { $set: { nome: 'Celular', quantidade: 10, especificacoes: { tela: '6,1 polegadas', bateria: '4000 mAh' } } },
  { upsert: true }
);
estoque.produtos.updateOne(
  { _id: 'camiseta-1' },
  { $set: { nome: 'Camiseta', quantidade: 20, especificacoes: { tamanho: 'M', cor: 'Azul' } } },
  { upsert: true }
);
printjson(estoque.produtos.find({ _id: { $in: ['celular-1', 'camiseta-1'] } }).toArray());
