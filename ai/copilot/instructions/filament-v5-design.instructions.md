---
applyTo: "app/Filament/**/*.php,app/Providers/Filament/**/*.php,resources/views/filament/**/*.blade.php,resources/css/filament/**/*.css"
---

Guia completo do projeto: [docs/design/filament-v5.md](../../docs/design/filament-v5.md). Leia §1, §3, §4 e §8 e rode o checklist do §11 ao final.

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
