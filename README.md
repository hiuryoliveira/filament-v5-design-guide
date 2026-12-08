# Guia de Design Filament v5 para IAs

Guia de design e de código para painéis **FilamentPHP v5**, escrito para ser lido por IAs: geradoras de interface (Google Stitch, Figma AI, v0) e assistentes de código (Claude Code, Cursor, GitHub Copilot, Codex, Junie). O objetivo é que a IA produza telas consistentes e **100% implementáveis com componentes nativos do Filament v5**.

- Guia completo: [`docs/guia-design-filament-v5.md`](docs/guia-design-filament-v5.md)
- Validado no Google Stitch reproduzindo 3 telas do demo oficial: [`docs/validacao/`](docs/validacao/relatorio-validacao-stitch.md)

| Demo oficial | Gerado pelo Stitch com o guia |
|---|---|
| ![Demo](docs/validacao/screens/demo-2-orders-lista.jpg) | ![Stitch](docs/validacao/screens/stitch-2-orders-light.png) |

## O que tem aqui

```
docs/
  guia-design-filament-v5.md      guia completo (princípios, tokens, componentes, padrões, anti-padrões, checklist)
  screenshots/                    evidências do demo oficial v5.12.3
  validacao/                      teste no Google Stitch: prompt, relatório e comparativos
ai/
  claude-code/skills/filament-v5-design/   skill do Claude Code (inclui o guia em references/)
  claude-code/CLAUDE.md.snippet            bloco para o CLAUDE.md do projeto
  cursor/rules/filament-v5-design.mdc      regra do Cursor (ativa em app/Filament/**)
  copilot/instructions/*.instructions.md   instruções do GitHub Copilot (applyTo em app/Filament/**)
  agents/AGENTS.md.snippet                 bloco para AGENTS.md (Codex, Junie, Jules, Gemini CLI e outros)
  stitch/stitch-prompt.md                  bloco de abertura e template de prompt para o Google Stitch
install.sh                         instala tudo num projeto com um comando
```

## Instalação num projeto

### Opção 1: pedir para a IA instalar (recomendado)

Abra o projeto Laravel/Filament no Claude Code, Cursor, Codex ou outro agente com terminal e cole este prompt:

```
Instale o Guia de Design Filament v5 neste projeto:
1. Clone o repositório hiuryoliveira/filament-v5-design-guide numa pasta temporária
   (use `gh repo clone hiuryoliveira/filament-v5-design-guide /tmp/filament-v5-design-guide`
   ou `git clone git@github.com:hiuryoliveira/filament-v5-design-guide.git /tmp/filament-v5-design-guide`).
2. Leia o README.md e o install.sh do repositório para entender o que será alterado.
3. Rode `bash /tmp/filament-v5-design-guide/install.sh .` na raiz deste projeto.
   Se eu só uso uma ferramenta, passe a flag correspondente (--claude, --cursor, --copilot ou --agents).
4. Mostre o diff dos arquivos criados ou alterados (CLAUDE.md, AGENTS.md, .claude/, .cursor/, .github/, docs/design/).
5. Não faça commit sem me perguntar.
```

Depois disso, peça telas normalmente ("crie o resource de Pedidos com abas de status"). A IA vai encontrar o guia sozinha pelas regras instaladas.

### Opção 2: script

```bash
gh repo clone hiuryoliveira/filament-v5-design-guide /tmp/filament-v5-design-guide
cd /caminho/do/seu-projeto
bash /tmp/filament-v5-design-guide/install.sh .            # tudo
bash /tmp/filament-v5-design-guide/install.sh . --claude   # só Claude Code
```

O script pode ser rodado de novo para atualizar: ele substitui só o bloco marcado com `<!-- filament-v5-design:start/end -->` no `CLAUDE.md` e no `AGENTS.md`, sem tocar no resto.

### O que o script instala

| Ferramenta | Arquivo no seu projeto | Como a IA usa |
|---|---|---|
| Todas | `docs/design/filament-v5.md` + `docs/design/screenshots/` | Fonte única do guia, referenciada pelas regras abaixo |
| Claude Code | `.claude/skills/filament-v5-design/` e bloco no `CLAUDE.md` | A skill é carregada quando a tarefa envolve Filament; o `CLAUDE.md` traz as regras essenciais sempre |
| Cursor | `.cursor/rules/filament-v5-design.mdc` | Regra aplicada automaticamente em arquivos de `app/Filament/**` e do tema |
| GitHub Copilot | `.github/instructions/filament-v5-design.instructions.md` | Instruções com `applyTo` nos mesmos caminhos |
| Codex, Junie, Gemini CLI e outros | bloco no `AGENTS.md` | Lido como instruções do repositório |

### Opção 3: manual

Copie os arquivos de `ai/` para os caminhos da tabela acima e o guia para `docs/design/filament-v5.md`.

## Usando com o Google Stitch

O Stitch não lê arquivos do projeto. Abra [`ai/stitch/stitch-prompt.md`](ai/stitch/stitch-prompt.md), cole o bloco de abertura no início do prompt, troque `<SUA COR>` pela cor da marca e descreva a tela com o template. Para telas mais fiéis, cole também o §2 (Tokens) do guia. O prompt completo usado na validação está em [`docs/validacao/prompt-stitch.md`](docs/validacao/prompt-stitch.md).

## Resultado da validação

O guia foi testado no Google Stitch (dezembro de 2026) reproduzindo Dashboard, lista de Orders e Create Order do demo oficial. As telas saíram reconhecíveis como Filament, e a lista de pedidos ficou quase idêntica. O relatório completo, com as lacunas encontradas e as correções sugeridas para a próxima versão do guia, está em [`docs/validacao/relatorio-validacao-stitch.md`](docs/validacao/relatorio-validacao-stitch.md).

## Compatibilidade

Filament 5.x (verificado no demo v5.12.3), PHP 8.2+, Laravel 11.28+, Livewire 4, Tailwind CSS 4.1 para temas customizados.
