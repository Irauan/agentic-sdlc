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

Para testar a partir de um clone local, use o caminho da pasta no lugar de `Irauan/agentic-sdlc`. As skills aparecem como `agentic-sdlc:setup`, `agentic-sdlc:intake` e `agentic-sdlc:refine`.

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

## Capturar ideias

Use [Intake](skills/intake/SKILL.md) com ideias escritas ou ditadas no chat, ou com uma issue crua já aberta em `lane:backlog` com `backlog:draft` (por exemplo, criada pela interface do GitHub). A skill separa as ideias por assunto, escreve um título e um texto para cada uma, atribui o playbook e as áreas (`area:`) e procura issues que já cubram cada assunto. Ela mostra uma única prévia e, só após sua aprovação, cria as issues já em `lane:backlog` com `backlog:intake`, conferindo cada escrita no GitHub. Os assuntos repetidos não são criados; a skill aponta a issue existente e, se o novo relato trouxer contexto que ela ainda não tem, acrescenta esse contexto: numa seção ao fim do texto, se a issue ainda estiver em `backlog:draft` ou `backlog:intake`, ou num comentário, se já tiver sido refinada ou estiver em outra lane. A prévia começa com um resumo do que a skill entendeu, um assunto por linha.

Com uma issue crua, um dos assuntos fica na própria issue, que passa de `backlog:draft` para `backlog:intake`, e os demais viram issues novas, listadas num comentário na original. Se todos os assuntos forem repetidos, a issue recebe `duplicate` e é fechada como duplicada. Se faltar informação para separar os assuntos ou escolher playbook e áreas, a pergunta vai num comentário e a issue continua em `backlog:draft` com a label `question`, que deve ser removida por quem responder. Uma issue nunca volta para `backlog:draft`.

A divisão por tamanho e as dúvidas sobre o conteúdo ficam para o refinamento, que puxa as issues em `backlog:intake`.

## Refinar

Use [Refine](skills/refine/SKILL.md) com uma issue aberta em `lane:backlog` com `backlog:intake`, indicando o número ou o link dela. O refinamento trata uma issue por vez; sem a indicação, a skill lista as issues prontas e pergunta qual refinar. O intake registra a ideia; o refinamento a transforma numa especificação funcional: o que precisa ser feito e como saber que está certo, sem decidir como construir. A skill lê a issue, a discussão e o código das áreas citadas, pergunta no chat o que falta e reescreve o corpo no [formato refinado](docs/refinement.md): a story (**As a** / **I want** / **so that**), contexto, escopo, o que fica fora, requisitos com cenários **WHEN**/**THEN** (os critérios de aceite) e, para bugs, a reprodução. O corpo passa a ser autossuficiente: as próximas etapas leem só ele, e o texto do intake fica no histórico de edições do GitHub. A prévia mostra o que do intake foi deixado de fora, para sua aprovação, e cada item do critério de pronto com o trecho do corpo que o cumpre.

O plugin instala um hook `PreToolUse` que confere a estrutura do corpo com [check-refined.sh](scripts/check-refined.sh) antes de qualquer comando `gh issue edit` que adicione `backlog:refined`. Se faltar algo, como uma seção obrigatória ou um cenário sem **WHEN** e **THEN**, o hook bloqueia o comando e comenta os problemas na issue. Ele só cobre comandos `gh` rodados pelo Claude Code; a label colocada pela interface do GitHub não passa por ele. Para testar o script, rode `bash scripts/test-check-refined.sh`.

Após a aprovação, a issue passa de `backlog:intake` para `backlog:refined`. Cada issue refinada é uma única story, a unidade de valor e de aceite ([definição](docs/refinement.md#story)). Se a issue tiver mais de uma story, a skill a divide em sub-issues que já nascem em `backlog:refined`, cada uma com a própria especificação, e fecha a original. Se uma pergunta ficar sem resposta, ela vai num comentário e a issue continua em `backlog:intake` com a label `question`, que deve ser removida por quem responder.
