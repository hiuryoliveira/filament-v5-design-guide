# Guia de Design Inteligente para FilamentPHP v5

> Documento de referência para IAs geradoras de interface (Google Stitch) e IAs de código (Claude Code, Cursor, Copilot etc.).
> Objetivo: produzir telas ricas, consistentes e **100% implementáveis com componentes nativos do Filament v5**.
>
> Versão alvo: **Filament 5.x** (demo oficial verificado em **v5.12.3**, dezembro de 2026).
> Requisitos v5: PHP 8.2+, Laravel 11.28+, **Livewire 4.0+**, Tailwind CSS 4.1+ (só para tema customizado). Fonte: [Upgrade guide](https://filamentphp.com/docs/5.x/upgrade-guide).

---

## 0. Como usar este guia

| Você é… | Leia primeiro |
|---|---|
| IA visual (Google Stitch, Figma AI, v0 em modo mock) | §1 Princípios, §2 Tokens, §9.1 Bloco Stitch, §10 Exemplos |
| IA de código (Claude Code, Cursor) | §1, §3 Mapa de componentes, §4 Padrões, §9.2 Bloco código, §11 Checklist |
| Pessoa revisando uma tela | §8 Anti-padrões, §11 Checklist |

**Fontes usadas**

1. Documentação oficial v5: `https://filamentphp.com/docs/5.x/...` (cada recomendação cita a seção como `[docs: seção]`).
2. Demo oficial `https://demo.filamentphp.com` explorado em navegador real: login, Shop Dashboard, Orders (lista, slide-over, wizard), Customers em 375 px, dark e light mode. Tokens extraídos do CSS computado. Screenshots em `screenshots/`.
3. Lentes de design:
   - **Frontend Design** (skill instalada e aplicada): intencionalidade tipográfica, "estrutura visual é informação", restrição, copy de interface orientada a ação.
   - **Impeccable, UI UX Pro Max e Web Design Guidelines**: não estavam instaladas neste ambiente; usei os princípios públicos conhecidos delas (vocabulário de design anti-"AI slop", heurísticas de UX/acessibilidade, diretrizes de interface web como foco visível, alvos de toque, estados de loading, formulários e conteúdo).
   - **Astrayx**: não estava instalada e não encontrei material confiável sobre ela; **nenhum conselho deste guia é atribuído a ela**. Se você tiver a skill, rode-a sobre este guia como revisão adicional.
4. MCP Playwright: não estava disponível neste ambiente; a mesma exploração foi feita com o navegador embutido (login, navegação, viewport 1440×900 e 375×812, troca de tema, leitura de DOM e `getComputedStyle`).

---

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

## 3. Mapa de componentes

Namespaces v5: layout em `Filament\Schemas\Components\*`; campos em `Filament\Forms\Components\*`; entradas em `Filament\Infolists\Components\*`; **todas** as actions em `Filament\Actions\*`; ícones via enum `Filament\Support\Icons\Heroicon`.

| Necessidade do usuário | Componente | Código mínimo | Quando NÃO usar |
|---|---|---|---|
| Agrupar campos com título | `Section` | `Section::make('Endereço')->description('…')->schema([...])->columns(2)` | Para 1–2 campos sem relação (use só `Grid`) |
| Rótulo à esquerda, campos à direita (settings) | `Section::aside()` | `Section::make('Notificações')->aside()->schema([...])` | Em telas estreitas ou modais |
| Contextos paralelos do mesmo registro | `Tabs` | `Tabs::make()->tabs([Tab::make('Pessoal')->schema([...])])` | Quando o usuário precisa ver tudo junto para decidir |
| Sequência obrigatória | `Wizard` + `Step` | `Wizard::make([Step::make('Pedido')->icon(Heroicon::ShoppingBag)->schema([...])])` | Formulário curto (<8 campos) ou não sequencial |
| Subgrupo curto dentro de seção | `Fieldset` | `Fieldset::make('Contato')->schema([...])` | Como container principal da página |
| Layout responsivo | `Grid` / `columns()` | `Grid::make(['default' => 1, 'md' => 3])` | — |
| Coluna principal + lateral | `Flex` | `Flex::make([Section::make([...]), Section::make([...])->grow(false)])->from('md')` | Quando os blocos têm a mesma importância (use `Grid`) |
| Aviso contextual | `Callout` | `Callout::make('Teste termina em 3 dias')->description('…')->warning()` | Para feedback de ação (use `Notification`) |
| Tela/seção sem dados | `EmptyState` (schema) ou `emptyState*()` (tabela) | `EmptyState::make('Nenhum usuário ainda')->icon(Heroicon::OutlinedUser)->footer([Action::make('create')])` | — |
| Texto estático / instrução | `Text` (prime) | `Text::make('Última sincronização há 5 min')->color('gray')` | Para rótulos de campos (use `->label()`/`->helperText()`) |
| Escolha entre 2–5 opções visíveis | `ToggleButtons` / `Radio` | `ToggleButtons::make('status')->options(OrderStatus::class)->inline()` | >6 opções (use `Select`) |
| Escolha entre muitas opções | `Select` | `Select::make('customer_id')->relationship('customer','name')->searchable()->preload()->createOptionForm([...])` | Booleano (use `Toggle`) |
| Liga/desliga com efeito imediato | `Toggle` | `Toggle::make('is_active')->onColor('success')` | Consentimento legal (use `Checkbox`) |
| Itens repetidos (linhas de pedido) | `Repeater` | `Repeater::make('items')->relationship()->schema([...])->columns(4)` | Relação grande/paginada (use Relation Manager) |
| Blocos heterogêneos (conteúdo) | `Builder` | `Builder::make('content')->blocks([Block::make('heading')->schema([...])])` | Lista homogênea (use `Repeater`) |
| Texto rico | `RichEditor` / `MarkdownEditor` | `RichEditor::make('body')` | Campo curto |
| Arquivos e imagens | `FileUpload` | `FileUpload::make('images')->image()->multiple()->reorderable()` | — |
| Listagem com busca e filtro | `Table` | `TextColumn::make('name')->searchable()->sortable()` | Para 1 registro (use Infolist) |
| Status na tabela | `TextColumn::badge()` | `TextColumn::make('status')->badge()` (cor e ícone vindos do enum) | Texto livre longo |
| Valor monetário | `TextColumn::money()` | `TextColumn::make('total')->money('BRL', divideBy: 100)->alignEnd()` | — |
| Visualizar registro (só leitura) | Infolist (`TextEntry`, `IconEntry`, `RepeatableEntry`) | `TextEntry::make('status')->badge()` | Para edição |
| KPIs | `StatsOverviewWidget` + `Stat` | `Stat::make('Receita', 'R$ 1,1 mi')->description('+12%')->descriptionIcon('heroicon-m-arrow-trending-up')->color('success')->chart([...])` | Mais de 4–6 KPIs por linha |
| Tendência temporal | `ChartWidget` (`line`/`bar`) | `getType(): 'line'` | Proporções com >5 fatias (use barra) |
| Ação por linha | `recordActions()` | `->recordActions([EditAction::make(), ActionGroup::make([...])])` | — |
| Ação em massa / toolbar | `toolbarActions()` + `BulkActionGroup` | `->toolbarActions([BulkActionGroup::make([DeleteBulkAction::make()])])` | — |
| Formulário rápido sem sair da lista | Action com `schema()` em modal / `slideOver()` | `Action::make('ship')->schema([Textarea::make('notes')])->slideOver()` | Formulário com >10 campos (use página) |
| Confirmação destrutiva | `requiresConfirmation()` | `->requiresConfirmation()->modalIcon(Heroicon::OutlinedTrash)->color('danger')` | Ações reversíveis triviais |
| Feedback pós-ação | `Notification` | `Notification::make()->title('Pedido enviado')->success()->send()` | Erros de campo (use validação) |
| Recursos relacionados ao registro | Relation Manager | `php artisan make:filament-relation-manager` | Poucos itens editados junto ao pai (use Repeater) |

---

## 4. Padrões de tela

### 4.1 Dashboard com widgets

Evidência: `screenshots/01-dashboard-dark.jpg`. O Shop Dashboard do demo combina filtros de página em `Section` de 4 colunas, uma linha de 4 `Stat` com sparkline, dois `ChartWidget` lado a lado e uma tabela "Flagged Orders" em largura total. Widgets carregam com placeholder "Loading…".

Receita:
1. Filtros de página no topo (`HasFiltersForm`), no máximo 4 campos.
2. Linha de 3–4 Stats: rótulo (o quê), valor (quanto), descrição (comparado a quê) e ícone de tendência; cor só quando há julgamento (subiu bom = `success`).
3. Gráficos em pares (`$columnSpan = ['md' => 1]` num grid de 2) ou um em largura total.
4. Tabela de exceções ("o que precisa da minha atenção") por último, em `$columnSpan = 'full'`.

```php
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Select;
use Filament\Pages\Dashboard as BaseDashboard;
use Filament\Pages\Dashboard\Concerns\HasFiltersForm;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;

class Dashboard extends BaseDashboard
{
    use HasFiltersForm;

    public function filtersForm(Schema $schema): Schema
    {
        return $schema->components([
            Section::make()->schema([
                DatePicker::make('startDate')->label('De'),
                DatePicker::make('endDate')->label('Até'),
                Select::make('status')->options(OrderStatus::class)->label('Status'),
            ])->columns(3),
        ]);
    }

    public function getColumns(): int|array
    {
        return ['md' => 2, 'xl' => 4];
    }
}
```

Widgets leem filtros com `InteractsWithPageFilters` e `$this->pageFilters['startDate']`; valide esses valores antes de usá-los em query. [docs: Widgets › Overview]

### 4.2 CRUD (List / Create / Edit / View)

Estrutura v5 gerada por `php artisan make:filament-resource Customer`: `CustomerResource.php`, `Pages/`, `Schemas/CustomerForm.php`, `Tables/CustomersTable.php`. O Resource delega: `form(Schema $schema): Schema { return CustomerForm::configure($schema); }`. [docs: Resources › Overview]

- **List:** título no plural, uma ação primária no header ("Novo pedido"), abas de status com contagem (`getTabs()`), tabela com busca global, filtros e colunas togláveis. Evidência: `screenshots/02-orders-list-dark.jpg` (abas All/New/Processing/Shipped/Delivered/Cancelled com contagem carregada depois, *deferred badges*; badges de status em info/warning/success; ações em `…`).
- **Create/Edit:** forms em `Section` com `columns(2)`; campos relacionados juntos; botão primário com verbo ("Criar pedido", não "Enviar"). Use `unsavedChangesAlerts()` no painel.
- **View:** Infolist com a mesma estrutura de seções do form; ações de workflow no header (`EditAction`, "Aprovar", "Publicar").
- Recursos simples: use `--simple` (página única "Manage" com modais), como Authors no demo.

### 4.3 Formulários longos

| Situação | Padrão |
|---|---|
| Sequência com dependência (cadastro, checkout) | `Wizard` (no Create via trait `HasWizard` + `getSteps()`) [docs: Resources › Creating records] |
| Muitos campos de contextos paralelos (Funcionário: Pessoal, Contrato, Documentos) | `Tabs` com `->persistTabInQueryString()` |
| Configurações | `Section::aside()` empilhadas |
| Detalhes opcionais | `Section::collapsible()->collapsed()` |
| Campo principal + metadados | `Flex` com coluna lateral `->grow(false)` (status, datas, autor) |

Evidência: `screenshots/04-create-order-wizard-light.jpg`. O wizard do demo usa 2 passos numerados ("Order Details", "Order Items"), status como `ToggleButtons` com ícone, Select de cliente com "+" para criar inline, e endereço em grid de 3 colunas.

### 4.4 Relacionamentos

- **Repeater com `relationship()`:** itens editados junto com o pai (linhas do pedido). Mostre totais calculados de forma reativa (`->live()` + `afterStateUpdated`), como o demo faz em Expenses.
- **Relation Manager:** filhos independentes e paginados (comentários de produto).
- **Página de registros relacionados** (sub-navegação): quando os filhos merecem tela própria (Posts › Comments no demo).
- **`Select::relationship()->createOptionForm()`:** criar o relacionado sem sair do formulário.

### 4.5 Páginas customizadas, settings e onboarding

- Página custom: `php artisan make:filament-page Settings`, conteúdo montado com schemas, sem HTML solto.
- Settings: `Section::aside()` por tema (Perfil, Notificações, Segurança), um único "Salvar alterações" no rodapé.
- Onboarding: `Wizard` com `->skippable()` quando nada é obrigatório; `Callout` explicando o próximo passo; `EmptyState` com a ação de criar o primeiro registro.

### 4.6 Estados vazios

```php
// Tabela
$table
    ->emptyStateIcon('heroicon-o-shopping-bag')
    ->emptyStateHeading('Nenhum pedido ainda')
    ->emptyStateDescription('Quando um cliente comprar, o pedido aparece aqui.')
    ->emptyStateActions([
        Action::make('create')->label('Criar pedido')->url(OrderResource::getUrl('create'))->icon('heroicon-m-plus')->button(),
    ]);
```

Regra de copy: título diz o que falta, descrição diz o que vai acontecer ou o que fazer, e a ação usa o mesmo verbo do botão do header. [docs: Tables › Empty state; Schemas › Empty states]

---

## 5. Layout e responsividade

- `columns(2)` vale a partir de `lg`; abaixo é 1 coluna. Para controle fino: `columns(['default' => 1, 'md' => 2, 'xl' => 4])`. [docs: Schemas › Layouts]
- `columnSpan(['md' => 2])`, `columnSpanFull()`, `columnStart()`, `columnOrder(['default' => 2, 'lg' => 1])` reordena sem mudar o markup.
- **Container queries** para schemas em modais/slide-overs: `->gridContainer()` + `columns(['@md' => 2, '!@md' => 2])`.
- **Navegação:**
  - Sidebar (padrão) para mais de 7 itens; `->sidebarCollapsibleOnDesktop()` para telas de dados largas.
  - `->topNavigation()` só para painéis com poucos itens (até 6) e sem grupos profundos.
  - Grupos via `NavigationGroup::make()->label('Loja')->icon(Heroicon::OutlinedShoppingCart)`. **Importante:** se o grupo tem ícone, os itens dele não devem ter (o Filament exige isso para não duplicar ícones).
  - Badges de navegação só para filas acionáveis ("Pedidos novos: 165"), com `getNavigationBadgeColor()` mudando para `warning` acima de um limiar. [docs: Navigation › Overview]
  - **Clusters** agrupam resources/páginas relacionadas com sub-navegação própria (Settings › Usuários, Papéis, Integrações). [docs: Navigation › Clusters]
- **Mobile (375 px):** evidência `screenshots/05-customers-mobile-375.jpg`. Tabelas viram cartões empilhados com rótulo e valor; ações por linha viram links com ícone. Busca individual por coluna (`searchable(isIndividual: true)`) ocupa muito espaço vertical no mobile; prefira a busca global salvo necessidade real.
- Use `Split`/`Stack` de colunas (`Filament\Tables\Columns\Layout`) para listas tipo "cartão" (Authors no demo). [docs: Tables › Layout]

---

## 6. Microinterações e feedback

| Momento | Padrão Filament v5 |
|---|---|
| Ação rápida com 1–3 campos | Modal com `->schema([...])`, `->modalWidth(Width::Medium)` |
| Ação com contexto lateral (enviar, atribuir) | `->slideOver()` (evidência `screenshots/03-slide-over-ship.jpg`) |
| Ação destrutiva | `->requiresConfirmation()->color('danger')->modalIcon('heroicon-o-trash')->modalHeading('Excluir pedido')->modalDescription('Esta ação não pode ser desfeita.')->modalSubmitActionLabel('Excluir')` |
| Variante da ação principal | `->extraModalFooterActions(fn (Action $action) => [$action->makeModalSubmitAction('shipAndNotify', arguments: ['notify' => true])->color('gray')])` |
| Muitas ações por linha | 1 ação visível + `ActionGroup::make([...])` (ícone `…`) |
| Ação contextual por estado | `->visible(fn (Order $r) => $r->status === OrderStatus::Processing)` |
| Atalho | `->keyBindings(['mod+shift+p'])` (Posts no demo) |
| Sucesso | `Notification::make()->title('Pedido enviado')->success()->send()` (6 s padrão) |
| Algo que exige ação | `->persistent()` + `->actions([Action::make('view')->url(...)])` |
| Notificações assíncronas | Database notifications (sino no topbar) |
| Carregamento | Widgets lazy com placeholder; `->lazyLoaded()` em tabelas pesadas; `->deferLoading()` em listas lentas; badges de abas adiadas |
| Atualização ao vivo | `->poll('10s')` só onde o dado muda sozinho (fila, status de job) |
| Ícones | Heroicons via enum: `Heroicon::OutlinedDocumentText` para navegação/outline, `Heroicon::...` (solid) e `heroicon-m-*` (mini) em botões e badges |

Consistência de verbo: o botão "Enviar pedido" gera a notificação "Pedido enviado"; a ação "Arquivar" gera "Arquivado". Nunca "Sucesso!".

---

## 7. Acessibilidade e conteúdo

- **Contraste:** confie no mapa de tons do Filament (WCAG AA) e verifique paletas customizadas nos dois temas, inclusive hover. Para AAA, estenda `ButtonComponent::getColorMap()`. [docs: Styling › Colors]
- **Rótulos:** todo campo tem `->label()` em linguagem do usuário ("E-mail", não "email_address"). Placeholder não substitui label.
- **Helper text:** `->helperText('Usado para enviar a nota fiscal.')` explica o porquê, não repete o rótulo. Para dica curta junto ao rótulo, use `->hint()` e `->hintIcon()`.
- **Erros:** mensagens de validação dizem o que corrigir ("Informe um CEP com 8 dígitos"), sem pedir desculpas. Personalize com `->validationMessages([...])`.
- **Ícones só de ícone** precisam de `->tooltip()` e `->label()` (vira `aria-label`).
- **Cor nunca sozinha:** badges de status levam ícone além da cor (o demo faz isso em New/Processing/Shipped/Delivered).
- **Foco e teclado:** não remova `outline`/anéis de foco em CSS custom; mantenha atalhos (`Cmd/Ctrl+K` abre a busca global).
- **Alvos de toque:** não reduza padding de botões abaixo de `sm`.
- **Tom de voz:** frases curtas, sentence case, verbos de ação, português claro. Botões: "Salvar alterações", "Criar cliente", "Exportar CSV". Evite "Submeter", "OK", "Clique aqui".
- **Enums como fonte única:** implemente `HasLabel`, `HasColor`, `HasIcon` no enum de status para que badge, filtro, ToggleButtons e Select fiquem coerentes. [docs: Advanced › Enum tricks]

---

## 8. Anti-padrões

| Anti-padrão | Por que é ruim | Faça assim |
|---|---|---|
| Dois botões preenchidos de cores diferentes no mesmo rodapé (visto no slide-over "Ship" do demo) | Divide a atenção; o usuário não sabe qual é o caminho padrão | Um `primary`; variante como `gray` ou dentro de `extraModalFooterActions` |
| Tudo em `Section` com título, inclusive grupos de 1 campo | Ruído; "card soup" | `Grid`/`Group` sem título para agrupamentos triviais |
| `Wizard` para 5 campos | Cliques extras sem ganho | Form simples em 1–2 Sections |
| `Tabs` escondendo campos obrigatórios | Erro de validação numa aba invisível | Campos obrigatórios na 1ª aba ou em Wizard |
| Cor `danger` em métricas neutras, `primary` em status | Quebra a semântica de cor | Cores semânticas por enum `HasColor` |
| HTML/Tailwind solto em Blade com `bg-white` | Quebra dark mode e o tema | Componentes `<x-filament::*>` ou schemas |
| CSS mirando classes Tailwind internas (`.px-4`, `.rounded-xl`) | Quebra no próximo update | Só CSS hooks `.fi-*` [docs: Styling › CSS hooks] |
| Mais de 6 Stats numa linha, gráfico de pizza com 10 fatias | Ilegível | 3–4 Stats; barras ordenadas |
| Tabela com 12 colunas visíveis | Rolagem horizontal, mobile ruim | `->toggleable(isToggledHiddenByDefault: true)` nas secundárias |
| `poll('1s')` em tudo | Carga no servidor e tela "piscando" | Poll só onde o dado muda sozinho, ≥10 s |
| Copiar código v3 (`Forms\Form $form`, `->actions()` na tabela, `Filament\Tables\Actions\EditAction`) | Não compila ou dispara deprecações na v5 | `Schema $schema`, `recordActions()`, `toolbarActions()`, `Filament\Actions\EditAction` |
| Ícone no grupo de navegação **e** nos itens | O Filament rejeita, e é visualmente redundante | Ícone em um nível só |
| Mensagens "Sucesso!" / "Erro!" | Não dizem o que aconteceu | "Cliente criado", "Não foi possível enviar: e-mail inválido" |

**Diferenças v3/v4 → v5 que IAs costumam errar**

| Antigo (v3) | v4/v5 |
|---|---|
| `use Filament\Forms\Form; public static function form(Form $form): Form` | `use Filament\Schemas\Schema; public static function form(Schema $schema): Schema` com `$schema->components([...])` |
| `Filament\Forms\Components\Section/Grid/Tabs/Wizard` | `Filament\Schemas\Components\Section/Grid/Tabs/Wizard` |
| `Filament\Tables\Actions\EditAction` | `Filament\Actions\EditAction` (actions unificadas) |
| `->actions([...])` / `->bulkActions([...])` na tabela | `->recordActions([...])` / `->toolbarActions([BulkActionGroup::make([...])])` |
| `protected static ?string $navigationIcon = 'heroicon-o-...'` | `protected static string\|BackedEnum\|null $navigationIcon = Heroicon::OutlinedDocumentText` |
| `protected static ?string $navigationGroup` | `protected static string\|UnitEnum\|null $navigationGroup` |
| `Filament\Forms\Get` | `Filament\Schemas\Components\Utilities\Get` |
| `Split` (layout de form) | `Flex` |
| Livewire 3 | **Livewire 4** obrigatório na v5; código Livewire custom segue o guia de upgrade do Livewire |
| Tailwind 3 / `tailwind.config.js` | Tailwind 4.1 com `@source` no `theme.css` |

A v5 mantém essencialmente a API da v4 (a mudança principal é a base em Livewire 4); o script `vendor/bin/filament-v5` faz a migração automática. [docs: Upgrade guide]

---

## 9. Instruções para IAs geradoras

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

### 9.2 Bloco para IAs de código (cole em CLAUDE.md / .cursorrules)

```
Você gera código FilamentPHP v5 (PHP 8.2+, Laravel 11.28+, Livewire 4, Tailwind 4.1).

ANTES DE CODAR
- Se o projeto tiver Laravel Boost com a skill filament/filament instalada, use-a e consulte a busca de docs dela.
- Para features complexas, primeiro escreva um plano (resources, modelos, forms, tabelas, autorização, testes) e resolva dúvidas de negócio.

ESTRUTURA
- Gere com artisan: make:filament-resource (com --generate, --view, --simple quando couber), make:filament-widget (--stats-overview, --chart), make:filament-page, make:filament-relation-manager, make:filament-theme.
- Resource delega para Schemas/XForm.php, Schemas/XInfolist.php e Tables/XTable.php com métodos estáticos configure().

APIs OBRIGATÓRIAS (v5)
- form(Schema $schema): Schema e $schema->components([...]). Nunca Filament\Forms\Form.
- Layout: Filament\Schemas\Components\{Section, Grid, Flex, Fieldset, Tabs, Tabs\Tab, Wizard, Wizard\Step, Group, Callout, EmptyState, Text}.
- Campos: Filament\Forms\Components\*. Entradas: Filament\Infolists\Components\*.
- Actions: sempre Filament\Actions\* (Action, EditAction, DeleteAction, ViewAction, CreateAction, ActionGroup, BulkActionGroup, DeleteBulkAction, ExportAction, ImportAction).
- Tabela: ->recordActions([...]), ->toolbarActions([...]), ->headerActions([...]), ->filters([...]).
- Ícones: Filament\Support\Icons\Heroicon enum (Heroicon::OutlinedUserGroup). Propriedades tipadas: string|BackedEnum|null $navigationIcon, string|UnitEnum|null $navigationGroup.
- Larguras: Filament\Support\Enums\Width. Alinhamento: Alignment. Tamanhos: TextSize, FontWeight, IconSize.

DESIGN
- Siga o Guia de Design Inteligente Filament v5 (§1 princípios, §8 anti-padrões, §11 checklist).
- Status sempre por enum PHP implementando HasLabel, HasColor, HasIcon; use o enum em badge, filtro, ToggleButtons e Select.
- Uma ação primária por contexto. Destrutivas com requiresConfirmation() e color('danger').
- Toda tabela: searchable/sortable nas colunas-chave, filtros relevantes, emptyState* com ação, colunas secundárias toggleable, money/numeric alinhados ao fim.
- Todo form: Sections com títulos de negócio, columns(2) em desktop, labels e helperText em português claro, required() e validação explícita.
- Notificações com título no particípio do verbo da ação ("Pedido enviado").
- Nada de HTML/CSS fora do sistema. Se inevitável: view Blade com componentes <x-filament::*>, classes com par dark:, e CSS só via hooks .fi-* no theme.css. Explique a justificativa em comentário.
- Segurança: valide $filter e $this->pageFilters contra opções conhecidas; nunca use input do usuário como cor ou em query crua; use policies.

ENTREGA
- Inclua testes Pest/PHPUnit com os helpers de teste do Filament (livewire(ListX::class)->assertCanSeeTableRecords(...)).
- Rode o checklist §11 e informe itens não atendidos.
```

### 9.3 Template de prompt reutilizável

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

---

## 10. Exemplos completos

> Pressupõe um enum de status assim (padrão para os três exemplos):

```php
namespace App\Enums;

use Filament\Support\Contracts\HasColor;
use Filament\Support\Contracts\HasIcon;
use Filament\Support\Contracts\HasLabel;
use Filament\Support\Icons\Heroicon;

enum OrderStatus: string implements HasLabel, HasColor, HasIcon
{
    case New = 'new';
    case Processing = 'processing';
    case Shipped = 'shipped';
    case Delivered = 'delivered';
    case Cancelled = 'cancelled';

    public function getLabel(): string
    {
        return match ($this) {
            self::New => 'Novo',
            self::Processing => 'Em separação',
            self::Shipped => 'Enviado',
            self::Delivered => 'Entregue',
            self::Cancelled => 'Cancelado',
        };
    }

    public function getColor(): string
    {
        return match ($this) {
            self::New => 'info',
            self::Processing => 'warning',
            self::Shipped, self::Delivered => 'success',
            self::Cancelled => 'danger',
        };
    }

    public function getIcon(): Heroicon
    {
        return match ($this) {
            self::New => Heroicon::Sparkles,
            self::Processing => Heroicon::ArrowPath,
            self::Shipped => Heroicon::Truck,
            self::Delivered => Heroicon::CheckBadge,
            self::Cancelled => Heroicon::XCircle,
        };
    }
}
```

### 10.1 Dashboard de vendas

**Descrição para Stitch**

> Painel Filament v5, light e dark. Título "Vendas". Primeira faixa: cartão de filtros com 3 campos em linha (De, Até, Status). Segunda faixa: 4 KPIs em cartões iguais: "Receita no período" R$ 184.320 (descrição verde "+12% vs. período anterior" com seta para cima, sparkline verde); "Pedidos" 1.069 (descrição cinza "3,1 itens por pedido"); "Ticket médio" R$ 172,40; "Taxa de cancelamento" 9,1% (descrição âmbar "97 pedidos cancelados"). Terceira faixa: dois cartões lado a lado: gráfico de linha "Receita mensal" (12 meses, linha primária sólida vs. ano anterior tracejada cinza) e gráfico de barras horizontais "Top 5 produtos". Última faixa: tabela em largura total "Pedidos que precisam de atenção" com colunas Número, Cliente, Status (badge), Total (à direita), Atrasado há; ação "Ver" por linha.

**Código**

```php
// app/Filament/Widgets/SalesOverview.php
namespace App\Filament\Widgets;

use App\Models\Order;
use Filament\Widgets\Concerns\InteractsWithPageFilters;
use Filament\Widgets\StatsOverviewWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;

class SalesOverview extends StatsOverviewWidget
{
    use InteractsWithPageFilters;

    protected static ?int $sort = 1;
    protected ?string $pollingInterval = null;

    protected function getStats(): array
    {
        $start = $this->pageFilters['startDate'] ?? now()->subDays(30)->toDateString();
        $end   = $this->pageFilters['endDate']   ?? now()->toDateString();

        $orders  = Order::query()->whereBetween('created_at', [$start, $end]);
        $revenue = (clone $orders)->sum('total') / 100;
        $count   = (clone $orders)->count();
        $cancelled = (clone $orders)->where('status', 'cancelled')->count();

        return [
            Stat::make('Receita no período', 'R$ ' . number_format($revenue, 0, ',', '.'))
                ->description('+12% vs. período anterior')
                ->descriptionIcon('heroicon-m-arrow-trending-up')
                ->color('success')
                ->chart([12, 18, 15, 22, 19, 27, 31]),
            Stat::make('Pedidos', number_format($count, 0, ',', '.'))
                ->description('3,1 itens por pedido'),
            Stat::make('Ticket médio', 'R$ ' . number_format($count ? $revenue / $count : 0, 2, ',', '.')),
            Stat::make('Taxa de cancelamento', $count ? round($cancelled / $count * 100, 1) . '%' : '0%')
                ->description("{$cancelled} pedidos cancelados")
                ->descriptionIcon('heroicon-m-x-circle')
                ->color('warning'),
        ];
    }
}
```

```php
// app/Filament/Widgets/MonthlyRevenueChart.php
namespace App\Filament\Widgets;

use Filament\Widgets\ChartWidget;

class MonthlyRevenueChart extends ChartWidget
{
    protected ?string $heading = 'Receita mensal';
    protected static ?int $sort = 2;
    protected ?string $maxHeight = '300px';

    public ?string $filter = 'year';

    protected function getFilters(): ?array
    {
        return ['quarter' => 'Último trimestre', 'year' => 'Últimos 12 meses'];
    }

    protected function getData(): array
    {
        // Valide $this->filter contra getFilters() antes de usar em query.
        return [
            'datasets' => [
                ['label' => 'Últimos 12 meses', 'data' => [21, 34, 28, 52, 33, 74, 91, 58, 50, 80, 118, 46]],
                ['label' => '12 meses anteriores', 'data' => [18, 17, 19, 23, 27, 42, 44, 36, 40, 22, 66, 22], 'borderDash' => [5, 5]],
            ],
            'labels' => ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'],
        ];
    }

    protected function getType(): string
    {
        return 'line';
    }
}
```

```php
// app/Filament/Widgets/OrdersNeedingAttention.php
namespace App\Filament\Widgets;

use App\Filament\Resources\Orders\OrderResource;
use App\Models\Order;
use Filament\Actions\Action;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Filament\Widgets\TableWidget;

class OrdersNeedingAttention extends TableWidget
{
    protected static ?int $sort = 4;
    protected int|string|array $columnSpan = 'full';

    public function table(Table $table): Table
    {
        return $table
            ->heading('Pedidos que precisam de atenção')
            ->query(Order::query()->where('status', 'processing')->where('created_at', '<', now()->subDays(3)))
            ->columns([
                TextColumn::make('number')->label('Número')->searchable()->copyable(),
                TextColumn::make('customer.name')->label('Cliente'),
                TextColumn::make('status')->label('Status')->badge(),
                TextColumn::make('total')->label('Total')->money('BRL', divideBy: 100)->alignEnd(),
                TextColumn::make('created_at')->label('Atrasado há')->since(),
            ])
            ->recordActions([
                Action::make('view')->label('Ver')->url(fn (Order $record) => OrderResource::getUrl('view', ['record' => $record])),
            ])
            ->emptyStateIcon('heroicon-o-check-circle')
            ->emptyStateHeading('Nenhum pedido atrasado')
            ->emptyStateDescription('Pedidos em separação há mais de 3 dias aparecem aqui.')
            ->paginated([5, 10]);
    }
}
```

A página `Dashboard` com `HasFiltersForm` está em §4.1.

### 10.2 Cadastro de cliente com wizard

**Descrição para Stitch**

> Página "Novo cliente" num painel Filament v5. Breadcrumb "Clientes > Criar". No topo, cartão do wizard com 3 passos horizontais numerados e conectados por chevrons: 1 "Identificação" (ativo, número em círculo com borda primária), 2 "Endereço", 3 "Preferências". Abaixo, cartão com campos em 2 colunas: Tipo de pessoa (botões de alternância "Pessoa física" / "Pessoa jurídica" com ícones), Nome, CPF/CNPJ com máscara, E-mail com ícone de envelope, Telefone. Rodapé do cartão: botão "Voltar" cinza à esquerda (desabilitado no passo 1) e "Próximo" primário à direita; no último passo, "Criar cliente". Um callout azul discreto no passo 3 explicando que as preferências podem ser alteradas depois.

**Código**

```php
// app/Filament/Resources/Customers/Pages/CreateCustomer.php
namespace App\Filament\Resources\Customers\Pages;

use App\Filament\Resources\Customers\CustomerResource;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Forms\Components\ToggleButtons;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Resources\Pages\CreateRecord;
use Filament\Resources\Pages\CreateRecord\Concerns\HasWizard;
use Filament\Schemas\Components\Callout;
use Filament\Schemas\Components\Grid;
use Filament\Schemas\Components\Wizard\Step;
use Filament\Support\Icons\Heroicon;

class CreateCustomer extends CreateRecord
{
    use HasWizard;

    protected static string $resource = CustomerResource::class;

    protected function getSteps(): array
    {
        return [
            Step::make('Identificação')
                ->icon(Heroicon::OutlinedIdentification)
                ->description('Quem é o cliente')
                ->columns(2)
                ->schema([
                    ToggleButtons::make('type')
                        ->label('Tipo de pessoa')
                        ->options(['individual' => 'Pessoa física', 'company' => 'Pessoa jurídica'])
                        ->icons(['individual' => Heroicon::OutlinedUser, 'company' => Heroicon::OutlinedBuildingOffice])
                        ->default('individual')
                        ->inline()
                        ->live()
                        ->columnSpanFull(),
                    TextInput::make('name')
                        ->label(fn (Get $get) => $get('type') === 'company' ? 'Razão social' : 'Nome completo')
                        ->required()
                        ->maxLength(255),
                    TextInput::make('document')
                        ->label(fn (Get $get) => $get('type') === 'company' ? 'CNPJ' : 'CPF')
                        ->mask(fn (Get $get) => $get('type') === 'company' ? '99.999.999/9999-99' : '999.999.999-99')
                        ->required()
                        ->unique(ignoreRecord: true),
                    TextInput::make('email')
                        ->label('E-mail')
                        ->email()
                        ->prefixIcon(Heroicon::OutlinedEnvelope)
                        ->helperText('Usado para enviar notas fiscais e atualizações de pedido.')
                        ->required(),
                    TextInput::make('phone')->label('Telefone')->tel()->mask('(99) 99999-9999'),
                ]),

            Step::make('Endereço')
                ->icon(Heroicon::OutlinedMapPin)
                ->description('Onde entregar')
                ->schema([
                    Grid::make(['default' => 1, 'md' => 3])->schema([
                        TextInput::make('zip')->label('CEP')->mask('99999-999')->required(),
                        TextInput::make('street')->label('Rua')->required()->columnSpan(['md' => 2]),
                        TextInput::make('number')->label('Número')->required(),
                        TextInput::make('city')->label('Cidade')->required(),
                        Select::make('state')->label('UF')->options(config('brazil.states'))->searchable()->required(),
                    ]),
                ]),

            Step::make('Preferências')
                ->icon(Heroicon::OutlinedAdjustmentsHorizontal)
                ->description('Como falar com o cliente')
                ->schema([
                    Callout::make('Você pode mudar isso depois')
                        ->description('As preferências ficam na aba "Comunicação" do cliente.')
                        ->info(),
                    CheckboxList::make('channels')
                        ->label('Canais de contato')
                        ->options(['email' => 'E-mail', 'whatsapp' => 'WhatsApp', 'sms' => 'SMS'])
                        ->columns(3),
                    Toggle::make('marketing_opt_in')->label('Aceita receber ofertas'),
                ]),
        ];
    }

    protected function getCreatedNotificationTitle(): ?string
    {
        return 'Cliente criado';
    }
}
```

> Nota v5: o utilitário `Get` vem de `Filament\Schemas\Components\Utilities\Get` (desde a v4). O import `Filament\Forms\Get` é da v3 e não deve ser usado.

### 10.3 Listagem de pedidos com filtros e ações em massa

**Descrição para Stitch**

> Página "Pedidos" num painel Filament v5. Header: título à esquerda; à direita botão cinza "Exportar" e botão primário "Novo pedido". Abaixo, abas em pílula: Todos 1.069 · Novos 165 · Em separação 160 · Enviados 223 · Entregues 424 · Cancelados 97. Cartão da tabela: barra com "Agrupar por", busca, ícone de filtro com contador e ícone de colunas. Filtros recolhíveis acima da tabela (Status, Período, Mostrar excluídos). Colunas: checkbox, Número (copiável), Cliente com e-mail em cinza abaixo, Status (badge com ícone), Total (à direita, BRL), Frete (à direita), Data do pedido. Ações por linha: botão-link "Despachar" visível só em pedidos em separação, e menu "⋮" com Ver, Editar, Excluir. Ao selecionar linhas, aparece "Ações em massa" com "Marcar como enviado" e "Excluir selecionados" (vermelho). Rodapé com soma de Total e Frete e paginação.

**Código**

```php
// app/Filament/Resources/Orders/Tables/OrdersTable.php
namespace App\Filament\Resources\Orders\Tables;

use App\Enums\OrderStatus;
use App\Models\Order;
use Filament\Actions\Action;
use Filament\Actions\ActionGroup;
use Filament\Actions\BulkAction;
use Filament\Actions\BulkActionGroup;
use Filament\Actions\DeleteAction;
use Filament\Actions\DeleteBulkAction;
use Filament\Actions\EditAction;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Textarea;
use Filament\Notifications\Notification;
use Filament\Support\Enums\Width;
use Filament\Tables\Columns\Summarizers\Sum;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Enums\FiltersLayout;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TrashedFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;

class OrdersTable
{
    public static function configure(Table $table): Table
    {
        return $table
            ->defaultSort('created_at', 'desc')
            ->columns([
                TextColumn::make('number')->label('Número')->searchable()->sortable()->copyable(),
                TextColumn::make('customer.name')
                    ->label('Cliente')
                    ->description(fn (Order $record) => $record->customer?->email)
                    ->searchable()
                    ->sortable(),
                TextColumn::make('status')->label('Status')->badge()->sortable(),
                TextColumn::make('total')
                    ->label('Total')
                    ->money('BRL', divideBy: 100)
                    ->alignEnd()
                    ->sortable()
                    ->summarize(Sum::make()->money('BRL', divideBy: 100)),
                TextColumn::make('shipping_cost')
                    ->label('Frete')
                    ->money('BRL', divideBy: 100)
                    ->alignEnd()
                    ->toggleable()
                    ->summarize(Sum::make()->money('BRL', divideBy: 100)),
                TextColumn::make('created_at')->label('Data do pedido')->date('d/m/Y')->sortable(),
            ])
            ->filters([
                SelectFilter::make('status')->label('Status')->options(OrderStatus::class)->multiple(),
                Filter::make('created_at')
                    ->schema([
                        DatePicker::make('from')->label('De'),
                        DatePicker::make('until')->label('Até'),
                    ])
                    ->columns(2)
                    ->query(fn (Builder $query, array $data) => $query
                        ->when($data['from'] ?? null, fn ($q, $d) => $q->whereDate('created_at', '>=', $d))
                        ->when($data['until'] ?? null, fn ($q, $d) => $q->whereDate('created_at', '<=', $d))),
                TrashedFilter::make()->label('Mostrar excluídos'),
            ], layout: FiltersLayout::AboveContentCollapsible)
            ->filtersFormColumns(3)
            ->groups(['status', 'created_at'])
            ->recordActions([
                Action::make('ship')
                    ->label('Despachar')
                    ->icon('heroicon-m-truck')
                    ->link()
                    ->visible(fn (Order $record) => $record->status === OrderStatus::Processing)
                    ->schema([
                        Textarea::make('notes')->label('Observações de envio')->rows(4),
                    ])
                    ->slideOver()
                    ->modalWidth(Width::Medium)
                    ->modalSubmitActionLabel('Despachar')
                    ->action(function (Order $record, array $data) {
                        $record->update(['status' => OrderStatus::Shipped, 'shipping_notes' => $data['notes'] ?? null]);
                        Notification::make()->title('Pedido despachado')->success()->send();
                    }),
                ActionGroup::make([
                    ViewAction::make(),
                    EditAction::make(),
                    DeleteAction::make(),
                ]),
            ])
            ->toolbarActions([
                BulkActionGroup::make([
                    BulkAction::make('markShipped')
                        ->label('Marcar como enviado')
                        ->icon('heroicon-m-truck')
                        ->requiresConfirmation()
                        ->modalDescription('Os pedidos selecionados passam para "Enviado" e o cliente é avisado por e-mail.')
                        ->action(fn (Collection $records) => $records->each->update(['status' => OrderStatus::Shipped]))
                        ->deselectRecordsAfterCompletion()
                        ->successNotificationTitle('Pedidos marcados como enviados'),
                    DeleteBulkAction::make()->label('Excluir selecionados'),
                ]),
            ])
            ->emptyStateIcon('heroicon-o-shopping-bag')
            ->emptyStateHeading('Nenhum pedido encontrado')
            ->emptyStateDescription('Ajuste os filtros ou crie um pedido manualmente.');
    }
}
```

```php
// app/Filament/Resources/Orders/Pages/ListOrders.php
namespace App\Filament\Resources\Orders\Pages;

use App\Enums\OrderStatus;
use App\Filament\Exports\OrderExporter;
use App\Filament\Resources\Orders\OrderResource;
use App\Models\Order;
use Filament\Actions\CreateAction;
use Filament\Actions\ExportAction;
use Filament\Resources\Pages\ListRecords;
use Filament\Schemas\Components\Tabs\Tab;
use Illuminate\Database\Eloquent\Builder;

class ListOrders extends ListRecords
{
    protected static string $resource = OrderResource::class;

    protected function getHeaderActions(): array
    {
        return [
            ExportAction::make()->exporter(OrderExporter::class)->label('Exportar')->color('gray'),
            CreateAction::make()->label('Novo pedido'),
        ];
    }

    public function getTabs(): array
    {
        $tabs = ['all' => Tab::make('Todos')->badge(fn () => Order::count())];

        foreach (OrderStatus::cases() as $status) {
            $tabs[$status->value] = Tab::make($status->getLabel())
                ->icon($status->getIcon())
                ->badge(fn () => Order::where('status', $status)->count())
                ->badgeColor($status->getColor())
                ->modifyQueryUsing(fn (Builder $query) => $query->where('status', $status));
        }

        return $tabs;
    }
}
```

> Diferença em relação ao demo: o slide-over "Despachar" aqui tem **um** botão primário; a variante "Despachar e avisar cliente", se necessária, entra via `extraModalFooterActions()` em `color('gray')`.

---

## 11. Checklist de qualidade

**Estrutura**
- [ ] Usa só APIs v5 (`Schema`, `Filament\Actions\*`, `recordActions`, `toolbarActions`, `Heroicon` enum).
- [ ] Cada container (Section/Tabs/Wizard/Fieldset) tem motivo semântico; nenhum container de 1 campo sem necessidade.
- [ ] Wizard só para sequência real; Tabs só para contextos paralelos.

**Hierarquia e ação**
- [ ] Exatamente uma ação primária por página/modal/seção.
- [ ] Ações destrutivas com `requiresConfirmation()`, `color('danger')` e descrição da consequência.
- [ ] Mais de 2 ações por linha estão num `ActionGroup`.

**Cor e tipografia**
- [ ] Cores usadas só pela semântica (status via enum `HasColor`).
- [ ] Badges de status têm ícone além da cor.
- [ ] Valores numéricos/monetários formatados (`money`, `numeric`) e alinhados à direita.
- [ ] Paleta customizada verificada em light, dark e hover (AA).

**Estados**
- [ ] Estado vazio com título, descrição e ação.
- [ ] Carregamento considerado (widgets lazy, `deferLoading`/`lazyLoaded` em tabelas pesadas).
- [ ] Notificação de sucesso com verbo coerente ("Pedido enviado").
- [ ] Mensagens de validação dizem como corrigir.
- [ ] Ações e páginas respeitam policies (escondidas sem permissão).

**Responsividade e acessibilidade**
- [ ] Testado em 375 px e 1440 px.
- [ ] Testado em light e dark.
- [ ] Todo campo tem label; ícones isolados têm tooltip/label.
- [ ] Foco visível preservado; nenhum CSS remove outline.
- [ ] Colunas secundárias `toggleable()`; sem rolagem horizontal desnecessária.

**Código**
- [ ] Nenhum HTML/CSS solto; customização só via `.fi-*` no `theme.css`, com justificativa.
- [ ] Filtros e page filters validados antes de entrar em query.
- [ ] Testes com os helpers de teste do Filament.

---

## Apêndice A. Evidências do demo (v5.12.3)

| Arquivo | O que mostra |
|---|---|
| `screenshots/01-dashboard-dark.jpg` | Shop Dashboard: filtros de página, 4 Stats com sparkline e descrição colorida, 2 gráficos de linha lado a lado |
| `screenshots/02-orders-list-dark.jpg` | Lista de pedidos: abas de status com contagem adiada, toolbar (agrupar, busca, filtro, colunas), badges com ícone, menu `⋮` |
| `screenshots/03-slide-over-ship.jpg` | Slide-over "Ship" com Textarea e rodapé com dois botões preenchidos (anti-padrão comentado em §8) |
| `screenshots/04-create-order-wizard-light.jpg` | Wizard de 2 passos em light mode, ToggleButtons com ícones, Select com criação inline, grid de endereço em 3 colunas |
| `screenshots/05-customers-mobile-375.jpg` | Tabela empilhada em cartões no mobile, busca individual por coluna ocupando espaço |

Funcionalidades catalogadas na página inicial do demo (61): tabelas responsivas, colunas de imagem/cor, summarizers, edição inline, agrupamento, colunas togláveis, layouts split/stack, reordenação por arraste, tooltips de texto truncado, colunas copiáveis; Wizard, Repeater, Builder, Rich editor, uploads, Color picker, criação inline, campos condicionais e reativos, Tabs; Query builder, Select/Ternary/Trashed filters, filtros acima do conteúdo; action groups, slide-overs, modal forms, confirmações, ações de URL, estado dinâmico, infolist em modal, bulk actions, ações extras no rodapé; replicate, atalhos de teclado, export/import, badge em action, workflow por status; badges de navegação, sub-navegação, abas de página com badges adiados, widgets, relation managers, soft deletes, busca global (`⌘K`).

## Apêndice B. Referências da documentação v5

- Styling: [Overview](https://filamentphp.com/docs/5.x/styling/overview) · [Colors](https://filamentphp.com/docs/5.x/styling/colors) · [CSS hooks](https://filamentphp.com/docs/5.x/styling/css-hooks) · [Icons](https://filamentphp.com/docs/5.x/styling/icons)
- Schemas: [Layouts](https://filamentphp.com/docs/5.x/schemas/layouts) · [Sections](https://filamentphp.com/docs/5.x/schemas/sections) · [Tabs](https://filamentphp.com/docs/5.x/schemas/tabs) · [Wizards](https://filamentphp.com/docs/5.x/schemas/wizards) · [Callouts](https://filamentphp.com/docs/5.x/schemas/callouts) · [Empty states](https://filamentphp.com/docs/5.x/schemas/empty-states) · [Primes](https://filamentphp.com/docs/5.x/schemas/primes)
- Resources: [Overview](https://filamentphp.com/docs/5.x/resources/overview) · [Creating records](https://filamentphp.com/docs/5.x/resources/creating-records) · [Managing relationships](https://filamentphp.com/docs/5.x/resources/managing-relationships)
- Tables: [Overview](https://filamentphp.com/docs/5.x/tables/overview) · [Text column](https://filamentphp.com/docs/5.x/tables/columns/text) · [Filters layout](https://filamentphp.com/docs/5.x/tables/filters/layout) · [Empty state](https://filamentphp.com/docs/5.x/tables/empty-state) · [Layout](https://filamentphp.com/docs/5.x/tables/layout)
- Actions: [Overview](https://filamentphp.com/docs/5.x/actions/overview) · [Modals](https://filamentphp.com/docs/5.x/actions/modals)
- Widgets: [Overview](https://filamentphp.com/docs/5.x/widgets/overview) · [Stats](https://filamentphp.com/docs/5.x/widgets/stats-overview) · [Charts](https://filamentphp.com/docs/5.x/widgets/charts)
- [Notifications](https://filamentphp.com/docs/5.x/notifications/overview) · [Navigation](https://filamentphp.com/docs/5.x/navigation/overview) · [Panel configuration](https://filamentphp.com/docs/5.x/panel-configuration) · [AI-assisted development](https://filamentphp.com/docs/5.x/introduction/ai) · [Upgrade guide](https://filamentphp.com/docs/5.x/upgrade-guide)
