# Semana 04 — Projeto final: arquitetura da API O Senhor dos Anéis

**Entrega conceitual, sem código nesta pasta.** Estudo de caso derivado da API de personagens existente em [MirnaPenaforte/APISenhorDosAneis](https://github.com/MirnaPenaforte/APISenhorDosAneis). A API original possui CRUD de personagens e uma transferência transacional de itens do inventário; frontend estático, Java/Spring Boot e PostgreSQL. A arquitetura aqui documentada é uma **proposta para apresentação**, não prova de implantação. Repositório desta atividade: https://github.com/MirnaPenaforte/Entregaveis-semanais-ArquiteturaDeSoftware/tree/main/Semana%2004 . Autoria acadêmica e revisão final: Mirna Penaforte, com assistência de IA na elaboração dos materiais.

> **Limite do enunciado disponível:** a descrição textual específica do sistema que o professor atribuiria ao grupo **não foi anexada**; usamos a API da Mirna como cenário substituto, conforme orientação dela. Grupo, orçamento, equipe, público-alvo, volume, provedor e metas oficiais são `[a definir/confirmar]`. O peer review de outros grupos exige acesso às entregas deles; há rubrica pronta, mas nenhuma avaliação inventada.

## 1. Cenário, RNFs e restrições

A pessoa usuária navega pelo frontend ou chama a API HTTP para consultar/cadastrar personagens. A operação de inventário transfere quantidades entre personagens, com débito e crédito na mesma transação PostgreSQL. A solução deve manter consistência do estoque e documentar os riscos de segurança do protótipo. O código **não possui autenticação HTTP**, HTTPS, backup ou alta disponibilidade. O enunciado diz que o projeto final é conceitual e deve conter componentes, implantação, atributos de qualidade, pitch e rubrica. Os detalhes em [`docs/requisitos-e-decisoes.md`](./docs/requisitos-e-decisoes.md) separam evidência da API, hipótese e meta proposta.

| Prioridade | Atributo ISO/IEC 25010:2023 | Justificativa no cenário | Critério de avaliação proposto (não medido) |
|---|---|---|---|
| P0 | Segurança (confidencialidade, integridade) | CRUD e transferência por HTTP ainda sem autenticação de cliente; acesso indevido pode alterar dados. | Antes de exposição pública: autenticação/autorização HTTP e TLS; testar 401/403 em operações mutáveis; segredos fora do Git. Política de identidade `[a definir]`. |
| P0 | Confiabilidade / correção funcional | Transferência de estoque não pode debitar sem creditar ou permitir saldo negativo. | Teste de falha no crédito e saldo insuficiente: estado anterior preservado; testes concorrentes e recuperação `[a definir]`. |
| P1 | Manutenibilidade (modificabilidade) | A base já separa Controller, Service, Repository e persistência; projeto acadêmico pequeno. | Mudar regra de transferência sem mexer na camada de frontend; revisão e testes automatizados. |
| P2 | Eficiência de desempenho (comportamento temporal) | Consultas frequentes de personagem e inventário precisam de tempo de resposta adequado, sem escala informada. | **Meta candidata a validar:** GET por ID P95 ≤ 200 ms em ambiente de referência e carga definidos posteriormente; medir antes de assumir compromisso. |
| P2 | Capacidade / escalabilidade | Não há evidência de necessidade de microsserviços ou carga elevada. | Medir uso de CPU, conexões e latência; escala horizontal só após revisão do banco e testes. Capacidade-alvo `[a definir]`. |

A ISO/IEC 25010:2023 define um modelo de qualidade de produto com nove características, não metas prontas para esta API.[1] As prioridades e critérios acima são decisões **propostas para este caso**, não exigências oficiais da norma nem valores fornecidos pelo professor.

## 2. Diagramas e consistência

- [Diagrama de componentes (PNG)](./diagramas/componentes.png) · [fonte vetorial SVG](./diagramas/componentes.svg): navegador; frontend estático; Controller → Service → Repository/JdbcTemplate; PostgreSQL. Setas distinguem HTTP, chamadas internas e SQL. Não introduz mensageria nem serviços não implementados.
- [Diagrama de implantação UML (PNG)](./diagramas/implantacao.png) · [fonte vetorial SVG](./diagramas/implantacao.svg): **proposta didática** de um nó Linux (VM ou máquina local) com o processo Java/Spring e o PostgreSQL no mesmo host, ligação JDBC privada e navegador externo. O provedor, armazenamento persistente, proteção de rede e backup permanecem a definir.

**Rastreabilidade:** frontend, Controllers, Services, JPA e JdbcTemplate do diagrama de componentes ficam no processo Spring do nó de aplicação; `personagem` e `inventario` ficam em `lotr_curso` no nó de banco do mesmo host. O cliente navega de fora do nó. O desenho é uma hipótese de implantação de custo/complexidade reduzidos, **não** um registro de VM/contêiner já criado. Uma exposição real exigiria TLS, autenticação/autorizações HTTP, segredos, firewall, backup/restore e observabilidade. A proposta de host único não entrega alta disponibilidade; para HA seria necessário novo desenho e custo.

### Decisão e alternativas

Escolhemos **monólito em camadas com banco relacional** para documentação do protótipo: a transação de inventário fica numa fronteira ACID, e o pequeno escopo não justifica operação distribuída. Alternativas: microsserviços (escala independente, porém distribuição de dados/consistência e operação mais complexas); servidor de banco separado (isolamento e operação melhores, custo/infra extra); apenas SQLite local (simples, mas não ilustra roles do SGBD). Essas são comparações conceituais, não benchmark. A separação física de banco é possível depois de medir requisitos e orçamento.

## 3. Apresentação e peer review

- [Slides PDF para pitch de 10 a 15 minutos](./apresentacao/pitch-arquitetura-lotr.pdf), com sequência de cenário → RNFs → diagramas → decisão → riscos → próximos passos. [Roteiro de fala e tempos](./apresentacao/roteiro.md). A apresentação oral ao professor/grupo **não foi realizada** por esta entrega de arquivos.
- [Rubrica de peer review](./docs/rubrica-peer-review.md): critérios, escala, campo para evidências, pontos fortes e melhorias. **Sem nota para outros grupos:** avaliar somente após ler seus materiais.

## 4. Reflexão

**Para que serve o diagrama de implantação em infraestrutura/DevOps?** Ele mapeia cada componente lógico em um nó, processo e conexão concretos. Assim a equipe identifica portas, fronteiras de rede, dependências do banco, necessidade de persistência, segredos e pontos únicos de falha antes de provisionar e operar. Aqui, o host único torna visível o risco de indisponibilidade conjunta da aplicação e do banco.

**Por que o peer review ajuda a aprender arquitetura?** Ao aplicar critérios a propostas de colegas, precisamos confrontar requisitos com decisões e procurar lacunas (por exemplo, uma transferência crítica sem transação, ou uma alegação de alta disponibilidade com um único nó). Dar feedback com evidência e reconhecer trade-offs desenvolve senso crítico; receber feedback permite revisar hipóteses. Não se trata de declarar uma arquitetura universalmente melhor, e sim de justificar adequação ao cenário.

## Fontes e estado

O mapeamento factual da API provém do [README](https://github.com/MirnaPenaforte/APISenhorDosAneis/blob/main/README.md), [API.md](https://github.com/MirnaPenaforte/APISenhorDosAneis/blob/main/API.md), `InventarioService.java` e scripts de banco daquele repositório. A atividade foi descrita no enunciado anexado pela estudante. Não foi demonstrado deploy real nem execução de peer review.

## Sources

[1] ISO/IEC 25010:2023 — Systems and software engineering — Systems and software Quality Requirements and Evaluation (SQuaRE) — Product quality model. https://www.iso.org/standard/78176.html
