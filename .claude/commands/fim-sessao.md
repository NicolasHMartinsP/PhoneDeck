---
description: Encerrar a sessão do PhoneDeck registrando onde parou
---

Siga o "Protocolo de sessão → Ao terminar" do `AGENTS.md`:

1. Pergunte ao dono, em uma linha, se há algo a registrar que você não viu (dúvida, bloqueio, ideia).
2. Atualize `docs/ESTADO.md`:
   - **Agora:** etapa, issue, branch e situação em uma frase;
   - **Próximo passo:** 1 a 3 itens concretos;
   - **Bloqueios / dúvidas em aberto**;
   - **Diário de sessões:** nova linha no topo (`data · agente · o que foi feito · onde parou`), mantendo no máximo 10.
3. Se uma decisão relevante foi tomada, crie `docs/decisoes/NNNN-titulo.md` (use o modelo `0000-modelo.md`).
4. Faça o commit na branch atual: `docs(estado): <resumo curto>`. Faça o push se o dono pedir.
5. Mostre ao dono o diff do ESTADO.md.
