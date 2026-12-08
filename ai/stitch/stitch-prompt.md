# Prompt base para Google Stitch

Cole o bloco abaixo no início do prompt do Stitch e descreva a tela depois dele. Troque `<SUA COR>` pela cor da sua marca (o demo oficial usa blue-600).

```
Gere telas de um painel administrativo no estilo exato do FilamentPHP v5 (Laravel). Regras visuais:

LAYOUT
- Sidebar fixa à esquerda (320px) com logo no topo, busca "Search ⌘K", itens com ícone outline de 20px, grupos com rótulo pequeno cinza e chevron; item ativo com fundo cinza sutil e texto/ícone na cor primária; badges numéricos pequenos à direita.
- Conteúdo com largura máxima ~1280px, padding lateral 32px. Breadcrumb pequeno cinza ("Pedidos > Lista"), título da página 30px bold à esquerda, botão primário à direita do título.
- Superfícies: cartões brancos (dark: zinc-900) com raio 12px, borda/anel de 1px quase invisível (5–10% de opacidade) e sombra mínima. Fundo da página zinc-50 (dark: zinc-950). Sem gradientes, sem sombras grandes, sem ilustrações decorativas.
- Gap de 24px entre cartões. Padding interno de 24px. Cabeçalho de cartão com título 16px semibold e descrição 14px cinza.

TIPOGRAFIA
- Uma família sans (Inter). Corpo 14px. Rótulos de campo 14px medium acima do campo. Valores de KPI 30px semibold.

COMPONENTES
- Botões: raio 8px, 14px medium, padding 8x12. Primário preenchido (cor primária), secundário cinza claro com borda sutil. No máximo UM botão primário por área.
- Inputs: raio 8px, fundo branco, anel cinza de 1px, ícone/prefixo à esquerda opcional; foco com anel na cor primária.
- Badges de status: raio 6px, 12px medium, fundo da cor a 10% e texto da cor; sempre com ícone mini à esquerda. Verde=concluído, âmbar=pendente, vermelho=cancelado/erro, azul=novo/info.
- Tabelas: dentro de cartão; barra superior com "Agrupar por", busca à direita, ícone de filtro com contador e ícone de colunas; cabeçalhos 14px semibold com setas de ordenação; linhas 14px com divisores finos; checkbox à esquerda; menu "⋮" à direita; rodapé com paginação e "Mostrando 1 a 10 de 1.069". Valores monetários alinhados à direita.
- Abas de status acima da tabela, em pílula, com contagem.
- KPIs (Stats): cartão com rótulo cinza, valor grande, linha de descrição colorida com ícone de tendência e sparkline na base do cartão.
- Modais centralizados ou slide-over à direita com título, campos e rodapé com [Primário] [Cancelar].
- Notificações (toasts) no canto superior direito com ícone de status, título e corpo.

CORES (tokens)
- primary = <SUA COR, ex.: indigo-600 #4f46e5>; gray = zinc; success = green-600; warning = amber-500; danger = red-600; info = blue-600.
- Gere também a versão dark: fundo zinc-950, cartões zinc-900, texto branco, bordas white/10.

RESTRIÇÕES
- Use apenas padrões que existam no Filament: Section, Tabs, Wizard (passos numerados horizontais no topo), Fieldset, Repeater (linhas de itens), Table, Stats, Chart (linha/barra, Chart.js), Callout, Empty state (ícone em círculo cinza, título, descrição, botão).
- Nada de hero banners, ilustrações 3D, glassmorphism, cartões com gradiente ou fontes decorativas.
- Ícones: Heroicons (outline na navegação, mini em botões e badges).
```

## Template para descrever a tela

```
Crie uma tela Filament v5 para [OBJETIVO DO USUÁRIO, ex.: "acompanhar pedidos atrasados e despachá-los"]
com os dados [ENTIDADES E CAMPOS, ex.: Order(number, customer, status enum, total em centavos, shipped_at)]
para a persona [QUEM, ex.: "operador de expedição, usa o dia todo, desktop 1440px e às vezes celular"].

Tipo de tela: [dashboard | listagem | criação/edição | visualização | página custom | settings | onboarding]
Ação primária: [UMA ação, ex.: "Despachar pedido"]
Ações secundárias: [lista]
Estados a desenhar: vazio, carregando, erro de validação, sucesso, sem permissão.
Densidade: [alta | média | baixa]. Tema: light e dark. Breakpoints: 375 e 1440.
Tokens: primary = [cor]; fonte = [família].

Entregue:
1. Descrição visual para o Google Stitch seguindo o §9.1 do Guia.
2. Código Filament v5 (Resource/Page/Widget/Schema/Table) seguindo o §9.2.
3. Checklist §11 preenchido.
```

Um prompt completo já testado (3 telas do demo + pedido de relatório de lacunas) está em [docs/validacao/prompt-stitch.md](../../docs/validacao/prompt-stitch.md).
