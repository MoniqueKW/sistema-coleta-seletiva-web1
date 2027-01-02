# Desempenho (RNF04)

- Data: 01/01/2027 20:58
- Máquina: 13th Gen Intel(R) Core(TM) i5-13420H, 16 GB de RAM, Microsoft Windows 11 Pro
- Ferramenta: PowerShell 5.1.26100.10248 (Invoke-WebRequest), 50 repetições por consulta, em sequência
- Solicitações no banco: 1010

| Consulta | Média (ms) | P95 (ms) | Máximo (ms) |
|---|---|---|---|
| `/solicitacoes?size=100` | 89 | 133 | 200 |
| `/solicitacoes?situacao=AGENDADA&size=20` | 32 | 51 | 57 |
| `/solicitacoes?idPonto=2&situacao=SOLICITADA&size=20` | 17 | 26 | 40 |
| `/solicitacoes/4` | 15 | 27 | 36 |
| `/historicos?idSolicitacao=4` | 17 | 27 | 39 |
| `/pontos?municipio=Aracaju&size=20` | 14 | 21 | 29 |
| `/pontos?idMaterial=1&size=20` | 14 | 21 | 43 |
| `/resumo/solicitacoes-por-situacao` | 16 | 31 | 76 |
| `/resumo/quantidades-recolhidas` | 13 | 23 | 34 |

P95 geral: 82 ms. Meta de 2.000 ms atingida.
