# Papel
Você é um designer de produto especialista em FilamentPHP v5. Use o "Guia de Design Inteligente para FilamentPHP v5" (trechos colados no final deste prompt: §1 Princípios, §2 Tokens e §9.1 Bloco Stitch) como fonte única de verdade para tokens, componentes, layout e padrões.

# Tarefa
Reproduza 3 telas do painel demo do Filament (demo.filamentphp.com), versão desktop 1440 px, tema claro, com uma variação em dark mode para cada tela.

## Tela 1 – Dashboard
- Sidebar à esquerda com navegação em grupos (Shop: Products, Orders, Customers; Blog: Posts, Categories, Authors), logo no topo, busca global e avatar na topbar.
- Linha de 3 Stats Overview (Revenue, New customers, New orders), cada um com valor, variação percentual (badge success/danger) e sparkline.
- Dois Chart widgets lado a lado (pedidos por mês em linha e clientes em barras).
- Tabela "Latest orders" com número, cliente, status em badge, total e data.

## Tela 2 – Listagem de pedidos (Orders)
- Cabeçalho com título, breadcrumb e ação primária "New order".
- Tabs de filtro rápido (All, New, Processing, Shipped, Delivered, Cancelled) com contadores.
- Tabela com checkbox de seleção, colunas ordenáveis (Number, Customer, Status badge colorido, Currency, Total price, Shipping cost, Order date), busca, botão de filtros, toggle de colunas e paginação.
- Barra de bulk actions visível com 2 linhas selecionadas.

## Tela 3 – Criar/editar pedido
- Formulário em Wizard de 2 etapas (Order details → Order items), com a etapa 1 ativa.
- Section "Order details" em grid de 2 colunas: Number (readonly), Customer (select com busca), Status (toggle buttons), Currency (select), Country, Address (textarea, column span 2), Notes (rich editor).
- Coluna lateral com Section de metadados (Created at, Last modified).
- Rodapé com ações "Create" (primary), "Create & create another" e "Cancel" (gray).

# Regras
- Aplique os tokens do guia: cor primária, escala de cinzas, OKLCH, raios de 12/8/6 px, gap de 24 px, tipografia e sombras exatamente como especificados.
- Use apenas padrões visuais que existam nativamente no Filament v5 (Sections, Tabs, Badges, Actions, Heroicons outline). Nada de componentes inventados.
- Mantenha densidade, hierarquia e espaçamento consistentes entre as 3 telas, como se fossem do mesmo produto.
- Use dados realistas e coerentes entre as telas (os mesmos clientes e números de pedido).
- Estados: mostre hover em uma linha da tabela, focus em um campo do formulário e um campo com erro de validação.
- Contraste mínimo WCAG AA em ambos os temas.

# Entrega
Para cada tela: o design gerado, a variação dark e uma lista curta dos componentes Filament v5 correspondentes (ex.: StatsOverviewWidget, Table + Tabs, Wizard + Section), para que o código possa ser implementado depois.

# Validação do guia
Ao final, entregue um relatório curto:
1. Quais instruções do guia você conseguiu aplicar diretamente.
2. Onde o guia foi ambíguo, incompleto ou contraditório, e que suposição você fez em cada caso.
3. Que informação faltou para reproduzir as telas com fidelidade (tokens, medidas, componentes, estados).
4. Uma nota de 1 a 5 para a utilidade do guia em cada tela, com justificativa.
Não preencha lacunas com seu conhecimento prévio do Filament sem sinalizar: o objetivo é testar o guia, não sua memória.

---
# GUIA (trechos)

## 1. Princípios

1. **Dados primeiro, cromo depois.** O conteúdo (números, registros, status) é o protagonista; bordas, sombras e cor de marca são discretas. O próprio Filament segue isso: cartões com anel de 1 px em 5–10% de opacidade, sem sombras pesadas (medido no demo).
2. **Uma ação primária por contexto.** Cada página, modal ou seção tem no máximo um botão `color('primary')` preenchido. O resto é `gray`, `link()` ou fica em `ActionGroup`. (No demo, o slide-over "Ship" mostra dois botões preenchidos lado a lado, verde e azul. É exatamente o que evitar, ver §8.)
3. **Cor é semântica, não decoração.** `success`, `warning`, `danger`, `info` comunicam estado; `primary` comunica "ação/seleção". Nunca use `danger` para enfeitar, nem `primary` para status. [docs: Styling › Colors]
4. **Estrutura visual codifica informação.** `Section` agrupa por significado, `Tabs` separa contextos paralelos, `Wizard` só para sequências reais, `Fieldset` para subgrupos curtos. Nenhum container "porque fica bonito".
5. **Nativo antes de custom.** Se existe componente, prop ou enum no Filament, use-o. CSS só via *CSS hooks* (`.fi-*`) num tema Vite e com justificativa escrita. [docs: Styling › CSS hooks]
6. **Densidade proporcional à frequência.** Telas usadas o dia inteiro (listas operacionais) podem ser densas (`compact()`, colunas togláveis, filtros acima). Telas raras (onboarding, settings) respiram (`aside()`, descrições, callouts).
7. **Todo estado é desenhado.** Vazio, carregando (`lazyLoaded`, placeholders), erro de validação, sucesso (notification), sem permissão. Um estado vazio é um convite para agir.
8. **Funciona em 375 px e em dark mode por padrão.** Toda tela é verificada nos dois temas e em mobile; o Filament já empilha tabelas em cartões no mobile, então não lute contra isso.

---

## 2. Design tokens

### 2.1 Cores

Cada cor do Filament é uma paleta de 11 tons (`50`…`950`) em OKLCH. O Filament escolhe o tom pelo contexto e por contraste WCAG: texto mira 4.5:1 (`Color::WCAG_AA_TEXT`), componentes só de ícone miram 3:1 (`Color::WCAG_AA_NON_TEXT`). [docs: Styling › Colors]

| Token | Padrão do framework | Uso semântico | No demo (v5.12.3) |
|---|---|---|---|
| `primary` | `amber` | ação principal, item ativo, links, foco | **blue** (`--primary-600: oklch(0.546 0.245 262.881)`) |
| `gray` | `zinc` | superfícies, texto, bordas, ações secundárias | zinc (`--gray-950: oklch(0.141 0.005 285.823)`) |
| `success` | `green` | concluído, ativo, pago, entregue | green |
| `warning` | `amber` | pendente, em processamento, atenção | amber |
| `danger` | `red` | erro, cancelado, destrutivo | red |
| `info` | `blue` | novo, informativo, neutro-destacado | blue |

Mapeamento de tons observado:

| Elemento | Light | Dark |
|---|---|---|
| Fundo da página | `gray-50` (`oklch(0.985 0 0)`) | `gray-950` |
| Superfície (Section, tabela, stat) | branco + anel `gray-950/5` | `gray-900` + anel `white/10` |
| Botão primário | fundo `primary-600`, hover `primary-500`, texto branco | idem, tons ajustados |
| Badge | fundo da cor a 10% + texto `600` | texto `200` |
| Descrição de Stat colorida | texto `700` | texto `400` |
| Input | branco + anel `gray-950/10` + sombra `sm` | `white/5` + anel `white/20` |

**Customização (v5)**

```php
// app/Providers/Filament/AdminPanelProvider.php
use Filament\Support\Colors\Color;

return $panel
    ->colors([
        'primary' => Color::Indigo,
        'gray'    => Color::Slate,
    ]);
```

```php
// AppServiceProvider::boot() — global, também fora de painéis
use Filament\Support\Colors\Color;
use Filament\Support\Facades\FilamentColor;

FilamentColor::register([
    'primary'   => '#4f46e5',      // gera a paleta 50–950 a partir de um hex
    'danger'    => Color::Rose,
    'secondary' => Color::Indigo,  // cor extra, usável em ->color('secondary')
]);
```

Regras:
- Paletas claras (yellow, amber, lime) podem gerar botão com texto escuro. Teste o contraste em light, dark e hover. [docs: Styling › Colors]
- Nunca passe input do usuário direto como cor; mapeie para paletas definidas na aplicação (risco de CSS injection). [docs: Styling › Colors]

### 2.2 Tipografia

| Token | Valor medido no demo | Origem |
|---|---|---|
| Família | `Albert Sans` no demo; padrão do framework é **Inter** | `->font('Inter')` [docs: Styling › Overview] |
| Base do corpo | 14 px / 20 px, peso 400 | `fi-section`, células de tabela |
| Título de página (`fi-header-heading`) | 30 px / 36 px, 700 | |
| Título de Section | 16 px / 24 px, 600 | |
| Valor de Stat | 30 px / 36 px, 600 | |
| Rótulo de Stat | 14 px / 20 px, 500, `gray-400` (dark) | |
| Cabeçalho de tabela | 14 px / 20 px, 600 | |
| Badge | 12 px / 16 px, 500 | |
| Input | 14 px / 24 px | |

```php
->font('Albert Sans')                                   // via Bunny Fonts (GDPR)
->font('Inter', provider: GoogleFontProvider::class)    // Google Fonts
->font('Inter', url: asset('css/fonts.css'), provider: LocalFontProvider::class)
```

Diretriz de escolha: uma família só, sans humanista ou geométrica com bons algarismos tabulares (Inter, Albert Sans, Geist, IBM Plex Sans, Figtree). Personalidade vem do peso e do tamanho do título, não de misturar famílias. Para valores monetários em colunas, use `->numeric()`/`->money()` e alinhe à direita (`->alignEnd()`).

### 2.3 Espaçamento, raios, sombras e larguras

| Token | Valor medido | Onde |
|---|---|---|
| Gap entre widgets/seções | 24 px (`gap-6`) | grid do dashboard |
| Padding de Section/Stat | 24 px; header da Section 16 px × 24 px | |
| Padding lateral do `main` | 32 px (desktop) | |
| Raio de superfície | 12 px (`rounded-xl`) | Section, tabela, stat, wizard header |
| Raio de controle | 8 px (`rounded-lg`) | botão, input, item da sidebar |
| Raio de badge | 6 px (`rounded-md`) | |
| Botão `md` | padding 8 px × 12 px, 14 px/500, gap 6 px | |
| Badge `md` | padding 4 px × 8 px | |
| Sombra de superfície | anel 1 px (`gray-950/5` light, `white/10` dark) + `shadow-sm` | |
| Largura do conteúdo | `7xl` (padrão `Width::SevenExtraLarge`) | `->maxContentWidth(Width::Full)` para telas de dados largas [docs: Panel configuration] |
| Sidebar | 20 rem; recolhida 4.5 rem | `->sidebarWidth()`, `->collapsedSidebarWidth()` [docs: Navigation] |

Densidade: para painéis operacionais, aplique ajustes pontuais via tema (só a partir de `sm`, preservando toque no mobile) ou o plugin Compact. [docs: Styling › Overview]

```css
/* resources/css/filament/admin/theme.css (gerado por php artisan make:filament-theme) */
@source '../../../../app/Filament/**/*';
@source '../../../../resources/views/filament/**/*';

.fi-ta-text:not(.fi-inline) { @apply sm:py-2; }
.fi-btn { @apply sm:px-2.5 sm:py-1.5; }
```

### 2.4 Dark mode

O padrão segue o sistema operacional. [docs: Styling › Overview]

```php
->darkMode(false)                       // desliga
->themeSwitcher(false)                  // mantém dark, esconde o seletor
->darkMode(isForced: true)              // força dark
->defaultThemeMode(ThemeMode::Light)    // padrão claro
```

Regra para IAs: nunca escreva `bg-white` ou `text-black` soltos em views custom. Sempre o par `bg-white dark:bg-gray-900`, ou melhor, use componentes Blade `<x-filament::section>`, `<x-filament::badge>` que já resolvem os dois temas.

---

### 9.1 Bloco para Google Stitch (cole no início do prompt)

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

