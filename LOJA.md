# Como ligar a loja de Robux

Enquanto o `id` de um item for `0`, ele aparece como "Em breve" no jogo publicado. No Studio o botão entrega de graça, para você testar.

## 1. Publique o jogo

No Studio: **Arquivo > Publicar no Roblox**. Passes e produtos só podem ser criados depois disso.

Em **Configurações do jogo > Segurança**, ligue o acesso do Studio aos serviços de API se quiser testar o salvamento no Studio. Com ele ligado, o que você ganhar testando fica salvo na sua conta de verdade.

Nas configurações do lugar, deixe no máximo **16 jogadores** por servidor: é o número de vitrines do mapa.

## 2. Crie os itens

Em [create.roblox.com](https://create.roblox.com), abra **Creations**, o seu jogo e **Monetization**.

**Em Passes** (compra única):

| Nome | Preço sugerido | `chave` no Config |
| --- | --- | --- |
| Moedas em Dobro | 199 | `MoedasEmDobro` |
| Luva Automática | 149 | `LuvaAutomatica` |
| Vitrine Dupla | 99 | `VitrineDupla` |
| VIP | 249 | `VIP` |

**Em Developer Products** (pode comprar várias vezes):

| Nome | Preço sugerido | `chave` no Config |
| --- | --- | --- |
| Punhado de Moedas | 25 | `MoedasP` |
| Mala de Moedas | 99 | `MoedasM` |
| Carro-Forte | 299 | `MoedasG` |
| Turbo 2x Dano | 49 | `Turbo` |
| Chuva de Moedas | 79 | `Chuva` |

## 3. Copie os números

Passe o mouse na imagem do item, clique em **⋯ > Copy Asset ID** e cole no lugar do `0` em `src/shared/Config.luau`. Depois publique de novo.

O preço que aparece no jogo é o do Dashboard.

## Regras que esta loja segue

- **Nada de sorte por Robux.** Tudo que se compra tem resultado certo. Vender giros, chaves, poções de sorte ou itens sorteados entra na [regra de itens aleatórios pagos](https://create.roblox.com/docs/production/monetization/paid-random-items), que exige mostrar as chances e bloquear jogadores restritos.
- **Nenhuma oferta pula na tela.** O jogador abre a loja quando quer.
- **Compra não se perde nem duplica.** O servidor só confirma para o Roblox depois de gravar a entrega.
