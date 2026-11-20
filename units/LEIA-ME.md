# Units do systemd

Copiar para `~/.config/systemd/user/` dentro do WSL e ativar:

```bash
cp *.service *.timer ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now agente-noite.timer agente-semanal.timer vigia-conexao.timer fila-saida.timer
loginctl enable-linger "$USER"      # roda sem sessão aberta
systemctl --user list-timers        # conferir
```

| Timer | Quando | O que roda |
| --- | --- | --- |
| `agente-noite` | Todo dia, 01h05 | O ciclo noturno |
| `agente-semanal` | Domingo, 10h | Revisão das lições, comitê e teste do perfil grátis |
| `vigia-conexao` | A cada 30 s | Teste de internet e de provedores |
| `fila-saida` | A cada 1 min | Envio do que está pendente |

- **Kill switch:** criar o arquivo `~/agente/PAUSADO` impede o ciclo noturno e o semanal de começarem. O vigia e a fila continuam rodando.
- **Ver o que aconteceu:** `journalctl --user -u agente-noite -n 100`.
- **Rodar agora, à mão:** `systemctl --user start agente-noite.service`.
- Os scripts em `~/agente/bin/` são escritos nas noites 2 e 3. Até lá, os timers falham sem causar dano.
- A fábrica de produtos (fase 5) ganha um timer próprio quando existir.
