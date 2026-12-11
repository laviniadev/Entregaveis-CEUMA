# RentCar — Escopo inicial e decisão tecnológica

**Disciplina:** Banco de Dados — Semana 14  
**Integrante:** Pedro Lucas (equipe individual)

## 1. Tema e escopo

O RentCar é um sistema de locação de veículos para uma única locadora. O escopo desta entrega abrange o cadastro de usuários, categorias e veículos, a consulta de disponibilidade e o registro e cancelamento de reservas. Pagamentos, integrações financeiras e gestão de várias locadoras estão fora do escopo.

O projeto existente utiliza uma API em Java 21 e Spring Boot, persistência com JPA/Hibernate e PostgreSQL, além de uma interface web em Next.js, React e TypeScript.

### Requisitos funcionais

- **RF01:** Cadastrar e consultar usuários, identificados por e-mail único.
- **RF02:** Cadastrar, consultar, atualizar e excluir categorias sem veículos vinculados.
- **RF03:** Cadastrar e atualizar veículos, vinculando cada veículo a uma categoria e identificando-o por placa única.
- **RF04:** Listar veículos ativos e consultar sua disponibilidade para um período.
- **RF05:** Registrar reservas de veículos ativos para clientes, informando as datas de início e fim.
- **RF06:** Impedir reservas confirmadas com períodos sobrepostos para o mesmo veículo.
- **RF07:** Calcular o total pelas diárias e preservar na reserva o valor da diária contratada.
- **RF08:** Consultar reservas de um usuário e cancelar uma reserva sem apagar seu histórico.

### Requisitos não funcionais

- **RNF01 — Integridade e concorrência:** os vínculos entre registros devem ser válidos, e a criação de reservas concorrentes deve preservar a disponibilidade do veículo por meio de transações e bloqueios.
- **RNF02 — Segurança:** senhas devem ser armazenadas com hash seguro, e dados e operações devem ser protegidos por autenticação e autorização conforme o perfil do usuário.

O RNF02 é uma necessidade do projeto, ainda não atendida: a API atual não possui autenticação ou autorização e armazena senhas em texto puro para testes locais. Devem ser usados somente dados fictícios até sua implementação.

## 2. Entidades e relacionamentos

| Entidade | Descrição |
|---|---|
| **Usuário** | Pessoa cadastrada, com nome, e-mail, telefone, senha e perfil de cliente ou administrador. |
| **Categoria** | Agrupa veículos por tipo, como hatch, sedã ou SUV. |
| **Veículo** | Carro da locadora, identificado por placa e associado a uma categoria; possui diária e estado ativo. |
| **Reserva** | Relaciona um usuário a um veículo em um período, registrando diária contratada, valor total e status. |

Uma categoria pode agrupar vários veículos, mas cada veículo pertence a uma categoria. Um usuário pode realizar várias reservas e um veículo pode ter várias reservas em períodos distintos; cada reserva pertence a um usuário e a um veículo.

### Decisão tecnológica: PostgreSQL

O PostgreSQL foi escolhido porque o RentCar trabalha com dados relacionados e estruturados: reservas dependem de usuários e veículos existentes, e veículos pertencem a categorias. Chaves estrangeiras e restrições ajudam a manter esses vínculos e evitar dados inválidos; transações e bloqueios apoiam a prevenção de reservas concorrentes para o mesmo veículo e período. O tipo decimal também permite representar os valores de diárias com precisão. Essa escolha corresponde ao banco já utilizado pela API e atende às consultas por usuário, veículo, status e datas sem acrescentar outro SGBD ao escopo inicial.

## 3. Diagrama entidade-relacionamento

```mermaid
erDiagram
    USUARIO ||--o{ RESERVA : realiza
    VEICULO ||--o{ RESERVA : recebe
    CATEGORIA ||--o{ VEICULO : agrupa

    USUARIO {
        bigint id PK
        varchar nome
        varchar email UK
        varchar telefone
        varchar senha
        varchar perfil
    }
    CATEGORIA {
        bigint id PK
        varchar nome UK
        varchar descricao
    }
    VEICULO {
        bigint id PK
        varchar marca
        varchar modelo
        varchar ano
        varchar placa UK
        numeric valor_diaria
        boolean ativo
        bigint categoria_id FK
    }
    RESERVA {
        bigint id PK
        bigint usuario_id FK
        bigint veiculo_id FK
        date data_inicio
        date data_fim
        numeric valor_diaria
        numeric valor_total
        varchar status
        timestamp data_criacao
    }
```

O diagrama apresenta os atributos centrais; o projeto também possui campos opcionais, como descrição e URL da imagem do veículo. Nas reservas, a data inicial é inclusiva e a final é exclusiva: uma reserva de 10 a 15 corresponde a cinco diárias e permite outra iniciar no dia 15.

### Script inicial

O arquivo [`database/init.sql`](database/init.sql) cria a primeira tabela, `usuario`, e inclui uma regra `CHECK` para limitar o perfil aos valores aceitos pelo projeto. Para executar em um PostgreSQL local, com um usuário que tenha permissão de criar banco e tabelas:

```bash
createdb rentcar_entregavel14
psql -v ON_ERROR_STOP=1 -d rentcar_entregavel14 -f database/init.sql
```

O banco é criado pelo comando `createdb`; o script cria a tabela dentro dele. Use um banco vazio e separado: este é um ponto de partida para a atividade, não uma migração completa do RentCar. Na aplicação atual, o banco precisa ser criado previamente e o Hibernate cria ou atualiza as tabelas com `ddl-auto=update`.

## 4. Reflexão

A escolha do SGBD deve partir da forma como o sistema acessa e relaciona seus dados, das garantias de consistência necessárias e do volume esperado. No RentCar, consultar disponibilidade por período e manter vínculos confiáveis entre reservas, usuários e veículos são necessidades concretas que favorecem o modelo relacional. A preferência da equipe, sozinha, não garante que a tecnologia seja adequada a esses acessos. Uma escolha inadequada pode gerar consultas difíceis ou lentas, duplicação e inconsistência de dados, além de exigir infraestrutura extra ou uma migração trabalhosa e cara quando o sistema crescer.

## Repositório

[Repositório no GitHub](https://github.com/pedrolcsdev/techx) — este entregável está na pasta `banco-de-dados/entregavel14` e ficará disponível no GitHub após o envio das alterações.
