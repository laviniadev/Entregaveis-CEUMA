# Requisitos e decisões — Semana 04

## Proveniência e limites

A **descrição específica do cenário atribuída pelo professor ao grupo não foi fornecida**. O cenário foi definido pela estudante: documentar conceitualmente sua API O Senhor dos Anéis, que já tem CRUD de personagens e transferência de inventário. Fonte factual: [repositório da API](https://github.com/MirnaPenaforte/APISenhorDosAneis) (README, API.md, controller/service e SQL). Fonte da estrutura da entrega: texto do exercício anexado. Qualquer meta abaixo é **proposta para discussão**, não requisito formal recebido.

## Requisitos funcionais observados (contexto do estudo)

| ID | Capacidade | Evidência |
|---|---|---|
| RF-01 | Listar, consultar, criar, substituir, editar parcialmente e excluir personagens por HTTP. | `PersonagemController`, `API.md` da API. |
| RF-02 | Transferir quantidade positiva de um item de um personagem a outro; impedir saldo insuficiente. | `InventarioController`, `InventarioService`, scripts de inventário. |
| RF-03 | Servir frontend estático para personagens. | `src/main/resources/static/index.html`; sem tela de transferência de inventário. |

## Restrições, hipóteses e RNFs

| ID | Natureza | Formulação e teste possível |
|---|---|---|
| R-01 | Restrição observada | Java/Spring Boot e PostgreSQL já são as tecnologias da versão de entrega. Diagramas não devem atribuir MongoDB, Redis, gateway ou filas ao código. |
| R-02 | Lacuna observada | Não há autenticação HTTP nem HTTPS declarados na API; roles SQL protegem o banco, não identificam usuários web. Não publicar uma instância sem revisão de segurança. |
| R-03 | Hipótese de implantação | Uma VM/máquina Linux com app Java e PostgreSQL no mesmo host é uma **proposta conceitual**, não fato implantado. Provedor, DNS, portas externas e custo `[a definir]`. |
| RNF-01 | Segurança P0 proposta | Antes de exposição pública, adicionar autenticação e autorização por operação, TLS e gestão de segredos; testar acesso negado e revisão de privilégios. Protocolo de identidade `[a definir]`. |
| RNF-02 | Confiabilidade P0 proposta | Débito e crédito devem ocorrer na mesma transação; se crédito falhar ou faltar saldo, quantidade total consistente. Testar falhas e concorrência em ambiente controlado; RTO/RPO `[a definir]`. |
| RNF-03 | Manutenibilidade P1 proposta | Responsabilidades de interface, orquestração e persistência documentadas separadamente; mudanças localizadas, testes para regressão, ADR se o desenho mudar. |
| RNF-04 | Eficiência de desempenho P2 proposta | Acompanhar P95 de GET por ID sob perfil de carga definido. **Alvo candidato**, não medido: P95 ≤ 200 ms depois de definir hardware, usuários concorrentes e dataset. |
| RNF-05 | Capacidade P2 proposta | Medir concorrência, uso de conexão e CPU antes de dimensionar. Sem volume nem orçamento fornecidos, não prometer escala horizontal/HA. |

Na ISO/IEC 25010:2023, a qualidade de produto é descrita por um modelo de nove características.[1] Usamos esse modelo para organizar os atributos; o padrão não determina que a API deva ter P95 de 200 ms, nem oferece notas para nosso cenário. *Consistência transacional* é uma propriedade técnica relacionada à correção e confiabilidade, não substitui todo o atributo de qualidade.

## Justificativa da arquitetura e trade-offs

**Decisão D1 — monólito em camadas.** O sistema existente já reúne Controllers, Services, Repository/JdbcTemplate e frontend estático num processo. Para pequeno domínio didático, isso facilita desenvolvimento e teste sem coordenação distribuída. Risco: crescer sem fronteiras modulares dificulta manutenção; mitigar com contratos e testes por caso de uso. Microsserviços foram descartados nesta fase: acrescentariam deploys e transações distribuídas sem demanda comprovada de escala independente.

**Decisão D2 — PostgreSQL relacional.** As tabelas `personagem` e `inventario` exigem FK e transferência atômica. O banco mantém integridade e roles SQL de leitura e escrita. Risco: banco e aplicação em um mesmo host geram ponto único de falha na implantação proposta. Alternativa futura: banco em nó separado, com backup e rede privada, após requisitos e orçamento.

**Decisão D3 — implantação ilustrativa de um nó.** A proposta mapeia processo Java e PostgreSQL num servidor Linux, navegador externo por HTTP em laboratório e JDBC privado. É mais simples de explicar e operar em protótipo, mas não adequada automaticamente à produção: sem TLS, autenticação HTTP, backup, monitoramento e alta disponibilidade documentados. **Não chamamos isso de deploy realizado.**

## Rastreabilidade cruzada

| Componente lógico | Local no diagrama de implantação | Contrato / dependência |
|---|---|---|
| Frontend estático | Artefato Java/Spring no nó servidor | GET / entrega HTML/JS ao navegador; inventário sem tela. |
| PersonagemController + PersonagemService | Processo Spring | HTTP JSON, chamadas internas para Repository. |
| PersonagemRepository (JPA) | Processo Spring | JDBC → PostgreSQL `personagem`. |
| InventarioController + InventarioService | Processo Spring | HTTP JSON; transação no Service. |
| JdbcTemplate | Processo Spring | JDBC → PostgreSQL `inventario` e `personagem`. |
| PostgreSQL `lotr_curso` | Serviço no mesmo host proposto | FK, constraints, roles; armazenamento e backup a definir. |

## Riscos e próximos passos (não implementados nesta atividade)

1. **Segurança HTTP:** definir identidade, autorização, TLS e tratamento de erro antes de qualquer exposição externa.
2. **Confiabilidade:** testar concorrência de transferências e falha do nó; definir backup/restore e RTO/RPO.
3. **Desempenho:** criar cenário de carga e dataset representativos; avaliar os índices sem forçar `enable_seqscan=off` fora da demonstração.
4. **Requisitos acadêmicos:** validar com o professor se a API substitui o texto de sistema destinado ao grupo; confirmar integrantes e critérios da apresentação.

## Sources

[1] ISO/IEC 25010:2023 — Product quality model. https://www.iso.org/standard/78176.html
