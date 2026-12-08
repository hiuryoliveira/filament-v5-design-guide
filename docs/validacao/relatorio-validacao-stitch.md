# Validação do guia no Google Stitch

Data: 7 de dezembro de 2026. Projeto no Stitch: "FilamentPHP v5 UI Suite" (6 telas + design system gerado automaticamente).

## Como o teste foi feito

- **Prompt enviado:** o prompt da conversa (3 telas + regras + seção "Validação do guia") seguido dos trechos que o próprio guia manda uma IA visual ler (§0): §1 Princípios, §2 Tokens e §9.1 Bloco Stitch. Total de ~14 KB, em `prompt-stitch.md`.
- **O que ficou de fora:** §10 Exemplos (~20 KB). Foi cortado para caber no campo do Stitch. Algumas lacunas abaixo estão cobertas no §10 ou no §4. Isso também é um achado: o bloco §9.1 não se sustenta sozinho.
- **Referência:** as mesmas telas no demo oficial (v5.12.3, 1512 px, tema claro). Capturas em `screens/demo-*.jpg`, telas do Stitch em `screens/stitch-*.png` e comparativos lado a lado em `screens/comparativo-*.jpg`.

## Resultado geral

O guia funcionou bem. As três telas do Stitch são reconhecíveis como Filament à primeira vista: sidebar agrupada com badges, título de 30 px, cartões brancos com anel sutil e raio de 12 px, badges com ícone, abas com contagem, barra de tabela com "Group by", busca, filtro e colunas, rodapé com "Showing X to Y" e paginação. Tokens numéricos (raios, gap, tipografia) foram aplicados à risca, e a variação dark segue o mapeamento zinc-950 / zinc-900 / white-10.

| Tela | Fidelidade ao demo (minha avaliação) | Nota que o Stitch deu ao guia |
|---|---|---|
| Dashboard | Alta. Layout, stats com sparkline, gráficos e tabela batem. | 4,5 / 5 |
| Orders (lista) | Muito alta. É a tela mais parecida com o demo. | 4 / 5 |
| Create Order (wizard) | Média. Estrutura certa, mas wizard, ToggleButtons e RichEditor fogem do demo. | 3 / 5 |

## Diferenças encontradas e onde o guia falhou

As diferenças estão separadas pela causa: guia, prompt ou limitação do Stitch.

### Causadas pelo guia

1. **Cor primária contraditória.** O §2.1 diz que o demo usa blue, o exemplo de código usa `Color::Indigo` e `#4f46e5`, e o §9.1 deixa `primary = <SUA COR, ex.: indigo-600>`. O Stitch notou o conflito e escolheu blue por conta própria. Correção: no §9.1, fixar `primary = blue-600 (oklch(0.546 0.245 262.881), ~#2563eb)` como padrão do demo e deixar "troque pela sua marca" como nota.
2. **Fonte contraditória.** O §2.2 diz que o demo usa Albert Sans e o §9.1 manda usar Inter. O Stitch usou Inter, e a tela ficou visivelmente diferente do demo (o "Create Order" do demo tem letras mais largas). Correção: o §9.1 deve dizer "Albert Sans para reproduzir o demo; Inter é o padrão do framework".
3. **Status "Shipped" ficou azul (info); no demo é verde (success) com caminhão.** A regra no §9.1 é "Verde=concluído, âmbar=pendente, vermelho=cancelado, azul=novo" e não cobre um estado intermediário. O mapeamento correto (`Shipped => success`, `Heroicon::Truck`) só aparece no código do §10. Correção: colocar no §9.1 uma tabela status → cor → ícone: New = info + sparkles, Processing = warning + arrow-path, Shipped = success + truck, Delivered = success + check-badge, Cancelled = danger + x-circle.
4. **Contadores das abas.** No demo, cada contador tem a cor do status (New azul, Processing âmbar, Shipped e Delivered verdes, Cancelled vermelho) e o grupo de abas é centralizado acima da tabela. O Stitch fez contadores cinza e abas alinhadas à esquerda. O guia diz só "em pílula, com contagem". Correção: "abas centralizadas num contêiner branco arredondado; contador como badge pequeno na cor semântica do status; aba ativa com texto primário e fundo cinza".
5. **Cabeçalho do Wizard.** No demo é um cartão separado, com passos "01 / 02" em círculo e um chevron grande entre eles. O Stitch fundiu os passos no topo da Section, como abas sublinhadas. A descrição correta existe no §10.2 ("conectados por chevrons", "círculo com borda primária"), mas não no §9.1, que diz só "passos numerados horizontais no topo". Correção: levar essa frase para o §9.1 e dizer que o wizard fica num cartão próprio, acima do cartão do formulário.
6. **ToggleButtons.** No demo, todos os botões têm ícone e nenhum vem selecionado no create. O Stitch colocou ícone só em "New" e deixou o botão selecionado preenchido de azul. O guia não descreve o visual do ToggleButtons, nem os estados ativo e inativo. Correção: "botões com borda cinza, ícone mini + rótulo; selecionado = fundo da cor do status a 10% e borda da cor (não preenchido sólido)". Vale conferir isso no demo antes de escrever.
7. **Barra do RichEditor.** O Stitch fez uma barra mínima (B, I, S, lista, link). O demo tem ~20 ferramentas (H2/H3, alinhamento, sub/sobrescrito, tabela, desfazer/refazer). Correção: descrever a barra padrão ou citar o screenshot.
8. **Sidebar sem topbar.** O demo v5 não tem topbar: a busca "Search ⌘K" fica no topo da sidebar, abaixo do logo, e o usuário fica no rodapé da sidebar. O §9.1 menciona a busca, mas não diz que não existe topbar. Somado ao prompt (veja abaixo), o Stitch criou uma topbar. Correção: "sem topbar; logo, busca, navegação e, no rodapé, notificações e avatar do usuário dentro da sidebar".
9. **Faltam estados no §9.1.** O Stitch disse que precisou inventar a linha selecionada (fundo primário a ~5% e borda esquerda), o hover (gray-50), a barra de bulk actions ("N records selected", "Select all", "Deselect all" em vermelho) e o erro de validação (anel danger-600 e mensagem 14 px danger abaixo). Ele acertou quase tudo por conhecimento prévio, mas o guia deveria dar esses tokens.
10. **Cores dos gráficos.** O §2 não diz que as séries usam a cor primária (linha) e success (barras de clientes), nem que a série do ano anterior é cinza tracejada. O Stitch apontou essa lacuna.
11. **Contraste do texto secundário.** O guia dá `gray-400` só para o dark. O Stitch mediu zinc-500 sobre zinc-100 (hover) em 4,40:1, abaixo do AA, e trocou por zinc-600. Correção: definir o texto secundário no claro como `gray-500` sobre branco e `gray-600` sobre fundos cinza.

### Causadas pelo prompt (não pelo guia)

- O prompt pedia "avatar na topbar", coluna "Currency", stats "Revenue / New customers / New orders" com badge de variação e uma coluna lateral de metadados no create. Nada disso existe no demo atual. O demo tem 4 stats (Repeat Customer Rate etc.), um formulário de filtros no topo do dashboard, stats também na lista de pedidos, endereço em 4 campos (rua, cidade, estado, CEP) e nenhuma coluna lateral. Para medir só o guia, o próximo teste deve descrever o demo como ele é.
- O Stitch mostrou "Create" e "Next: Order items" ao mesmo tempo. Num wizard de create, o Filament só mostra "Create" no último passo. O guia diz isso no §10.2, mas o prompt pediu as duas coisas.

### Limitações do Stitch

- Ele usa fonte monoespaçada no campo Number e um gradiente leve de fundo em algumas telas, apesar de o guia proibir gradientes.
- O texto do relatório só pode ser lido no painel do Stitch. A exportação não foi usada.

## Sugestões priorizadas para o guia

1. Tornar o §9.1 autossuficiente: valores do demo como padrão (blue-600, Albert Sans, zinc), sem placeholders, e a tabela status → cor → ícone.
2. Adicionar ao §9.1 um bloco "Estados": hover, linha selecionada, barra de bulk actions, foco, erro, desabilitado/readonly, com tokens.
3. Adicionar descrições visuais curtas de Wizard (cartão próprio + chevrons), ToggleButtons (com ícones, estado ativo), abas (centralizadas, contadores coloridos) e RichEditor.
4. Dizer explicitamente "sem topbar" e onde ficam busca, notificações e usuário.
5. Definir as cores das séries de gráfico e o texto secundário com contraste AA nos dois temas.
6. Reduzir o tamanho do que a IA visual precisa ler: um único bloco de até 6 KB com tudo que é visual. Hoje §1 + §2 + §9.1 + §10 passam de 30 KB, e o Stitch tem limite prático de prompt.

## Arquivos

- `prompt-stitch.md`: prompt exato enviado ao Stitch.
- `screens/comparativo-1-dashboard.jpg`, `comparativo-2-orders.jpg`, `comparativo-3-create-order.jpg`: demo × Stitch lado a lado.
- `screens/demo-*.jpg` e `screens/stitch-*.png`: capturas individuais (inclui Orders em dark no Stitch).
