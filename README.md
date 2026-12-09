# Agentic SDLC

Nesta primeira versão, o fluxo é executado sob demanda pelas skills, usando as ferramentas do GitHub ou a interface web. O controle é feito por labels, não por campos de projeto, para exigir o mínimo de configuração em cada repositório.

## Instalação

O harness é um plugin do Claude Code. As skills sempre trabalham no repositório GitHub da pasta onde o Claude Code está aberto.

Para instalar na máquina (escopo `user`, vale em todos os projetos):

```
claude plugin marketplace add Irauan/agentic-sdlc
claude plugin install agentic-sdlc@agentic-sdlc
```

Para instalar só em um projeto, rode a instalação dentro dele com `--scope project`; o plugin fica registrado no `.claude/settings.json` do projeto:

```
claude plugin install agentic-sdlc@agentic-sdlc --scope project
```

Para testar a partir de um clone local, use o caminho da pasta no lugar de `Irauan/agentic-sdlc`. As skills aparecem como `agentic-sdlc:setup`, `agentic-sdlc:idea-intake` e `agentic-sdlc:intake-triage`.

## Configurar um repositório

Ao adotar o plugin em um repositório, rode [Setup](skills/setup/SKILL.md) na pasta dele. A skill executa as configurações que o plugin precisa, em passos que só acrescentam o que falta. Hoje o único passo é o de labels: ela mostra as labels obrigatórias que faltam e, com uma única aprovação, cria todas, sem apagar, renomear nem alterar as existentes. Pode ser rodada de novo após uma atualização do plugin.

O auto-update vem desligado em marketplaces de terceiros. Para receber novas versões sem reinstalar, ligue-o uma vez por máquina: numa sessão do Claude Code, rode `/plugin`, abra a aba **Marketplaces**, escolha `agentic-sdlc` e ative o auto-update. A cada sessão o Claude Code busca a versão nova, que passa a valer na próxima abertura ou na hora com `/reload-plugins`. Só há atualização quando a versão do plugin muda (veja [Versão](#versão)).

## Worktrees

O plugin instala um hook `WorktreeCreate` que cria os worktrees das sessões em `<repo>/.worktrees/<nome>`, numa branch `<nome>` sem prefixo, a partir da branch padrão do remoto. Ele também acrescenta `.worktrees/` ao `.git/info/exclude` do repositório, sem precisar de commit. O hook precisa de `bash`, `git` e `jq`. Ele não roda com `claude --worktree --tmux`, nem para worktrees criados por comandos no terminal, e não apaga a branch quando o worktree é removido.

## Labels

O esquema de labels (lanes, estados por lane e playbooks) está em [docs/labels.md](docs/labels.md), e os playbooks em [docs/playbooks.md](docs/playbooks.md). As regras comuns às skills para trabalhar com issues estão em [docs/github-issues.md](docs/github-issues.md).

## Git

Todo repositório que usa o Agentic SDLC segue as convenções de commits e branches em [docs/git.md](docs/git.md).

## Versão

A versão do plugin segue o versionamento semântico, conforme [docs/versioning.md](docs/versioning.md).

## Capturar uma ideia

Use [Idea Intake](skills/idea-intake/SKILL.md) para transformar um relato em uma prévia de uma única issue, mesmo que ele reúna várias ideias. Após sua aprovação, a skill publica o texto com `lane:backlog` e `backlog:draft` e confere o resultado no GitHub. Na última pergunta, você decide se quer liberar a issue para triagem. A liberação troca `backlog:draft` por `backlog:intake`.

## Triar um intake

A triagem é uma atividade da lane de backlog, não uma lane nem um estado. Use [Intake Triage](skills/intake-triage/SKILL.md) com uma issue aberta em `lane:backlog` com `backlog:intake` como único estado. A skill identifica os itens, atribui os playbooks e as áreas (`area:`) e preserva o contexto de origem. Uma só ideia segue na própria issue, que passa a `backlog:triaged`. Se houver várias, a skill cria uma sub-issue por item, em `backlog:triaged`, e só fecha a mãe, também em `backlog:triaged`, depois de conferir as filhas e os vínculos. Se o intake repetir uma issue existente, ele recebe `duplicate` e é fechado como duplicado, também em `backlog:triaged`; se só alguns itens forem repetidos, eles não são criados e um comentário na mãe explica o motivo. Se a triagem exigir esclarecimento, a pergunta vai em um comentário e a issue continua em `backlog:intake` com a label `question`, que deve ser removida por quem responder. Uma issue nunca volta para `backlog:draft`.
