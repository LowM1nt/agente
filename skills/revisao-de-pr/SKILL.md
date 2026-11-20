---
name: revisao-de-pr
description: Use quando pedirem para revisar, checar ou avaliar uma pull request (ou um par front+back acoplado): bugs, performance, segurança, contrato entre serviços e se está pronta para merge.
---

# Revisão de PR

## Regra de atribuição — julgue só o que o diff muda
A pergunta é **"estas mudanças podem causar problema?"**, não "existe problema nesta área?".
- Confirme que o achado foi **introduzido** pelo diff: as linhas estão no diff e diferem da base.
- Código intocado e igual na base é **pré-existente**: vai numa nota de backlog separada, nunca
  como bloqueio desta PR.
- Chamar uma função antiga, sem mudá-la, não "introduz" o comportamento dela.
- Dê peso extra aos **arquivos compartilhados que o diff altera** (os que têm remoções): é ali que
  fluxos que já funcionavam quebram.

## Passos
1. **Pares acoplados:** a PR tem uma PR irmã (front + back) que precisa ir junto? Revise as duas uma
   contra a outra.
2. **Material:** título, base, tamanho e o diff (`gh pr view`, `gh pr diff`). Ignore arquivos gerados.
3. **Divida por assunto** quando não for trivial (um subagente por tema, lendo diff + arquivo inteiro):
   - **Contrato:** nomes de eventos, campos de DTO, tipos, rotas, verbos.
   - **Segurança:** isolamento por tenant/usuário, autorização em endpoint novo, injeção, ações destrutivas.
   - **Back:** N+1 (inclusive chamada externa em loop), transação, lock, migration segura.
   - **Front:** custo por evento de tempo real, regressão em arquivo compartilhado, closure velha, memoização.
4. **Aplique a regra de atribuição** em cada achado.
5. **Verifique você mesmo** todo achado sério no código da head antes de chamá-lo de bloqueio.
   Subagentes erram caminho, linha e "introduzido vs pré-existente".

## Relatório
- **Resumo primeiro:** pode mergear? tem bloqueio? precisa ir junto com outra PR?
- **✅ Verificado e ok** — o que você conferiu e está bom.
- **🔴 Antes do merge** — por severidade, cada um marcado *introduzido* ou *pré-existente*, com
  `arquivo:linha`, impacto e correção concreta.
- **🟡 Confirmar** — mudanças de comportamento, backfill de dados, dúvidas de produto.
- **🟢 Depois** — melhorias não bloqueantes.
- **Backlog pré-existente** — separado, fora do escopo.
