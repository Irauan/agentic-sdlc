# Agentic SDLC

Nesta primeira versão, o fluxo é executado sob demanda pelas skills, usando as ferramentas do GitHub ou a interface web. O controle é feito por labels, não por campos de projeto, para exigir o mínimo de configuração em cada repositório.

## Labels

O esquema de labels (lanes, estados por lane e playbooks) está em [docs/labels.md](docs/labels.md).

## Capturar uma ideia

Use [Idea Intake](.agents/skills/idea-intake/SKILL.md) para transformar um relato em uma prévia de uma única issue, mesmo que ele reúna várias ideias. Após sua aprovação, a skill publica o texto com `lane:backlog` e `backlog:draft` e confere o resultado no GitHub. Na última pergunta, você decide se quer liberar a issue para triagem. A liberação troca `backlog:draft` por `backlog:intake`.

## Triar um intake

A triagem é uma atividade da lane de backlog, não uma lane nem um estado. Use [Intake Triage](.agents/skills/intake-triage/SKILL.md) com uma issue aberta em `lane:backlog` com `backlog:intake` como único estado. A skill identifica os itens, atribui os playbooks e preserva o contexto de origem. Uma só ideia segue na própria issue, que passa a `backlog:triaged`. Se houver várias, a skill cria uma issue vinculada por item, em `backlog:triaged`, e só fecha a mãe, também em `backlog:triaged`, depois de conferir as filhas e os vínculos. Se a divisão exigir esclarecimento, a mãe volta a `backlog:draft` para nova liberação.
