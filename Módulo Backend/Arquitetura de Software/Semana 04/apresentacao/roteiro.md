# Roteiro do pitch — 11 slides, ~12 minutos

**Ajuste à sua própria fala.** A duração estimada soma 11,8 minutos, dentro da faixa pedida de 10–15 minutos; ensaie com cronômetro. A apresentação não foi realizada por este arquivo. Os slides estão em `pitch-arquitetura-lotr.pdf`.

| Slide | Tempo | Fala sugerida e transição |
|---|---:|---|
| 1. Abertura | 1 min | “Vou apresentar a arquitetura conceitual da API de personagens que já desenvolvi. Como não recebi aqui a descrição textual do sistema do grupo, adotei essa API para o estudo, conforme minha escolha. O desenho não representa um deploy já feito.” |
| 2. Cenário | 1 min | “A API permite CRUD de personagens e transferência de inventário. A segunda operação é crítica: se debitarmos a origem sem creditar o destino, a quantidade fica inconsistente.” |
| 3. Prioridades | 1,3 min | “Coloquei segurança e confiabilidade/correção como P0. Ainda não há autenticação HTTP, então não posso defender publicação aberta; transferência precisa ser atômica. Manutenibilidade é P1 e desempenho/capacidade P2, porque não temos volume.” |
| 4. Critérios | 1,2 min | “Para transformar essas prioridades em critérios, proponho negar operações mutáveis sem autorização e testar rollback. O P95 de 200 ms é apenas uma meta candidata; só faria sentido depois de definir hardware, carga e dataset.” |
| 5. Componentes | 1,3 min | “No diagrama, o navegador acessa o frontend estático ou a API. Personagens passam por Controller, Service e JPA. Inventário passa por Controller, Service transacional e JdbcTemplate. Ambos vão ao mesmo PostgreSQL.” |
| 6. Decisão | 1 min | “Mantive a arquitetura em camadas e um processo: é uma solução simples para este escopo e preserva uma transação única. Não adicionei microsserviços nem mensageria só para parecer mais moderno.” |
| 7. Implantação | 1,3 min | “Aqui faço a ponte do lógico ao físico. A proposta põe o processo Java e o PostgreSQL num único servidor Linux; o navegador está fora. JPA e JDBC usam uma ligação privada ao banco. Essa infraestrutura ainda não foi provisionada.” |
| 8. Limites | 1 min | “Um host único é ponto único de falha. HTTP 8080 é apenas contexto de laboratório; antes de exposição pública faltam TLS, autenticação, gestão de segredos, backup e plano de recuperação.” |
| 9. Alternativas | 1 min | “Microsserviços ofereceriam escala independente, mas encareceriam operação e consistência. Banco em outro nó traria isolamento com custo adicional. SQLite era simples no protótipo, mas não atenderia à demonstração de roles PostgreSQL.” |
| 10. Peer review | 1 min | “A rubrica avalia cenário, RNFs, os dois diagramas, coerência e decisões com evidência. Sem acesso a outros grupos, não atribuí nota; ela está pronta para ser aplicada e para receber comentários objetivos.” |
| 11. Fechamento | 0,7 min | “Documentei a arquitetura existente e explicitei uma implantação possível, não realizada. O próximo passo é validar a escolha do cenário com o professor e fechar requisitos de segurança, orçamento e operação antes de implantar.” |

## Perguntas prováveis

- **“Por que segurança P0 se são dados fictícios?”** Porque a API sem autenticação permite modificar registros e transferir itens; a prioridade trata integridade e acesso indevido, não só privacidade.
- **“Onde está a alta disponibilidade?”** Não está implementada nem prometida; o host único é um ponto de falha. Um desenho HA depende de orçamento, RTO/RPO e requisitos reais.
- **“A aplicação já roda nessa VM?”** Não. O desenho de implantação é uma hipótese didática; só há evidência dos scripts/testes locais no repositório da API.
- **“A meta de 200 ms foi medida?”** Não. É uma candidata a negociar e medir sob cenário de carga definido.
- **“O peer review já ocorreu?”** Não; a rubrica é um instrumento para avaliação futura dos projetos dos colegas.
