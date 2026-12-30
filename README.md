# Estoure o Cofre

Jogo para Roblox: você soca cofres cada vez maiores, eles explodem e soltam itens de raridade aleatória que vão para a sua vitrine.

## Como rodar

O projeto usa o [Rojo](https://rojo.space) para sincronizar estes arquivos com o Roblox Studio.

1. Instale o Rojo no computador e o plugin dele no Roblox Studio.
2. Na pasta do projeto, rode `rojo serve`.
3. No Studio, abra um lugar vazio, abra o plugin do Rojo e clique em **Connect**.
4. Dê Play e chegue perto de um cofre e soque.

Para gerar o arquivo do jogo sem sincronizar: `rojo build -o estoure-o-cofre.rbxlx`.

Edite os scripts por aqui, não pelo Studio: o Rojo sobrescreve o que estiver lá.

## Estrutura

- `default.project.json`: monta o mapa e liga os arquivos ao Studio
- `src/shared/Config.luau`: vida, prêmios, chances, custos e itens da loja (é aqui que se balanceia)
- `src/server/Jogo.server.luau`: cofres, dano, sorteio e entrada dos jogadores
- `src/server/Dados.luau`: salvamento do progresso
- `src/server/Estado.luau`: moedas, força, coleção e renascimento
- `src/server/Loja.luau`: compras com Robux (veja [LOJA.md](LOJA.md))
- `src/server/Vitrine.luau` e `Mapa.luau`: lotes dos jogadores e cenário
- `src/client/Interface.client.luau`: contador, botão de Força e efeitos
- `src/client/Punhos.client.luau`: primeira pessoa, punhos, mira e soco
- `src/client/Paineis.client.luau`: loja, coleção e renascimento
- `testes/`: testes do servidor e simulação do ritmo, com `bash testes/rodar.sh`

## Controles

| Ação | Teclado e mouse | Celular |
| --- | --- | --- |
| Socar | clique esquerdo | botão SOCAR |
| Melhorar a Força / no máximo | E / Q | botões na tela |
| Loja, Coleção, Renascer | L, C, R | botões na tela |
| Ligar a Luva Automática | G | botão na tela |

## Próximos passos

- [x] Cofres, moedas, força e itens com raridade
- [x] Vitrine que gera renda
- [x] Renascimento
- [x] Salvar o progresso do jogador
- [x] Loja de Robux
- [ ] Criar os passes e produtos no Creator Dashboard
- [ ] Ranking global
- [ ] Eventos com hora marcada
