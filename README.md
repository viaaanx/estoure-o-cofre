# Estoure o Cofre

Jogo para Roblox: você soca cofres cada vez maiores, eles explodem e soltam itens de raridade aleatória que vão para a sua vitrine.

## Como rodar

O projeto usa o [Rojo](https://rojo.space) para sincronizar estes arquivos com o Roblox Studio.

1. Instale o Rojo no computador e o plugin dele no Roblox Studio.
2. Na pasta do projeto, rode `rojo serve`.
3. No Studio, abra um lugar vazio, abra o plugin do Rojo e clique em **Connect**.
4. Dê Play e clique no cofre.

Para gerar o arquivo do jogo sem sincronizar: `rojo build -o estoure-o-cofre.rbxlx`.

Edite os scripts por aqui, não pelo Studio: o Rojo sobrescreve o que estiver lá.

## Estrutura

- `default.project.json`: monta o mapa (chão, spawn e cofre)
- `src/cofre/Cofre.server.luau`: vida, tremida, explosão e retorno do cofre

## Próximos passos

- [x] Cofre que apanha, treme, explode e volta
- [ ] Cofre fica vermelho conforme perde vida
- [ ] Moedas voando e contador
- [ ] Itens com raridade
- [ ] Vitrine que gera renda
- [ ] Cofres maiores e rebirth
- [ ] Salvar o progresso do jogador
