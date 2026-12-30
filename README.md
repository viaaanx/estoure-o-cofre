# Estoure o Cofre

Jogo para Roblox: você soca cofres cada vez maiores, eles explodem e soltam itens de raridade aleatória que vão para a sua vitrine.

## Como rodar

O projeto usa o [Rojo](https://rojo.space) para sincronizar estes arquivos com o Roblox Studio.

1. Instale o Rojo no computador e o plugin dele no Roblox Studio.
2. Na pasta do projeto, rode `rojo serve`.
3. No Studio, abra um lugar vazio, abra o plugin do Rojo e clique em **Connect**.
4. Dê Play e clique nos cofres.

Para gerar o arquivo do jogo sem sincronizar: `rojo build -o estoure-o-cofre.rbxlx`.

Edite os scripts por aqui, não pelo Studio: o Rojo sobrescreve o que estiver lá.

## Estrutura

- `default.project.json`: monta o mapa e liga os arquivos ao Studio
- `src/shared/Config.luau`: vida, prêmios, chances e custos (é aqui que se balanceia)
- `src/server/Jogo.server.luau`: moedas, dano, cofres e sorteio
- `src/client/Interface.client.luau`: contador, botão e efeitos

## Próximos passos

- [x] Cofre que apanha, treme, explode e volta
- [x] Cofre fica vermelho conforme perde vida
- [x] Moedas voando e contador
- [x] Força que dá para melhorar
- [x] Cofres maiores
- [x] Itens com raridade
- [ ] Vitrine que gera renda
- [ ] Rebirth
- [ ] Salvar o progresso do jogador
