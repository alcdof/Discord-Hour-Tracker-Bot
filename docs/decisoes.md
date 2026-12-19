# Decisões

##  20/12 - Como identificar o usuário
- **Decisão:** o ID do Discord é a chave primária de `users` (`users.id`, `BIGINT`). Não existe ID interno separado. A API recebe esse ID direto na URL (`GET /users/{id}/stats`) e no corpo do `POST /sessions`, e cria o usuário se ele ainda não existir.
- **Por quê:** o bot e o dashboard já conhecem o ID do Discord (eventos do bot e login OAuth2), então não há tradução entre IDs nem chamada extra. Uma coluna e um índice a menos no banco.
- **Alternativa descartada:** ID interno com `discord_id` em coluna separada. Só valeria a pena se o sistema aceitasse outros provedores de login além do Discord.
- **Risco:** o ID é um número de 64 bits e o JavaScript só representa inteiros com segurança até 2^53, então o React arredondaria o valor sem avisar. Regra: no JSON, o ID trafega **sempre como string**. No Java, o tipo é `Long`.

## 20/12 - /estudar com matéria nova
- **Decisão:** se a matéria não existe, o bot cria com `POST /subjects`.
- **Por quê:** menos atrito para o usuário.
- **Risco:** erro de digitação cria matéria duplicada ("calculo" e "cálculo").

## 20/12 - /ranking
- **- **Decisão:** o comando tem três parâmetros: `period`, `user` e `subject`.
- `/ranking <period>`: ranking dos usuários com mais horas, independente de matéria
- `/ranking <period> <user>`: ranking das matérias mais estudadas por aquele usuário
- `/ranking <period> <subject>`: ranking dos usuários que mais estudaram aquela matéria```
- ```<period>``` aceita valores como hoje, essa semana, esse mês, esse ano, total.
-  **Alternativa descartada:** escolher alguma semana específica; fica muito complexo sem necessidade.

## Valores de `period`

| Valor | Início do período | Fim | Observação |
|---|---|---|---|
| `day` | Hoje às 00:00 | Agora | Reinicia todo dia à meia-noite |
| `week` | Segunda-feira às 00:00 | Agora | Na segunda de manhã o ranking está quase vazio, o que é esperado |
| `month` | Dia 1 do mês às 00:00 | Agora | |
| `year` | 1º de janeiro às 00:00 | Agora | |
| `total` | Sem limite de data | Agora | Histórico inteiro |

> Todos os períodos usam o fuso `America/Sao_Paulo` e o modelo de **calendário**, não de janela móvel.
> Se o usuário não informar ```<period>```, o normal será ```total```.

### Tipos de ranking

| Você digita | O que responde | Pergunta real | Endpoint na API |
|---|---|---|---|
| `/ranking <period>` | Usuários ordenados por horas totais no período  | Quem estudou mais? | `GET /ranking?period=...` |
| `/ranking <period> <matéria>` | Usuários ordenados por horas no período naquela matéria | Quem estudou mais isso? | `GET /ranking?subject=...&period=...` |
| `/ranking <period> <user>` | Matérias ordenadas por horas daquele usuário naquele período | O que essa pessoa mais estudou? | `GET /users/{id}/stats?period=...` |


## 20/12 - empates
- **Decisão:** caso dois usuários tenham a mesma quantidade de horas no ranking, vão ficar na mesma posição. não terá um primeiro, ou segundo de acordo com alguma coisa. O que importa são as horas. 
- **Por quê:** Para que nenhum usuário se sobressaia com base em outras coisas (ordem alfabética, etc) que não dependem dele.
- **Risco**: Usuários podem falsear estatísticas, mas isso é um risco do projeto todo.
- O ranking ficará como 1°, 1°, 2° em caso de empate. (DENSE RANK)
- **Alternativa descartada:** ordenação por alguma ordem (alfabética, quem iniciou primeiro, etc). Isso é algo que não depende do usuário e não reflete o sentido do ranking.

## 20/12 - Identificador do usuário na URL
- **Decisão:** a API usa o `discord_id` na URL (`GET /users/{discordId}/stats`). O `id` interno do banco fica só como chave primária e nas chaves estrangeiras (`study_sessions.user_id`).
- **Por quê:** o bot e o dashboard já conhecem o `discord_id` (eventos do Discord e login OAuth2). Com o ID interno, o cliente precisaria de uma chamada extra só para traduzir um ID no outro. A API faz essa tradução sozinha, dentro de uma única requisição.
- **Alternativa descartada:** ID interno na URL (`/users/7/stats`). Exigiria duas viagens bot → API por comando, e o Discord dá só 3 segundos para responder um slash command.
- **Risco:** o `discord_id` é um número de 64 bits e o JavaScript só representa inteiros com segurança até 2^53, então o React arredondaria o valor sem avisar. Regra: no JSON, o `discord_id` trafega **sempre como string**.
- **Consequência no banco:** a coluna `discord_id` em `users` precisa ser `UNIQUE NOT NULL`, já que vira chave de busca.





 