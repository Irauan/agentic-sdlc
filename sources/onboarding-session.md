# Onboarding session

The raw record of the conversation that produced the [foundation documents](../docs/foundation/README.md), kept as the use case for the future `onboard` skill ([Onboarding](../docs/foundation/onboarding.md)). It is material to analyze and generalize, not a script to replay: the skill will change parts of this process, and its evals will use smaller scenarios.

It stays in Portuguese, the language it happened in, as an exception to the language rule, because translating it would lose the source. Only the messages are kept; tool calls are left out. The start of the conversation was compacted, so it appears only as the summary that opens the record.

### Engineer

[Continuing from a previous session]

The summary below was written by Claude, not by the user. If no summary could be made, a copy of messages from the previous session is there instead.

## Palavras do usuário (mais recente primeiro)

Na mesma mensagem, depois da primeira parte:

- "Não, acho que a gente não precisa contaminar com tudo que já existe. Eu acho que a gente pode fazer como se fosse uma folha em branco. Depois eu vejo como que vai ficar tudo que já existe e faço uma revisão disso."
  - Esse "Não" respondeu a "Faz sentido para você?", feita na primeira parte da mensagem. O usuário recusou a ideia de partir do que já existe e pediu uma folha em branco.
- "A minha ideia agora é mais falar sobre entender o projeto, organizar minhas ideias, definir o processo, para aí a gente começar a acertar as coisas."
- Primeira parte da mensagem: "Talvez mais importante agora seja entender o que esse projeto vai fazer poder tomar algumas decisões que deveriam ter sido tomadas no início de como cada coisa deve ser escrita e depois dar uma revisão de como que as coisas estão."
  - Essa frase fala em revisar depois de entender o projeto. A frase mais nova, citada acima, diz a mesma coisa de outro jeito. Não há conflito a resolver aqui; os dois trechos estão citados como foram escritos.
- Primeira parte da mensagem: "Queria trocar uma ideia melhor ali na parte de eval e também na parte de roadmap." Foi o assunto que o usuário queria abrir primeiro. Depois disse que o propósito vem antes.
- Primeira parte da mensagem: "não necessariamente rever, mas acertar para que as coisas continuem funcionando a partir de agora de um jeito bem padronizadinho". Esse trecho também parece antecipar a revisão, mas a mensagem mais nova a coloca depois.

Não houve nenhuma instrução explícita do tipo "não faça X" além da recusa de contaminar com o que já existe.

## Tarefa

Ajudar o usuário a organizar o projeto de instruções/skills para agentes do zero, definindo propósito, princípios, padrão das instruções, eval e roadmap, antes de revisar o que já existe no repositório. O resultado esperado é um documento curto no repositório. Quem pediu foi o próprio usuário, na primeira mensagem.

## O que foi feito

- O assistente concordou em começar do zero e propôs esta ordem, em que cada passo depende do anterior:
  1. Propósito: para quem é, que problema resolve, o que não faz.
  2. Princípios: regras que desempatam decisões, como quando o agente decide sozinho e quando pergunta.
  3. Padrão das instruções: formato de uma skill, o que entra, o que fica de fora, tamanho.
  4. Eval: como medir se uma mudança melhorou o resultado.
  5. Roadmap: o que vem primeiro e o critério de entrada.
  6. Revisão do que existe.
- O assistente fez três perguntas de propósito: (a) para quem é; (b) que dor motivou o projeto; (c) como seria um dia de uso ideal, o que o usuário faz e o que o agente faz sozinho.
- O assistente disse que não olhou o repositório e que conhece o projeto apenas por "notas de sessões anteriores". Isso não foi verificado.

## Estado atual

Aguardando as respostas do usuário às três perguntas de propósito. Nenhum passo foi aprovado ainda. A ordem proposta é do assistente e não foi confirmada pelo usuário.

## Trabalho pendente

- Respostas às três perguntas de propósito.
- Resumo do propósito para o usuário corrigir e aprovar.
- Princípios, padrão das instruções, eval, roadmap e, por último, revisão do que existe.
- Documento final curto no repositório.
- Verificar as "notas de sessões anteriores" antes de usá-las como base.

### Agent

Ainda faltam suas respostas às três perguntas sobre o propósito, então paro aqui antes de seguir. Seguem de novo:

1. **Para quem é?** Só para você, para um time ou para qualquer pessoa que instale o plugin?
2. **Que problema motivou o projeto?** Pense em uma situação concreta em que um agente trabalhou mal e você pensou "isso precisa de um processo".
3. **Como seria um dia ideal de uso?** O que você faz, e o que o agente faz sozinho sem te perguntar?

Pode responder do seu jeito, com frases soltas mesmo. Com isso eu monto um resumo curto do propósito para você corrigir. Depois seguimos para os princípios, o padrão das instruções, o eval e o roadmap, e só no fim revisamos o que já existe.

A ordem desses passos foi uma proposta minha. Se quiser mudar algo, é só falar.

### Engineer

Só para mim e meus projetos e qualquer pessoa que quiser instalar o plugin!

Eu estou fazendo vários desenvolvimentos à parte, e em todos eles eu tenho que criar o processo de novo, definir como que vai ser as specs, como que eu vou planejar, como que vai ser a construção. Então eu comecei esse projeto como uma forma de já ter esse processo definido para qualquer outra iniciativa que eu fizer. Então eu estou concentrando ali como se esse plugin fosse o meu dev kit, que ele vai ter todo o meu conhecimento ali, como que eu faço a parte de arquitetura, que é a primeira coisa que eu tenho que fazer, como que é o meu processo de desenvolvimento, que é baseado em agentes e tudo mais, como se fosse minha software factory, e também está servindo como um teste e estudo ali para essa parte de e como que eu posso fazer toda essa construção. Num dia ideal eu penso assim que eu devo conseguir colocar tarefas no board, ou conversar com o agente, ele vai colocar tarefas dentro ali do GitHub, já fazendo a especificação, já fazendo o planejamento, com um nível mínimo de interferência minha, que ele já vai poder depois fazer a construção também de todo o projeto. A parte mais importante que eu já caí do problema durante os desenvolvimentos atuais foi de começar a criar skills, começar a criar as coisas e não testar antes. Então, um processo que eu gostaria de ter nesse repositório é como se fosse um TDD para a parte de skills. Então, eu vou falar o que eu penso, como que tem que funcionar, a gente vai criar os casos primeiro, vai fazer um teste sem a skill, depois vai começar a adicionar as skills até que os casos passem, né? Para garantir que eu tenha ali as skills com a menor quantidade possível de instruções e tudo mais, bem chutinho, sem complicar muito.

### Agent

Entendi. Segue o resumo do propósito para você corrigir:

---

**Propósito**

Um plugin que serve como meu kit de desenvolvimento: uma fábrica de software baseada em agentes. Ele reúne o meu jeito de fazer arquitetura, especificação, planejamento e construção, para eu não ter que reinventar o processo a cada projeto novo.

**Para quem:** primeiro eu e os meus projetos. Qualquer pessoa pode instalar, mas o plugin carrega as minhas opiniões, não um padrão genérico.

**Dia ideal:** eu coloco uma tarefa no board ou converso com o agente. Ele cria as issues no GitHub já com spec e plano e depois constrói. Eu interfiro o mínimo possível.

**Também é um laboratório:** um lugar para estudar como construir esse tipo de processo com agentes.

**Regra central, aprendida na prática:** nenhuma skill nasce sem teste. O fluxo é TDD para skills: primeiro escrever os casos, depois rodar sem a skill e ver falhar, e então adicionar o mínimo de instrução até os casos passarem.

---

Antes de passar para os princípios, há três pontos em que uma resposta sua muda o rumo:

1. **"Para mim" ou "para qualquer um"?** Quando os dois entrarem em conflito, por exemplo um padrão que funciona para você mas confunde quem instala, qual vence? Minha sugestão: você vence, e o README deixa claro que o plugin é opinativo.

2. **"Interferência mínima" precisa de limite.** Em que momentos você quer ser chamado de qualquer jeito? Alguns candidatos:
   - aprovar a spec antes do plano;
   - aprovar o plano antes de construir;
   - só no PR final.

   Isso vai virar o princípio mais importante: quando o agente decide sozinho e quando pergunta.

3. **Arquitetura é a primeira etapa.** O fluxo seria **arquitetura → spec → plano → construção**? A arquitetura acontece uma vez por projeto, e os outros três passos se repetem a cada tarefa?

A regra do TDD para skills já me parece o princípio número um, e é ela que vai definir o eval mais adiante. Ou seja, eval deixa de ser uma etapa separada e passa a ser o jeito de criar qualquer skill.

### Engineer

Na regra central, o que você aprendeu não é necessariamente fazer Na regra central, não é necessariamente tdd, mas o fluxo de eval, a ideia é criar os eval cases, testar como o modelo faz sem instruções, e depois adicionar instruções até o ponto que o resultado fique melhor! Não acho que devamos fazer uma única execução como no tdd já que o modelo não é determinístico.

1. A minha ideia sobre os processos é que eles sejam opinativos, mas também seja baseado nas melhores práticas de mercado. Então eu estou aberto a fazer as coisas diferente quando estou indo contra uma melhor prática.
2. Como isso tem sido feito por outras pessoas? Quais as melhores práticas? Sempre pensei em situações que são difíceis de reverter ou decisões de produto. Ao menos são as recomendações que vejo muito na internet.
3. Não necessariamente, atualmente eu vejo que meu processo é muito manual, então as coisas devem acontecer mais automaticamente. A arquitetura pode mudar de projeto para projeto, então eu imagino o plugin como contendo direções para montar a arquitetura. Ou contendo formas de que as coisas acontecem como se fosse um novo engenheiro chegando no projeto, para projetos novos ele vai entender o projeto, definir tudo que precisa para iniciar, criar issues ou milestones para guiar todo o desenvolvimento 

Eu fiz sentido?

### Agent

Sim, fez sentido. A sua correção sobre o eval está certa. Abaixo vai cada ponto, com uma proposta para você aprovar no final.

**Regra central, corrigida**

O processo não é TDD, é eval comparativo. Funciona assim:
1. Escrever os casos de eval.
2. Rodar o modelo **sem instruções**, várias vezes, para ter uma linha de base.
3. Adicionar instruções e rodar de novo, também várias vezes.
4. Só manter a instrução se ela melhorar o resultado de forma consistente em relação à linha de base. Se não melhorar, ela sai.

Como o modelo não é determinístico, comparamos taxas, por exemplo "passou em 8 de 10 contra 3 de 10", e não um resultado único. Isso também dá um critério para cortar texto: cada instrução precisa justificar o espaço que ocupa.

**1. Opinativo, mas ancorado no mercado**

Fica assim como princípio: o plugin segue as melhores práticas de mercado por padrão. Quando decidir ir contra uma delas, isso fica escrito, com o motivo.

**2. Quando o agente deve parar e perguntar**

Respondi com o que eu já sei, sem pesquisar agora. As referências mais citadas convergem:

- **OpenAI, "A practical guide to building agents":** aponta dois gatilhos para chamar o humano. O primeiro é ultrapassar um limite de falhas, ou seja, o agente tentou N vezes e não conseguiu. O segundo é uma ação de alto risco: irreversível, sensível ou cara.
- **Anthropic, "Building effective agents":** recomenda checkpoints humanos em pontos definidos, condições de parada claras e parar quando o agente fica bloqueado.
- **Prática comum em agentes de código:** o Claude Code, por exemplo, separa níveis de permissão. Ler e editar localmente é livre. Fazer push, deletar, gastar dinheiro ou publicar algo para fora pede confirmação.

Isso dá quatro gatilhos. Três coincidem com o que você já pensava:

| Gatilho | Exemplo |
|---|---|
| Difícil de reverter | merge na main, deletar recurso, migration destrutiva |
| Decisão de produto | escopo, UX, o que entra e o que fica fora |
| Ambiguidade real | a spec permite duas leituras com resultados diferentes |
| Travou | falhou N vezes no mesmo ponto |

Fora desses casos, o agente decide sozinho e registra a decisão, por exemplo na issue ou no PR, para você revisar depois sem ter sido interrompido. Se quiser, posso confirmar essas fontes com uma pesquisa antes de fecharmos.

**3. O plugin como um engenheiro novo chegando**

Gostei dessa imagem. Ela resolve a questão da arquitetura: o plugin não traz uma arquitetura pronta. Ele traz o **jeito de chegar a uma**. Ficariam dois modos:

- **Projeto novo:** entender o objetivo, decidir a arquitetura com base nas direções do plugin, montar a base e criar milestones e issues que guiem o desenvolvimento.
- **Projeto existente:** ler o código e a documentação, entender as convenções que já existem e seguir a partir delas.

Em seguida, cada issue segue spec → plano → construção, com o mínimo de intervenção sua. Você só é chamado nos quatro gatilhos acima.

---

Se você aprovar, os princípios ficam assim:

1. **Nenhuma instrução sem eval.** Ela só entra se melhorar o resultado contra a linha de base, medido em várias execuções.
2. **Mínimo de instrução.** Na dúvida, menos texto.
3. **Opinativo, ancorado no mercado.** Desvios de uma melhor prática ficam documentados com o motivo.
4. **Autonomia por padrão.** O agente para apenas nos quatro gatilhos e registra o resto.
5. **Engenheiro novo.** O plugin ensina como descobrir e decidir, não impõe uma estrutura fixa.

Quer mudar, cortar ou acrescentar algum princípio? Com eles fechados, o próximo passo é o padrão das instruções: como uma skill é escrita, o que entra e o que fica de fora.

### Engineer

Para projetos existentes eu não partiria direto para ler o código, acho que deve ser questionado e se escolhido não ler podemos depois ter uma parte de identificar os débitos técnicos.

### Agent

Faz sentido. É o mesmo caminho que você escolheu para este repositório: primeiro definir como as coisas devem ser e só depois olhar o que já existe.

Com isso, o modo **projeto existente** começa com uma pergunta:

- **Ler o código primeiro:** o agente entende as convenções atuais e segue a partir delas.
- **Partir do zero:** o agente define o processo e os padrões como se o projeto fosse novo. Depois entra uma etapa de **identificar débitos técnicos**, que compara o código atual com o padrão definido e transforma as diferenças em issues.

Uma dúvida para confirmar: se você escolher partir do zero, o agente pode consultar o código para entender o projeto, como o domínio e o que o sistema faz, ou nem isso? Pela sua resposta, entendi que pode consultar, mas sem herdar o jeito como o código está escrito.

O princípio 5 fica assim:

> **Engenheiro novo.** O plugin ensina como descobrir e decidir, não impõe uma estrutura fixa. Em projeto existente, pergunta se parte do código atual ou do zero. Se partir do zero, os débitos técnicos são identificados depois, em uma etapa própria.

Se os cinco princípios estiverem aprovados, vamos para o **padrão das instruções**. Tenho três perguntas para começar:

1. **Unidade:** tudo vira skill, ou também há comandos (`/spec`, `/plan`) e agentes separados? Minha sugestão: skill por padrão, comando só quando você quiser disparar a ação manualmente.
2. **Tamanho:** quer um limite de linhas por skill? Ele força o mínimo de instrução, e o eval decide se falta alguma coisa.
3. **Idioma:** skills e documentação em português ou em inglês? Em inglês, o plugin serve melhor para "qualquer pessoa que instalar".

### Engineer

Eu não deixaria o modelo consultar o código para evitar qualquer tipo de bias no modelo. Passaria para uma conversa com o usuário. O máximo seria um subagente para extrair somente o que o projeto faz sem entrar em detalhes de implementação.

### Agent

Boa ideia. Assim o contexto do agente principal fica limpo. O subagente funciona como uma barreira: ele lê o código e devolve só o "o quê", nunca o "como".

O princípio 5 fica assim:

> **Engenheiro novo.** O plugin ensina como descobrir e decidir, não impõe uma estrutura fixa. Em projeto existente, pergunta se parte do código atual ou do zero. Se partir do zero, o agente principal não lê o código: entende o projeto conversando com o usuário e, no máximo, usa um subagente que extrai só o que o projeto faz, sem detalhes de implementação. Os débitos técnicos são identificados depois, em uma etapa própria.

Uma observação para o eval: essa regra pode ser testada. Um caso de eval seria verificar se o resumo do subagente vaza detalhes de implementação, como nomes de bibliotecas, estrutura de pastas ou padrões de código.

Se os cinco princípios estiverem fechados, voltamos ao **padrão das instruções**:

1. **Unidade:** tudo vira skill, ou também há comandos (`/spec`, `/plan`) e agentes separados? Minha sugestão: skill por padrão, comando só quando você quiser disparar a ação manualmente.
2. **Tamanho:** quer um limite de linhas por skill?
3. **Idioma:** português ou inglês?

### Engineer

Na questão da unidade de trabalho, eu começaria com skills, como você sugeriu, até porque eu não quero ter muita intervenção humana. O humano deveria entrar só nos momentos que realmente precisa. Eu não vejo muito uma coisa com o tamanho de linhas, eu vejo como a ideia de realmente construir o mínimo que resolve. Não vejo como uma boa coisa falar assim, tem que ter 3 linhas ou 4 linhas no máximo, porque isso obrigaria o modelo a comprimir a informação e com isso pode ser que percamos detalhe que é importante. Então eu nunca vejo com bons olhos essa parte de um cap desse tamanho assim por linhas ou coisa. Lógico, obviamente, que também não pode ser muito extenso a ponto de passar e ocupar tipo um livro inteiro. O idioma seria sempre em inglês, tanto das skills quanto de qualquer documentação. Na questão das skills, eu penso que teríamos uma skill de spec, uma de plain, tudo mais. Um problema que eu já enfrentei é a questão de ter o plano sendo realizado por uma skill e na hora do build loop, na hora de fazer o loop de build, o modelo ainda assim faz o próprio plano dele. Então seria coisas que a gente deveria ter que olhar de talvez como impedir isso. Uma coisa que a gente não abordou é que a gente precisa também de uma forma de fazer a verificação, e essa verificação tem que ser clara como que ela será executada e feita.

### Agent

Anotei as decisões:

- **Unidade:** skills. O humano entra só nos quatro gatilhos.
- **Tamanho:** sem limite de linhas. A regra é o mínimo que resolve, decidido pelo eval: cortar o que não muda o resultado e manter o detalhe que muda. O limite superior é o bom senso.
- **Idioma:** inglês em tudo, nas skills e na documentação.

Sobre os dois pontos novos:

**O build ignora o plano e faz o próprio**

Vejo três causas prováveis, e cada uma pede um remédio diferente:

1. **O plano não está no contexto.** Ele ficou na issue, e o build não carrega o plano antes de começar. O remédio é a skill de build ler o plano primeiro, como passo obrigatório.
2. **O plano é vago.** O modelo preenche as lacunas planejando de novo. O remédio é o plano ser uma lista de passos concretos, que o build segue e marca um a um.
3. **O comportamento padrão do modelo vence.** O agente tende a montar a própria lista de tarefas. O remédio é a skill de build dizer: "o plano é o contrato; não replaneje; se o plano estiver errado, pare e corrija o plano em vez de desviar".

Pelo nosso próprio princípio, não precisamos adivinhar qual é a causa. Isso vira um **caso de eval**: dado um plano, medir quanto a execução desvia dele, primeiro sem instrução e depois com cada remédio.

**Verificação**

Proponho que ela fique distribuída pelo fluxo, cada etapa com um papel claro:

- **Spec:** define *o que* precisa ser verdade, com critérios de aceite verificáveis. "Funciona bem" não serve. "Retorna 404 para id inexistente" serve.
- **Plano:** define *como* verificar cada critério: um teste automatizado, um comando, um passo manual descrito.
- **Verify:** uma etapa própria que executa as verificações do plano e anexa a evidência ao PR, como a saída do teste, um log ou uma captura de tela.

Mais uma sugestão: **quem verifica não é quem construiu**. Um subagente separado faz a verificação. É o mesmo raciocínio do bias que você levantou: o agente que construiu tende a aprovar o próprio trabalho.

O fluxo de cada issue fica: **spec → plan → build → verify**, com o humano entrando só nos gatilhos.

Duas perguntas antes de passar ao eval:

1. Quando a verificação falha, o agente volta ao build sozinho até N tentativas e, depois disso, chama você pelo gatilho "travou"?
2. A verificação separada por subagente faz sentido para você, ou prefere o próprio agente de build verificando?

### Engineer

Então, eu faria o agente voltar até 5 ou 10 vezes. Acho que um limite máximo de 10 vezes estaria bom na fase de build. Mas isso nós temos que entender também que partes dessas skills seriam reutilizáveis para outros projetos, não somente dentro desse repositório. Que eu quero dizer, /spec, /plan, verify, build, seriam tudo coisas que a gente poderia usar para construir outros softwares, outros projetos. Então, toda a parte de eval que nós temos que rodar, ela deve rodar como uma forma de construir essas coisas, essas skills. E além do limite de 10 vezes, eu vejo que existe a parte do loop, né, que seria ali dentro do build. O que o build tem que fazer? Na hora de fazer o build, eu tenho que ter o plano. Do plano, eu tenho que ter um agente que cria os testes, para que esses testes sejam criados somente baseado no que o plano está falando e não no jeito que vai ser desenvolvido. Depois eu tenho o desenvolvimento sendo realizado e no final do desenvolvimento eu tenho a parte de review, né, que eu vou fazer ali, que é a parte de verificação, que é garantir o que foi desenvolvido realmente bate com aquilo que foi pedido, né? Eu concordo com a ideia da parte de verificação ser um agente diferente do que vai fazer o build, da mesma forma que eu penso que o teste também deveria ser dessa mesma forma. Existe ainda uma dúvida da minha parte do tamanho das tarefas. Eu penso que quanto menor o contexto, mais rápido seria concluído a parte de build e tudo mais, e seria mais fácil de verificar também. Porém, issues e tudo mais, quando a gente pensa em produtos, não são no nível de tarefa. Então, eu não queria deixar que que histórias ou requisitos muito grandes chegassem para a parte de build ou até mesmo de plano. O plano já deveria ser numa parte menor. Os testes eu faria como se eles tivessem que ser bloqueados, né, locados, para que caso o build mexa nos testes nós falharíamos. Depois de fazer a parte de teste, build, verificação, eu passaria para a parte de abrir o PR e fazer o code review do PR. E ainda teríamos uma parte de fazer o ship, que é a entrega do que foi desenvolvido em produção, seja podendo envolver um git release, um git actions e qualquer que seja a tecnologia que nós adotarmos. Porém, isso seria toda a pipe de desenvolvimento, né?

### Agent

Fez sentido. Com isso o pipeline completo aparece. Organizei abaixo o que você descreveu, com alguns pontos para fechar.

**Dois níveis neste repositório**

1. **O produto:** as skills reutilizáveis (`spec`, `plan`, `build`, `verify`...) que você instala em qualquer projeto.
2. **A fábrica das skills:** os evals ficam aqui e são o jeito de construir e melhorar essas skills. Eles não vão junto para os outros projetos.

**O pipeline de desenvolvimento**

```
Requisito / história (nível de produto)
  → spec        critérios de aceite verificáveis
  → breakdown   quebra em tarefas pequenas
  → plan        por tarefa, com o "como verificar"
  → build loop  (máx. 10 voltas)
      1. test agent    escreve os testes só a partir do plano
      2. testes travados
      3. build agent   implementa até os testes passarem
      4. verify agent  confere se o que foi feito bate com o pedido
  → PR + code review
  → ship        release, GitHub Actions ou o que o projeto adotar
```

Os três agentes do loop são separados, cada um com o próprio contexto. Quem testa não sabe como vai ser implementado, e quem verifica não foi quem construiu.

**Tamanho das tarefas**

Sua intuição bate com o que se vê na prática: tarefas pequenas dão contexto menor, build mais rápido e verificação mais fácil. A minha proposta é criar uma etapa explícita de **breakdown** entre a spec e o plano. A história continua no nível de produto, e só tarefas pequenas chegam ao plano. Um critério de "pequena o suficiente" poderia ser:

- cabe em um PR revisável;
- pode ser verificada sozinha;
- tem poucos critérios de aceite.

**Travar os testes**

O ideal são duas camadas:
- **Durante o build:** um hook do Claude Code bloqueia edição nos arquivos de teste. O agente nem consegue alterá-los.
- **No PR:** uma verificação de CI compara os testes com a versão que o test agent entregou. Se algo mudou, falha.

Isso levanta uma pergunta: **e se o teste estiver errado?** O build não pode mexer nele. Proponho que, nesse caso, o build pare e devolva a tarefa ao test agent com a justificativa. Se o impasse continuar, entra o gatilho "travou" e você é chamado.

**Verify e code review são coisas diferentes**

- **Verify:** confere se o que foi feito é o que foi pedido. Compara com a spec e o plano.
- **Code review:** confere se foi bem feito. Olha a qualidade, a segurança e a manutenção do código.

Faz sentido manter as duas etapas?

**Perguntas para fechar o pipeline**

1. O breakdown é uma skill própria ou o fim da spec?
2. As 10 voltas contam o loop inteiro (test → build → verify) ou só build → verify? Eu sugiro o loop inteiro, para um teste errado também consumir tentativas.
3. No ship você aparece por padrão, já que publicar em produção é difícil de reverter? Ou isso depende do projeto?

Depois disso faltam o **formato do eval** (como escrever um caso, quantas execuções, como medir) e o **roadmap**. Se preferir, já começo um rascunho do documento com o que está decidido, para você revisar enquanto seguimos.

### Engineer

a respeito, se o teste estiver errado, o build, a solução que você deu do build voltar para o teste com o que estava errado e tudo mais faz sentido. E da parte de Verify Code Review, para mim faz sentido também manter as duas etapas. O detalhe, talvez não necessariamente manteríamos o Code Review e o Verify como se fosse uma coisa junta dentro do loop de build, mas o Code Review talvez como uma coisa depois que já abrimos o PR. O Verify eu ainda tenho uma questão que ele não pode ser somente executar testes, na verdade os testes têm que ser executados pelo build, para que assim a gente desenvolva somente o necessário também para cumprir os testes. E na parte do Verify eu gostaria que não fosse simplesmente o modelo ler o código e tentar inferir tipo comparando com a spec para ver se foi certo ou não. Não sei se isso tem como se fala? Se isso cercaria muitos erros, né? Acredito que na parte do Verify talvez ter 1 ou 2, no máximo 3 testes de ponta a ponta que poderiam fazer a verificação do comportamento. O que eu estou tentando dizer é que o Verify ele tem que garantir que o comportamento está correto. E para mim nada melhor do que executar um teste que faça isso. Então talvez um teste de ponta a ponta para essa situação. Mas bem limitado para que também não tome muito tempo. Não quero nenhum teste demorando mais que 20, 30 minutos, porque imagina na hora que começa a ter muitas tarefas ou a ter muitos subagentes. Se eu tiver ali muitas verificações, eu posso ter um PR ou uma tarefa que vai demorar horas para ser validada. Ainda mais se a gente pensar, por exemplo, que se a gente colocar uma regra que tem que executar toda a suíte. Isso traria ali todo esse peso da suíte inteira, de rodar todos os testes, todos os E2Es, que faria com que demorasse muito para entregar uma única tarefa, que é uma coisa que deveria ser uma coisa pequena e rápida de entregar. Eu acho que eu iniciaria o breakdown como parte da spec. Se a gente estivesse falando de um graph engineering e tivéssemos alguém gerenciando toda a orquestração ali a execução do plugin, né, de controlar as fases e tudo mais, ele já poderia ser uma fase que ela executa automaticamente após a conclusão da spec. Okay. Então, no caso onde a gente só tem as skills, ele já teria que ser parte ali da skill. Ele pode nascer como a gente já pode nascer todas as coisas como se fossem nós, para que possamos ter essa parte de Graph Engineering posteriormente. Porém, acredito que agora a versão mais simples seja melhor. Eu acho que as 10 voltas elas deveriam contar o loop inteiro, então test, build, verify. Porém, se a gente agarrar, por exemplo, build, verify, ficar ali 10 vezes, já contou. Se fez 5 build, verify, voltou para o teste mais 5 vezes, já deu 10, é o total que eu estou querendo dizer, né? Então a gente volta 10 vezes, não importa para qual estágio, enquanto estiver no loop. E dando as 10 vezes, nós levantamos a mão para poder pedir ajuda. Eu deixaria a parte do chip ser manual como uma escolha, como se fosse uma configuração de ambiente, porque pode ter casos e projetos que o delivery para produção pode ser feito assim que completa, e até mesmo se eu já provei que está tudo certo, já passou em todos os testes e tudo mais, não existe motivo para não publicar em produção. Então, é preferível que, por default, por exemplo, eu deixaria como se fosse uma coisa automática, mas com a opção de poder desabilitar.

### Agent

Entendido. As decisões ficaram assim, com dois pontos ainda abertos.

**Verify testa o comportamento, não lê o código**

Concordo. Se o modelo ler o código e comparar com a spec, a verificação vira uma opinião, e ele tende a ver o que espera ver. Executar o sistema dá um resultado concreto. A proposta fica assim:

- O **build** roda os testes da tarefa. Ele implementa só o necessário para que passem.
- O **verify** roda de 1 a 3 testes de ponta a ponta, que exercitam o comportamento pedido. Ele trata o sistema como caixa-preta: não lê o código, só executa e observa.
- Esses testes E2E são escritos **a partir da spec**, antes do build e por um agente que não constrói. Também ficam travados, como os testes do build.
- **Orçamento de tempo:** a verificação de uma tarefa não passa de 20 a 30 minutos. Nada de rodar a suíte inteira por tarefa.

**Primeira pergunta aberta: regressão.** Se cada tarefa roda só os próprios testes, quem descobre que a tarefa nova quebrou algo antigo? Minha sugestão é a suíte completa rodar no CI do PR, fora do loop. O loop continua rápido, e a regressão aparece no PR, junto com o code review. Faz sentido?

**Code review:** fica depois que o PR é aberto, fora do loop.

**Breakdown:** começa dentro da skill de spec. Isso puxa um princípio novo, que vale anotar:

> **Skills como nós.** Cada skill tem entrada e saída explícitas, por exemplo spec → lista de tarefas → plano por tarefa. Hoje são encadeadas à mão ou por instrução. Amanhã, um orquestrador pode ligá-las como um grafo, sem precisar reescrevê-las.

**Loop:** são 10 voltas no total, contando qualquer retorno dentro do loop (test, build, verify). Quando acabarem, o agente pede ajuda.

**Ship:** é automático por padrão e pode ser desligado por configuração do projeto.

**Segunda pergunta aberta: conflito com o princípio 4.** O ship automático publica em produção, que é justamente uma ação difícil de reverter, um dos gatilhos para parar e perguntar. Proponho resolver assim: o gatilho vale quando não há prova. Se o loop terminou, os E2E passaram e o CI do PR passou, o próprio pipeline é a aprovação. Podemos escrever isso como exceção explícita no princípio 4?

---

Falta o **eval**, o **roadmap** e, por último, a revisão do que existe. Sugiro escrever agora o rascunho do documento, em inglês, com tudo o que já foi decidido. Você revisa no repositório enquanto discutimos o eval, e assim nada do que conversamos se perde.

Posso escrever o rascunho e fazer o commit na branch `main-4h1677`?

### Engineer

Eu diria que a parte de verificação não pode passar de 5 minutos. Quanto mais rápido, melhor. A regressão rodar no CI do PR faz sentido, porém isso consome créditos do GitHub e pode gerar custos. É preferível que façamos esse teste de alguma outra forma, como se, por exemplo, tivéssemos um action local para poder fazer isso. O que eu quero dizer é que talvez possamos ter scripts que façam isso, mas que rodem local e não necessitem do modelo ali para fazer o babysit. Apesar que se a gente tivesse também no PR, a gente teria ali o modelo escutando o PR até que o evento de que os testes completaram chegassem. Porém, da mesma forma também, eu gostaria que o PR fosse rápido. Então, ter PRs que demoram muito tempo para serem executados é, de certa forma, inconveniente. Então, a regressão ela deve rodar em cima daquilo que mudou ou que foi afetado. Então, provavelmente precisaríamos ter ali um grafo de dependências para entender tudo que é afetado por aquela parte que está sendo alterada, para que a gente rode os testes daquela parte, daquele grafo. A sua definição para a segunda pergunta é exatamente uma coisa que eu concordo. Pensa exatamente isso. Se já foi provado que está funcionando e o comportamento está correto, significa que pode ser aprovado.

### Agent

Anotado: o verify leva **no máximo 5 minutos**, e quanto mais rápido, melhor.

A exceção ao princípio 4 também ficou registrada: se o comportamento foi provado, a aprovação está dada, e o ship automático pode seguir.

**Regressão: só o que foi afetado, rodando localmente**

Concordo com as duas partes. O nome usado no mercado é *test impact analysis*: a partir do grafo de dependências, rodar só os testes do que mudou ou foi afetado. Várias ferramentas já fazem isso, e a escolha depende da stack:

- **JS/TS:** `nx affected`, Turborepo, `jest --findRelatedTests`
- **Python:** `pytest-testmon`
- **Go:** testes por pacote afetado
- **Monorepos grandes:** Bazel

Isso tem uma consequência para o plugin. Como a stack varia, ele não traz uma ferramenta fixa. Ele traz a **direção**: na fase de arquitetura, montar um script local determinístico que descobre os testes afetados e os executa. O pipeline chama esse script e lê o resultado. Ninguém fica de babá, nem o modelo nem o CI. O CI do PR passa a ser opcional e leve.

O fluxo ficaria: **build loop → regressão afetada (script local) → PR → code review → ship**.

**Um risco para decidir**

O grafo de dependências nunca é perfeito. Ele costuma não enxergar mudanças em configuração, esquema de banco, imports dinâmicos e contratos entre serviços. Algumas regressões vão escapar. As saídas comuns são:

1. **Suíte completa periódica:** por exemplo, uma vez por dia, local ou agendada, fora do caminho das tarefas.
2. **Suíte completa antes do ship:** mais seguro, porém mais lento justamente no momento de publicar.
3. **Aceitar o risco:** o que escapar vira bug e é corrigido depois.

Minha sugestão é a opção 1, porque mantém as tarefas rápidas e põe um limite em quanto tempo uma regressão pode ficar escondida. O que você prefere?

---

O pipeline está praticamente fechado. Faltam o **eval** e o **roadmap**.

Você não respondeu sobre o rascunho, então repito: posso escrever o documento em inglês com tudo o que já foi decidido e fazer o commit na branch `main-4h1677`, para você revisar enquanto discutimos o eval?

### Engineer

Para a questão do grafo, acho que pode ser a opção 1. Para a parte de regressão do script afetado, de testes afetados, me preocupa o fato de termos colocado que ele deveria gerar o script na fase de arquitetura. A minha preocupação é mais de não usarmos alguma coisa que já existe e tentarmos reinventar a roda. Acho que esse script ou essa solução para somente testar as coisas que foram afetadas deve fazer parte também das decisões de arquitetura.

### Agent

De acordo. Eu me expressei mal: a fase de arquitetura não deve escrever um script do zero. Ela **escolhe a ferramenta**, dando preferência ao que já existe para a stack, como `nx affected`, `pytest-testmon` ou Bazel. Se for preciso algum script, ele é só uma casca fina que chama essa ferramenta. Código próprio só entra quando nada existente atende, e essa decisão fica registrada com o motivo.

Isso reforça o princípio 3. Proponho deixar explícito:

> **Opinativo, ancorado no mercado.** O plugin segue as melhores práticas por padrão e prefere ferramentas existentes a soluções próprias. Desvios e código próprio ficam documentados com o motivo.

Fechado também: a suíte completa roda periodicamente, fora do caminho das tarefas.

---

**Eval**

Já decidimos que os evals moram neste repositório e servem para construir as skills, medindo contra uma linha de base em várias execuções. Faltam quatro definições:

1. **O que é um caso.** Proponho três partes: uma entrada (o pedido ou o contexto inicial), o resultado esperado e um critério de avaliação.

2. **Como avaliar.** Prefiro checagens determinísticas sempre que possível, por exemplo "criou a issue com critérios de aceite" ou "não alterou os arquivos de teste". Para o que é qualitativo, como "a spec está clara", usaríamos um modelo como juiz, com uma rubrica explícita. É a mesma lógica do verify: executar e checar vale mais do que opinar.

3. **Quantas execuções.** Algo como 5 a 10 por caso e por variante, com ou sem a instrução, comparando a taxa de sucesso.

4. **O que fica de fora.** Como isso gasta créditos de modelo, os evals rodam quando uma skill muda, não a cada commit.

Também vale lembrar que já existe ferramenta para isso: o `claude plugin eval` e a skill `skill-creator` fazem comparação com linha de base e análise de variância. Pelo princípio que acabamos de escrever, o primeiro passo é avaliar se eles servem antes de construir qualquer coisa nossa.

Concorda com essas quatro definições? Se quiser, investigo agora como o `claude plugin eval` funciona, para decidirmos com base no que ele oferece de fato.

### Engineer

Sim, investiga como o claude plugin eval funciona

### Agent

Investiguei o `claude plugin eval`. Ele cobre quase tudo o que definimos para o eval, então não precisamos construir uma ferramenta nossa. Consultei a documentação oficial (code.claude.com/docs/en/plugin-evals) e a ajuda da CLI instalada aqui (versão 2.1.348). Ainda não rodei nenhum eval de verdade.

**Como ele funciona**
- Os casos ficam em `evals/` dentro do plugin. Cada caso tem um `prompt.md` com a entrada e uma pasta `graders/` com as formas de avaliar.
- Cada execução começa do zero, em um workspace vazio. Carrega só o plugin testado e nenhum `CLAUDE.md` ou configuração pessoal, então o contexto fica limpo.
- Um arquivo `case.yaml` opcional prepara o estado inicial: um script que monta um repositório de exemplo ou pastas somente leitura.

**Como ele se compara às nossas quatro definições**

| O que definimos | O que ele oferece |
|---|---|
| Caso = entrada + resultado esperado + critério | Entrada no `prompt.md`; o resultado esperado e o critério ficam nos graders. |
| Checagem determinística sempre que possível | Regex na resposta, no histórico ou no conteúdo de arquivos; "usou ou não usou tal ferramenta"; ordem das ferramentas; arquivo existe ou não. |
| Modelo como juiz para o qualitativo | Grader `llm` com rubrica. O juiz vota três vezes e decide por maioria. Por padrão usa o Haiku. |
| Várias execuções contra a linha de base | Já é o padrão: roda com e sem o plugin, 3 vezes por padrão, configurável até 50, e mostra a diferença. |
| Controle de custo | `--max-cost-usd`, timeout e limite de turnos por caso. Uma suíte só com checagens determinísticas não gasta com juiz. |

**Lacunas que importam para nós**
1. **Conversas.** Cada caso é um prompt só. Skills que conversam com você, como a de spec, precisam simular a conversa reproduzindo uma transcrição gravada. Funciona, mas dá trabalho.
2. **"Não alterou os testes".** Não existe uma checagem direta. O jeito é afirmar que nenhuma chamada de `Edit` ou `Write` tocou o caminho dos testes. Isso deve funcionar, mas ainda não testei.
3. **Variância.** O relatório traz a nota de cada execução, mas não calcula desvio. Se precisarmos, dá para calcular a partir do JSON de saída.
4. **Sem graders em código.** Não dá para escrever uma checagem própria. Para testes E2E, o padrão sugerido é o agente rodar o comando e gravar o resultado em um arquivo, que depois é checado com regex.

**Skill-creator**
É uma alternativa com outro formato. Também compara com e sem a skill e mede taxa de acerto, tempo e tokens, mas os formatos dos dois não são compatíveis. Minha recomendação é ficar com o `claude plugin eval`: ele é oficial, testa o plugin inteiro (skills, hooks e agentes) e já roda em CI.

Se você concordar, o próximo passo é o roadmap. Proponho começar por um eval pequeno de uma skill só, para validar essas lacunas na prática.

Adotamos o `claude plugin eval` como ferramenta de eval?

### Engineer

Tem um detalhe também da questão dos modelos. Atualmente eu tenho usado praticamente o Opus para tudo. Porém seria bom termos uma parte de roteamento onde seguimos as instruções da própria Anthropic para quando devemos usar cada modelo. Assim poderíamos ter como se fosse uma seção que começa no Opus para poder fazer pensamento, desenho e coisas que exigem um poder maior de inferência e, por exemplo, outras camadas poderiam ser como se fossem subagentes ou subseções que abrem para executar as tarefas com modelos mais baratos. Não discutimos também, porém é importante usarmos ou fazermos uso do advisor, que é a skill de advisor, basicamente. Considerei usar ela com o Fable. Do contrário, teríamos que fazer como se fosse um agente que fica de olho no intento inicial da tarefa, responde dúvidas para os modelos que estão fazendo as execuções. Porém, eu acho que talvez o advisor seja melhor para esse caso.

### Agent

Ainda estou pesquisando como o Claude Code escolhe o modelo de cada subagente e se existe um advisor nativo nele. Te passo a resposta completa assim que essa parte chegar.

Do lado da API da Anthropic, o que já confirmei:

- **Advisor existe como ferramenta da API**, em beta. Um modelo executor mais barato faz a maior parte do trabalho e consulta um modelo mais forte para orientação. O advisor precisa ser pelo menos tão capaz quanto o executor. O Fable 5.2 pode ser advisor de executores como Sonnet 5.5, Haiku 5.5 e Opus 5.5.
- **A conselho é criptografado** quando o advisor é um modelo atual (Opus 5.5, Fable 5.2 e outros). O executor recebe e usa a orientação, mas nós não conseguimos ler o texto. Isso pesa para depurar e para avaliar com eval.
- **A orientação da Anthropic sobre roteamento é cautelosa.** Antes de montar uma cascata de modelos, ela recomenda medir uma alternativa mais simples: o modelo mais capaz com esforço (`effort`) menor. Muitas vezes ele empata com um modelo mais barato e fica mais simples de manter. Trocar de modelo é tratado como a mudança de maior risco, a ser decidida com eval.

Isso conversa com o nosso princípio 1: o roteamento de modelos também passaria pelo eval, em vez de ser decidido por intuição.

### Agent

Terminei a pesquisa. As duas ideias existem no Claude Code e cabem no pipeline. Há um ponto que muda o desenho do advisor, explicado abaixo.

**Roteamento de modelos**

- Cada subagente pode ter um modelo próprio, definido no campo `model` do agente: `opus`, `sonnet`, `haiku`, `fable` ou o ID completo. Se o campo ficar vazio, o subagente usa o modelo da sessão. Como isso fica no próprio arquivo do agente, o plugin pode definir.
- A recomendação da Anthropic, segundo a documentação:
  - **Opus:** ponto de partida para trabalho complexo e de vários passos.
  - **Sonnet:** tarefas mais leves e bem delimitadas.
  - **Haiku:** tarefas simples.
  - **Fable:** as tarefas mais difíceis e longas.
- Existe também o modo `opusplan`, que usa Opus para planejar e Sonnet para executar. É exatamente a sua ideia, já pronta, mas só para o modo de plano.
- A própria Anthropic pede cautela: antes de montar uma cascata de modelos, medir se o modelo mais forte com esforço menor resolve. Muitas vezes resolve e fica mais simples. Por isso o roteamento também passa pelo eval.

**Advisor**

- O modelo principal consulta um modelo mais forte nos pontos de decisão: antes de escolher uma abordagem, quando erra repetidamente e antes de dizer que terminou. É ele quem decide quando consultar.
- Liga com `/advisor fable` ou com `advisorModel` nas configurações. O advisor precisa ser igual ou mais forte que o modelo principal. Fable como advisor de Opus, Sonnet ou Haiku é permitido. O uso do Fable pode ser cobrado dos créditos de uso.
- Os subagentes herdam o advisor configurado.

**O ponto que muda o desenho**

1. **O plugin não consegue ligar o advisor sozinho.** Pela documentação, a configuração é do usuário. O plugin pode recomendar no README, mas não impor. A documentação não fala de plugins; isso é o que ela não mostra, não uma proibição confirmada.
2. **O advisor vê a conversa de quem o chama.** Dentro de um subagente, essa conversa não inclui o pedido original, só o que o subagente recebeu. Então o advisor não substitui sozinho o "agente que guarda a intenção inicial". A intenção precisa viajar nos artefatos, na spec e no plano. Isso reforça o princípio das skills como nós com entrada e saída explícitas. Com a spec na mão, o advisor passa a guardar a intenção certa.

**Proposta de princípio 6**

> **Modelo certo por etapa, medido.** Pensar e decidir (arquitetura, spec, breakdown, plano) ficam no modelo forte. Executar (testes, build, verify) fica em modelos mais baratos, com um advisor forte para os pontos de decisão. A intenção viaja nos artefatos, não na memória da conversa. Cada escolha de modelo é validada por eval contra a alternativa mais simples: o modelo forte com esforço menor.

Um mapa inicial, a confirmar com eval:

| Etapa | Modelo |
|---|---|
| arquitetura, spec, breakdown, plano | Opus |
| test agent, build agent | Sonnet, com advisor Fable ou Opus |
| verify (só roda E2E e lê o resultado) | Sonnet ou Haiku |
| code review | Opus |

Aprova o princípio 6, com roteamento de modelos decidido por eval?

### Engineer

Eu estava lembrando aqui que eu tinha algumas outras condições de parada que eu acho que eu já até trouxe de outros repositórios para dentro desse repositório. Você pode abrir um novo subagente só para procurar essas condições. Se eu não me engano, era alguma coisa do gênero: se falhar por 3 vezes seguidas, a gente para, levanta a mão, além do loop, né, de 10 vezes. Tinha mais uma ou duas condições extras que eram relativas também à execução, a como a execução está ocorrendo.

### Agent

Encontrei as condições. Estão em `scripts/build/stop.sh`, e conferi no código que elas existem como descrito. A regra não diz exatamente "3 falhas seguidas". São três regras de "três rodadas sem progresso", além do limite de 10:

**Condições do loop de build** (`scripts/build/stop.sh:24-35`, só valem enquanto há problemas em aberto)
1. **A correção piora:** a tentativa de corrigir criou problemas novos em três rodadas seguidas.
2. **O mesmo erro volta:** um problema continua lá depois de duas ou mais tentativas de correção, confirmado por quem o encontrou.
3. **Sem progresso:** o número de problemas abertos não diminuiu em três rodadas seguidas.
4. **Limite:** dez rodadas terminaram e o trabalho ainda não passa.

Quando o usuário manda continuar depois de uma parada, todas as contagens recomeçam do zero (`skills/build-loop/SKILL.md:91`).

**Outras duas, sobre a execução em si**
5. **Agente que some:** três agentes seguidos terminaram sem entregar relatório (`scripts/build/next.jq:101`).
6. **Sessão presa:** o hook de parada bloqueou a sessão cinco vezes pelo mesmo motivo. A sessão não consegue cumprir o que pedem, então para e mostra o problema ao usuário (`scripts/build-gate.sh:35-43`).

Também havia um conflito com a feature branch que persiste depois de dez rodadas (`next.jq:51-53`).

**Como encaixo isso no que decidimos**

As condições 1 a 3 e a 5 detalham o gatilho "travou" do princípio 4. Elas são melhores que um contador simples, porque param cedo quando o loop não está melhorando, em vez de gastar as dez voltas. O princípio 4 ficaria assim:

> O agente para e pede ajuda quando a ação é difícil de reverter, envolve decisão de produto, há ambiguidade real ou o trabalho travou. "Travou" é: (a) correções criando problemas novos três rodadas seguidas; (b) o mesmo problema persistindo depois de duas tentativas; (c) problemas abertos sem diminuir em três rodadas; (d) três agentes seguidos sem entregar resultado; (e) dez rodadas no total. Quando o usuário manda seguir, as contagens recomeçam.

A condição 6 é uma proteção do mecanismo, não do processo. Ela pertence a como o loop é implementado, não aos princípios.

Esse trecho veio do repositório atual, então é uma exceção à folha em branco. Como você pediu, trouxe só as regras, não o jeito como estão escritas.

Usamos essas condições como o gatilho "travou"?

### Engineer

O princípio 6 parece bom para mim, eu só gostaria de saber como ele estava antes dessa solicitação minha.

### Agent

Antes, não havia roteamento nenhum. Procurei no repositório inteiro e a palavra "model" não aparece em nenhum arquivo: nenhuma skill ou agente escolhe modelo, e nada configura o advisor ou o esforço.

O único agente do plugin é o `agents/build-node.md`, que faz os papéis de test, build, verify e review dentro do loop. O cabeçalho dele não tem o campo `model`:

```
name: build-node
description: One node of a build loop, such as test, build, verify, or review. ...
tools: Bash, Read, Write, Edit, Glob, Grep
```

Quando esse campo falta, o subagente usa o modelo da sessão que o chamou. Como você usa Opus para tudo, todas as etapas do loop rodavam em Opus, inclusive as que só executam testes e leem o resultado.

Isso também mostra uma diferença de desenho. Hoje é um agente só fazendo quatro papéis, então não daria para escolher um modelo por papel. Com o princípio 6, test, build, verify e review passam a ser agentes separados, cada um com o próprio modelo. Isso combina com o que você já tinha pedido: quem testa e quem verifica não é quem constrói.

Se a pergunta era sobre o texto do princípio 6: ele não mudou depois do seu pedido sobre as condições de parada. O que mudou foi a proposta para o princípio 4.

### Engineer

O princípio número 6 não era a respeito dos testes ali, da questão de travou. O que eu estava me referindo era a respeito dele, que foi a última mensagem que você me enviou.

### Agent

Entendi. Você estava falando do princípio sobre o gatilho "travou", que é o **princípio 4**, não o 6. O princípio 6 é o do roteamento de modelos e continua como estava.

Segue o princípio 4 antes e depois da sua pergunta sobre as condições de parada:

**Antes**

> **4. Autonomia por padrão.** O agente para apenas nos quatro gatilhos e registra o resto.

Os quatro gatilhos eram:

| Gatilho | Exemplo |
|---|---|
| Difícil de reverter | merge na main, deletar recurso, migration destrutiva |
| Decisão de produto | escopo, UX, o que entra e o que fica fora |
| Ambiguidade real | a spec permite duas leituras com resultados diferentes |
| Travou | falhou N vezes no mesmo ponto |

Ao longo da conversa, o "travou" ganhou duas definições: no máximo **10 voltas no total** dentro do loop (test, build, verify), e então pedir ajuda. O princípio também ganhou uma exceção: o **ship automático** é permitido quando o comportamento foi provado.

**Depois** (proposta, ainda não aprovada)

> O agente para e pede ajuda quando a ação é difícil de reverter, envolve decisão de produto, há ambiguidade real ou o trabalho travou. "Travou" é: (a) correções criando problemas novos três rodadas seguidas; (b) o mesmo problema persistindo depois de duas tentativas; (c) problemas abertos sem diminuir em três rodadas; (d) três agentes seguidos sem entregar resultado; (e) dez rodadas no total. Quando o usuário manda seguir, as contagens recomeçam.

O que muda é só a definição de "travou". Antes era um contador ("N vezes", depois "10 voltas"). Agora é o contador mais quatro sinais de que o loop parou de melhorar, que fazem o agente parar antes das dez voltas. Os outros três gatilhos e a exceção do ship continuam iguais.

### Engineer

Ok, o princípio 4 está aprovado. Adicionamos aquelas outras condições e ficou perfeito.

### Agent

Fechado: os princípios 4 e 6 estão aprovados.

**O que já está decidido**
- **Propósito:** um kit de desenvolvimento opinativo, para você e para quem instalar o plugin, que também serve de laboratório.
- **Princípios:**
  1. Nenhuma instrução sem eval.
  2. Mínimo de instrução.
  3. Opinativo, mas ancorado no mercado, preferindo ferramentas que já existem.
  4. Autonomia por padrão, com os gatilhos de parada e as condições de "travou".
  5. O agente age como um engenheiro novo no projeto.
  6. O modelo certo para cada etapa, escolhido com base em medição.
  7. Cada skill funciona como um nó.
- **Padrão das instruções:** skills, sem limite de linhas, tudo em inglês.
- **Pipeline:** spec (com o breakdown) → plan → build loop (test → build → verify, com testes travados) → regressão nos testes afetados, rodando localmente → PR com code review → ship automático, que pode ser desligado.

**O que falta**
1. **Eval:** confirmar o `claude plugin eval` como ferramenta e as quatro definições: o formato do caso, checagem determinística primeiro, de 5 a 10 execuções e rodar só quando uma skill mudar.
2. **Roadmap:** o que construímos primeiro.
3. **Documento:** registrar tudo isso no repositório.
4. **Revisão:** comparar o que já existe com o que decidimos.

Ainda está aberta a pergunta sobre o eval: adotamos o `claude plugin eval` com essas quatro definições?

### Engineer

Para a parte dos modelos, que seria o princípio 6, uma coisa que eu estava pensando é que existe muita informação e eu não tenho necessariamente a certeza de que essas informações são válidas, então eu gostaria de validar isso. Algumas informações que eu vejo, por exemplo, falam que o Opus no Medium é o sweet spot, que é o lugar onde a gente vai ter o melhor resultado pelo melhor custo. Se a gente aumenta para high ou extra high, é como se tivéssemos perda de performance, ele não entrega mais e somente aumenta o custo. Eu gostaria de confirmar essas informações e, baseado nisso, nós também precisamos ter o conjunto de modelo e esforço, não somente modelos para decidir. Hoje eu uso todas as minhas sessões com Opus Medium, até mesmo por causa desse gráfico e questões de custo, porém pode ser que seja melhor, por exemplo, ter o build rodando em Sonnet High ou Extra High, os testes talvez no modelo maior ou menor. Temos que fazer essa medição e também ver qual que seria o que entrega o melhor custo-benefício, no caso, fazer uma comparação tipo Sonnet High contra Opus Medium ou Opus Low e ver qual que é o gasto de cada um para poder entender qual modelo deve ser usado. A questão do Advisor, você levantou algumas coisas a respeito da criptografia, que a gente não conseguiria ver ali a resposta do modelo, e ter essa observabilidade para mim é muito importante. E uma outra parte também é que se a gente está rodando dentro de um build, dentro de um loop, né, na hora que a gente está dentro do build ali, seria interessante para mim talvez ter uma orquestração de agentes. Dito isso, talvez o meu advisor poderia ser esse modelo, essa seção que iniciou o loop. Penso como se fosse o seguinte: a seção que vai iniciar o loop, ela vai executar o plano, então ela teria ali a visão geral do que deve ser executado, e essa seção vai abrir subseções para criar o teste, para fazer o build, para fazer a verificação, tudo no devido tempo. Como iniciaríamos essas sessões somente com o plano, ela fazendo a quebra de tudo que deve ser executado e tudo mais, ela teria um contexto mais limpo, baseado no entendimento da spec e do plano gerado. Ela sendo do modelo mais forte, ela poderia servir para responder as questões que os modelos tivessem e controlar também quando cada subagente precisasse ali da minha intervenção. Minha única preocupação seria a respeito de contaminação do contexto, porém, como todas as tarefas, os subagentes estariam trabalhando para a mesma tarefa, não sei se isso chegaria a ser um problema. Acredito que talvez não seja.

### Agent

Conferi isso na documentação da Anthropic para o Opus 5.5, o guia de migração que vem com a skill oficial da API. O gráfico que você viu eu não consegui verificar.

**O que se confirma sobre o esforço**

- **Medium é o ponto de partida recomendado.** É o padrão do Opus 5.5, e a orientação é começar nele e testar os níveis vizinhos.
- **Medium já é muito bom.** Nos testes da Anthropic, o Opus 5.5 em medium supera o Opus 5 em high em código. Em vários evals de código, o low chega perto do medium com custo bem menor.
- **xhigh e max só com ganho medido.** Nesses níveis o modelo pensa mais, gasta mais tokens e demora mais.

**O que não se confirma**

- Que subir para high ou xhigh **piora** o resultado. A documentação não diz isso. Diz que o ganho não é garantido e que o custo sobe. Trabalho de código e agentes longos costumam responder bem a mais esforço, então isso precisa ser medido.

A mesma documentação traz mais duas orientações que vão direto para o nosso processo:
1. **Medir custo por tarefa concluída, não por chamada.** Uma chamada barata que precisa de três voltas no loop sai mais cara.
2. **Antes de montar uma cascata de modelos, medir o modelo forte com esforço menor.** Um único modelo também aproveita melhor o cache, porque o cache é separado por modelo.

**Medindo a combinação de modelo e esforço**

Concordo que a escolha é o par modelo + esforço, e que isso se decide medindo. Com os evals de cada etapa, rodaríamos uma grade como esta:

| Etapa | Candidatos |
|---|---|
| build | Opus low / medium, Sonnet medium / high / xhigh |
| test agent | Opus medium, Sonnet high |
| verify | Sonnet medium, Haiku |

Para cada célula da grade, medimos três coisas: **taxa de sucesso**, **custo por tarefa concluída** e **tempo**.

Três ressalvas:
- Uma grade dessas multiplica o custo do eval (células × casos × execuções), então ela roda com teto de gasto (`--max-cost-usd`).
- O `claude plugin eval` troca o modelo com `--model`. O esforço provavelmente sai pela variável `CLAUDE_CODE_EFFORT_LEVEL` em cada caso, mas ainda não confirmei.
- Também não confirmei se um subagente aceita esforço fixo no próprio arquivo, como aceita o campo `model`. Se não aceitar, o par escolhido para cada etapa precisa de outro caminho. Vou verificar.

**A sessão do loop como orquestradora no lugar do advisor**

Gosto da ideia. Ela é o padrão "orquestrador e trabalhadores" que a própria Anthropic descreve, e resolve a observabilidade: tudo o que a orquestradora decide e responde fica em texto legível, ao contrário do advisor, cujo conselho volta criptografado.

Há um detalhe de mecânica: no Claude Code, um subagente **não consegue parar no meio e perguntar**. Ele termina e devolve um relatório. Então o fluxo seria:
1. O subagente encerra com a dúvida no relatório.
2. A orquestradora responde e retoma o mesmo subagente, que mantém o contexto dele.
3. Se a dúvida cair em um gatilho do princípio 4, a orquestradora chama você.

Sobre a contaminação de contexto, concordo que trabalhar na mesma tarefa não é o problema. Vejo dois riscos reais:
1. **A orquestradora acumular detalhes.** Se ela receber código, logs e diffs, o contexto incha e ela perde a visão geral. A solução é os trabalhadores devolverem relatórios curtos (status, problemas, dúvidas), com o detalhe guardado em arquivos. A orquestradora não lê código.
2. **Detalhes vazarem de um trabalhador para outro.** É o mais importante. Se a orquestradora contar ao agente de teste como o build foi feito, perdemos a independência que você pediu. Ela passa a cada um só o que o papel exige: o test agent recebe o plano, o verify recebe a spec, e nenhum dos dois recebe o código do build.

Com isso, o advisor nativo vira opcional. Dá para testar depois, se o eval mostrar que ele ajuda.

**Princípio 6, revisado**

> **Modelo e esforço certos por etapa, medidos.** Cada etapa usa o par modelo + esforço que teve o melhor custo por tarefa concluída no eval, comparado com a alternativa mais simples: um modelo forte com esforço menor. O ponto de partida é Opus medium. No loop, a sessão que o inicia é a orquestradora: lê só a spec e o plano, abre os trabalhadores, responde às dúvidas deles e decide quando chamar o usuário. Os trabalhadores devolvem relatórios curtos e recebem só o que o papel exige.

Aprova essa versão do princípio 6?

### Engineer

Eu não tinha falado que piora o resultado, pelo menos eu não quis dizer que piorava, porém o gráfico que eu vi é como se não tivesse um ganho de qualidade na resposta frente ao custo dele. É basicamente isso. Era um próprio gráfico da Anthropic, by the way. Concordo com o que você falou sobre a contaminação. E o único detalhe maior é que, para casos onde eu tenha que entrar, eu preciso provavelmente de um pouco mais de contexto. Então, eu precisaria entender o que é afetado, o porquê que determinada decisão é melhor ou pior. Então, tem alguns outros fatores ali que poderia criar também algumas... que a gente provavelmente precisaria de algumas outras regras de como que o próprio orquestrador faria para poder me responder, porque se não queremos que ele conheça a implementação, ele precisaria sempre abrir um subagente que faria toda a pesquisa de coisas que eu perguntar para ele. Da mesma forma, é sempre bom depois termos uma forma de poder aprender com todas as decisões que eu estou tomando para que o próprio orquestrador, ou no futuro final da pipe, ali onde eu dou o chip, eu tenho essa parte onde o próprio harness está aprendendo com as decisões tomadas, com tudo que aconteceu, com os erros que aconteceram, com as soluções que foram tomadas, para que não só os erros não se repitam, mas para que todas as decisões futuras tenham uma base em como que o usuário operou até ali, como que ele foi o critério de escolha para que esse dali faça parte do harness também, o harness comece a trabalhar mais perto de como o próprio usuário, o próprio engenheiro trabalha.

### Agent

Entendi a questão do gráfico. "A qualidade para de subir enquanto o custo continua subindo" bate com a documentação: depois de certo ponto, o ganho fica pequeno, e por isso xhigh e max só entram com ganho medido. O princípio 6 já cobre isso, porque decide pelo custo por tarefa concluída.

Seus dois pontos novos são importantes:

**1. Quando a orquestradora te chama, você precisa de contexto**

Concordo. E a solução segue a mesma regra de manter o contexto limpo: a orquestradora não pesquisa sozinha. Ela abre um **subagente de pesquisa**, que lê o que for preciso e devolve só a análise. A orquestradora monta então um **pacote de decisão**, sempre no mesmo formato:

- **Decisão:** o que precisa ser decidido, em uma frase.
- **Por que parou:** qual gatilho do princípio 4 disparou.
- **O que é afetado:** partes do sistema, usuários, dados, contratos.
- **Opções:** duas ou três, cada uma com prós, contras e custo de reverter.
- **Recomendação:** qual opção e por quê.

Se você perguntar algo além disso, a orquestradora abre outra pesquisa. Ela nunca carrega o código, só as respostas.

**2. O harness aprende com você**

É um bom fechamento do pipeline. Proponho uma etapa de **retrospectiva** depois do ship, que lê o registro do que aconteceu: suas decisões e os motivos, os erros, as correções e o que travou.

Esse aprendizado tem dois destinos diferentes:

| Nível | O que guarda | Onde vive |
|---|---|---|
| **Projeto** | decisões específicas daquele projeto, como "aqui usamos X porque Y" | no repositório do projeto, como registro de decisões |
| **Plugin** | padrões de como você decide, que se repetem entre projetos | viram propostas de mudança nas skills |

Aqui há uma tensão com os princípios 1 e 2. Se tudo o que for aprendido entrar direto nas instruções, o plugin incha e volta o problema de instrução sem teste. Proponho que o aprendizado de nível plugin seja **candidato, não regra**: a retrospectiva propõe a mudança, a mudança vira caso de eval e só entra se melhorar o resultado. Os casos reais, como as decisões que você tomou e os erros que aconteceram, viram a melhor fonte de casos de eval que poderíamos ter.

**Princípio 6, com a sua adição**

> **Modelo e esforço certos por etapa, medidos.** Cada etapa usa o par modelo + esforço que teve o melhor custo por tarefa concluída no eval, comparado com a alternativa mais simples: um modelo forte com esforço menor. O ponto de partida é Opus medium. No loop, a sessão que o inicia é a orquestradora: lê só a spec e o plano, abre os trabalhadores, responde às dúvidas deles e decide quando chamar o usuário. Os trabalhadores devolvem relatórios curtos e recebem só o que o papel exige. Para chamar o usuário, a orquestradora pesquisa por meio de um subagente e entrega um pacote de decisão com o impacto, as opções e uma recomendação.

**Princípio 8, novo**

> **O harness aprende com quem o usa.** Toda decisão do usuário, erro e correção ficam registrados. Depois do ship, uma retrospectiva separa o que é do projeto (registro de decisões no repositório) do que é padrão do usuário (proposta de mudança no plugin). Uma proposta só vira instrução depois de passar no eval, e os casos reais alimentam os evals.

Aprova os princípios 6 e 8 nessa forma?

### Engineer

A parte de opções eu não colocaria 2 ou 3, eu gosto sempre de trabalhar com o que o modelo recomenda para que eu possa pensar depois ou inferir a minha própria, caso eu não concorde.

### Agent

Combinado. O pacote de decisão leva uma recomendação só, bem fundamentada, e você decide se concorda ou propõe a sua:

- **Decisão:** o que precisa ser decidido, em uma frase.
- **Por que parou:** qual gatilho do princípio 4 disparou.
- **O que é afetado:** partes do sistema, usuários, dados, contratos.
- **Recomendação:** o que fazer, por que é a melhor escolha e quanto custa reverter.

O fim do princípio 6 fica assim:

> ... Para chamar o usuário, a orquestradora pesquisa por meio de um subagente e entrega um pacote de decisão: o que decidir, por que parou, o que é afetado e uma recomendação fundamentada.

Aprova os princípios 6 e 8 com esse ajuste?

### Engineer

Parece bom para mim, tá aprovado.

### Agent

Aprovados. Os oito princípios estão fechados.

Faltam três coisas:

1. **Eval:** adotamos o `claude plugin eval` com as quatro definições? São elas: o caso tem entrada, graders e critério; checagem determinística primeiro e juiz com rubrica só para o que for qualitativo; de 5 a 10 execuções contra a linha de base; e rodar só quando uma skill mudar, com teto de gasto. A grade de modelo e esforço do princípio 6 roda em cima disso.
2. **Roadmap:** o que construímos primeiro.
3. **Documento:** registrar tudo no repositório.

Antes de fechar o eval, ainda vou confirmar duas coisas: se dá para fixar o esforço em cada caso de eval e se um subagente aceita esforço fixo no próprio arquivo.

Como a conversa já acumulou bastante decisão, sugiro escrever o documento agora com o que está aprovado e ir completando com o eval e o roadmap.

Posso escrever o documento em inglês e fazer o commit na branch `main-4h1677`?

### Engineer

Para a parte de evals, eu concordo com a solução proposta. Os qualitativos de 5 a 10 execuções, eu acredito que a gente possa definir um valor mais exato, ao invés de ser só 5 ou 10. Acho que a gente precisa ter um valor real para que a comparação seja sempre a mesma. O que você me sugere? Eu acredito que o eval da Anthropic tenha um default de 3, se eu não me engano. Já vi alguns casos falando que 10 seria melhor, e até mesmo já comecei uma solução de eval que o próprio modelo sugeriu que fizéssemos somente 3 execuções. Porém, a estatística, 3 execuções parece ser muito pouco, para confirmar se uma coisa não determinística realmente fez um bom trabalho. Ou se eu tive algum tipo de ganho real. Aceito sugestões sobre roadmap. Podemos criar o README e novas documentações e fazer o link. Algumas dessas coisas que discutimos provavelmente tem que ficar no agents.md ou até mesmo no cloud.md. Acredito que o agents é melhor porque conversa tanto com o Claude, como OpenAI. Tudo fica dentro do repositório, registrado. Acredito que a parte de evals também devemos levar em consideração a baseline. Então, temos que ver, por exemplo, a nossa baseline custou $2. Se um novo eval passa a custar $10, acredito que a gente tem um problema. Então, temos que ter ali um limite de custo, porém, acho que tem que ser baseado no que nós tínhamos na baseline. O limite de o quanto isso vai custar para nós seria realmente a quantidade de execuções. Não teríamos um budget baseado em grana. Pelo menos isso faz sentido na minha cabeça para poder manter sempre a mesma comparação. Faz sentido para você?

### Agent

Faz sentido, e acho que você está certo sobre o 3. Seguem minhas sugestões.

**Quantas execuções**

Com 3 execuções, um resultado de 1 em 3 contra 3 em 3 ainda pode ser sorte. A margem de erro de uma taxa medida em 3 tentativas fica perto de ±30 pontos. Mesmo com 10 execuções, ela continua em torno de ±16.

O que dá confiança estatística é o **total de tentativas**, ou seja, casos × execuções, e não só o número de execuções por caso. Por isso proponho:

- **5 execuções por caso, por braço, sempre.** É um número fixo, para a comparação ser sempre a mesma.
- **Pelo menos 10 casos por skill.** Isso dá 50 tentativas por braço, suficiente para enxergar diferenças a partir de uns 20 pontos percentuais. Diferenças menores pedem mais casos, não mais execuções.
- **Por que não 10 execuções:** dobra o custo e ganha menos do que acrescentar casos novos, que também cobrem situações diferentes.

**Custo relativo, sem orçamento em dinheiro**

Concordo. Com o número de execuções fixo, o custo vira uma métrica medida, e não um teto. Um ajuste: são **duas linhas de base**, com perguntas diferentes:

| Comparação | Pergunta |
|---|---|
| sem a skill × com a skill | a skill ajuda? |
| versão anterior × versão nova | a mudança ajudou, e quanto custou a mais? |

O braço com a skill quase sempre custa mais que o braço sem ela, porque o modelo lê mais texto. O controle de custo que você descreveu vale para a segunda comparação. Proponho esta regra: se a versão nova custar **mais de 1,5 vez** a anterior por tarefa concluída, ela só entra se o ganho de qualidade justificar, e a justificativa fica registrada. O 1,5 é um chute inicial, para ajustarmos com o uso.

**Roadmap proposto**

0. **Documentos de fundação:** o que vamos escrever agora.
1. **Montar o eval:** colocar o `claude plugin eval` para rodar e testar as lacunas que encontramos (conversas de vários turnos, checagem de testes travados, esforço por caso) com um caso simples.
2. **Spec, com o breakdown:** primeira skill feita pelo processo de eval. Ela vem primeiro porque todo o resto depende do que ela entrega.
3. **Plan.**
4. **Build loop:** a orquestradora, os trabalhadores test, build e verify, e o travamento dos testes.
5. **Regressão nos testes afetados, PR e code review.**
6. **Ship.**
7. **Retrospectiva e aprendizado.**
8. **Arquitetura e onboarding:** o modo "engenheiro novo", para projetos novos e existentes.
9. **Revisão do que já existe** no repositório, comparado com tudo isso.

A arquitetura vem antes no seu fluxo de trabalho, mas eu a deixaria depois no roadmap. A spec e o loop já dão valor em projetos que você tem hoje, e a arquitetura se beneficia de um processo de eval já maduro. Se preferir começar por ela, trocamos.

**Documentos**

Concordo com o `AGENTS.md`, porque serve para o Claude e para outras ferramentas. Proponho esta estrutura:

- **`AGENTS.md`:** curto, com os oito princípios em uma linha cada e links. É o que todo agente lê.
- **`docs/foundation/`**, um arquivo por assunto:
  - `purpose.md`
  - `principles.md`
  - `pipeline.md`
  - `evals.md`
  - `models.md`
  - `roadmap.md`
- **`README.md`:** ganha uma seção com links para esses documentos. Não reescreveria o README agora, porque ele descreve o plugin que já existe, e a reescrita entra na revisão do passo 9.

Tudo em inglês, seguindo as regras de commit do repositório.

Posso escrever esses documentos com as 5 execuções, os 10 casos e o limite de 1,5 vez, e fazer o commit na branch `main-4h1677`?

### Engineer

Eu acho que o braço sem skill com skill, a gente só deve executar quando estamos criando uma nova skill. Para questões onde estamos somente alterando uma skill que já foi criada, deveríamos fazer a versão anterior versus a versão nova, pois já conseguimos ver que a skill ajudou. Fazer uma reavaliação da baseline de sem skill com skill, eu faria de tempos em tempos para ver se as skills ainda são necessárias. O repositório atual já possui uma parte de arquitetura relativamente bem definida e já possui algumas skills também para essa parte de loop, do build, verificação, especificação e planejamento. Porém, nada que esteja muito bem, e como está sem eval, eu não tenho uma confiança de que o trabalho está sendo realmente bem feito. Então, eu sinceramente reescreveria tudo que tem hoje, testando com eval. A parte de arquitetura, eu realmente teria uma skill, provavelmente eu faria uma skill onboard, que é justamente o comportamento do que estamos fazendo aqui, que é uma conversa, entender o projeto, até mesmo para que tenha informações depois de poder criar arquitetura e tudo mais. Acredito que poderíamos beber muito da fonte do que já foi definido para a skill de arquitetura, já que a ideia é que façamos coisas com melhores práticas e somente salvemos aquilo que estamos fazendo diferente, que é custom, segundo o entendimento do engenheiro. Eu ainda vejo que teríamos algumas outras partes do processo, que seria como a parte de monitoramento de tudo aquilo que já foi entregue, onde poderíamos ter ali um processo que retroalimenta e cria issues como bugs, baseado em observabilidade e tudo mais dos projetos. Porém, isso é uma coisa, que provavelmente pode não existir obrigatoriamente em todos os projetos, já que cada projeto é um caso separado. Não estou falando que precisamos olhar a skill de arquitetura agora, porém a skill de onboarding ela beberia muito do que aconteceu nessa sessão. Então podemos tentar entender como fizemos, quais foram os passos, generalizar o que fizemos aqui e transformar isso numa skill que pode ser aplicada para qualquer projeto.

### Agent

Escrevi os documentos de fundação, reescrevi o README do zero como você pediu e fiz o commit na branch `main-4h1677`, já enviada ao GitHub (commit `9e65273`).

**O que ficou no repositório**
- **`docs/foundation/`**, com um arquivo por assunto:
  - `purpose.md`: o propósito.
  - `principles.md`: os oito princípios e o padrão das instruções.
  - `pipeline.md`: as etapas, do onboard ao monitoramento.
  - `evals.md`: a ferramenta, quando comparar com e sem a skill e quando comparar a versão anterior com a nova, 5 execuções, pelo menos 10 casos e custo relativo.
  - `models.md`: o que a documentação da Anthropic diz sobre esforço, a grade de medição, a orquestradora no lugar do advisor e o pacote de decisão.
  - `onboarding.md`: os passos desta conversa, generalizados para a futura skill `onboard`.
  - `roadmap.md`: a ordem de construção.
- **`README.md`**: reescrito. Diz que o plugin está sendo refeito com eval, resume o pipeline e linka a fundação. Mantive só as instruções de instalação, que continuam válidas.
- **`AGENTS.md`**: as regras de git que já existiam, mais os oito princípios em uma linha cada, com links.

Não mudei a versão do plugin. Pela regra de `docs/versioning.md`, documentos que só existem no repositório não mudam a versão.

**O que está marcado como pendente nos documentos**
- **Proposto:** o limite de 1,5 vez o custo da versão anterior e o roadmap inteiro.
- **A confirmar:** se um subagente aceita esforço fixo no próprio arquivo, e as lacunas do eval (conversas de vários turnos, checagem de testes travados e esforço por caso).

**O roadmap como está escrito:** evals → onboard → spec → plan → build loop → regressão, PR e review → ship → retrospectiva → arquitetura → monitoramento. Coloquei o onboard logo depois de montar o eval, como você sugeriu, enquanto esta conversa está fresca.

Há um risco nessa ordem. O onboard é uma conversa de vários turnos, justamente a maior lacuna do eval. Então a primeira skill seria também a mais difícil de testar. Por outro lado, isso nos obriga a resolver essa lacuna logo, e a spec também conversa com o usuário.

Aprova o roadmap nessa ordem, com o onboard logo depois de montar o eval?

### Engineer

Eu estava revendo os documentos que operamos e até mesmo alguns que são referência para o que colocamos no novo conteúdo. Uma das referências é o git.md e nele falamos do convention para commit e para branches. Duas coisas que eu gostaria de corrigir nesse documento. Uma é a questão de quando o branch deve ser deletado. Nós falamos que é somente quando tem a integração com a main, porém eu estou considerando que qualquer branch que já exista, porque estamos trabalhando com o worktree, quando ele é integrado para o branch de origem, não necessariamente a main, se eu tenho um feature branch e eu criei uma worktree de desenvolvimento, depois integrei essa worktree de desenvolvimento no branch, feature branch, ele deve ser deletado também. A worktree também deve ser deletada assim que o branch é integrado. Um outro detalhe, eu não sei se o GitHub possui isso, mas existia uma forma de fazer o link da issue com o PR dela automaticamente. Não sei se o PR tinha que iniciar com o número da feature, da issue, né, no caso, ou se tinha que ser exatamente o número da issue. Eu sei que existia uma forma, não sei se isso existe mais, que ele já faria essa associação. Ou se isso era uma automação do serviço também onde eu estava. Eu diria que o branch tem que ser o número da issue, mais o nome da tarefa que está sendo executada, porque a issue nem sempre seria uma tarefa, ela pode ser uma história inteira que possui várias tarefas, onde o breakdown vai fazer essa quebra e depois faremos o planejamento de cada tarefa. Então, o que eu faria é colocar o número da issue e colocar o nome da tarefa, para que fique claro que é uma tarefa daquela issue que estamos realizando. para a parte de commits. Eu não sei se somente ter o cabeçalho do feature triage, use subissues for splitting takes é o suficiente para questões de changelog, mas a minha ideia maior de usar o conventional commits é para que possamos fazer o changelog da aplicação através desses commits ou até mesmo através dos merges. Então, não sei se devemos adicionar ali a questão de uma breve description falando o que foi realizado naquele commit. Isso valeria também para os squashes. Quando formos fazer os squashes, teríamos que fazer essa breve descrição também.

### Agent

Seguem as três correções, com o que confirmei sobre o GitHub.

**1. Apagar branch e worktree ao integrar em qualquer branch de origem**

Concordo. A regra passa a ser: quando um branch é integrado ao branch de onde saiu, seja a `main` ou uma feature branch, ele é apagado, local e remoto se existir, e a worktree dele também.

**2. Ligação automática entre issue e PR**

Isso existe no GitHub, e não depende do nome do branch. Pelo que sei, sem ter conferido agora na documentação, funciona assim:
- **Palavras-chave na descrição do PR**, como `Closes #41`, `Fixes #41` ou `Resolves #41`. O PR fica ligado à issue e, quando é integrado à branch padrão, fecha a issue. Funciona também na mensagem de um commit que chega à branch padrão.
- **Criar o branch pela própria issue**, no botão "Create a branch" da barra lateral. O GitHub registra a ligação e sugere o nome `41-titulo-da-issue`.
- **Pelo nome do branch, não há ligação.** O que você lembra provavelmente era uma integração de outra ferramenta, como Jira ou Linear, que lê o número no nome do branch.

Proponho tornar a ligação obrigatória: todo PR leva `Closes #<issue>` na descrição. Há uma limitação: o fechamento automático só acontece quando o PR entra na branch padrão. Como as tarefas são integradas à feature branch, quem fecha a issue é o PR da feature branch para a `main`.

**Nome dos branches**

Proponho assim:
- **Feature branch**, que é enviada ao GitHub: `<type>/<issue>-<nome-da-história>`, como `feat/41-user-login`.
- **Branch de tarefa**, que fica só local: `<type>/<issue>-<nome-da-tarefa>`, como `feat/41-validate-email`.
- Se a issue for uma tarefa só, existe apenas a feature branch.

Um detalhe técnico: o git não deixa existir `feat/41-user-login` e `feat/41-user-login/validate-email` ao mesmo tempo. Por isso a tarefa leva o próprio nome, e não fica como uma subpasta da feature.

**3. Commits e changelog**

O cabeçalho do Conventional Commits já é o que as ferramentas de changelog usam, como release-please, semantic-release e git-cliff. Elas leem tipo, escopo e descrição. Mas concordo que vale ter um corpo, só que não em todo commit:

- **Commits de squash, que vão para a branch padrão, levam corpo sempre.** São eles que sobram no histórico e geram o changelog. O corpo diz em poucas linhas o que mudou e por quê, e termina com `Closes #<issue>`.
- **Commits intermediários** em branches de tarefa ou de feature podem ter só o cabeçalho, porque desaparecem no squash.

Há um efeito colateral: o `docs/git.md` é lido pelas skills atuais, então pela regra de `docs/versioning.md` mudar esse arquivo pede um aumento de versão patch.

Posso aplicar essas mudanças no `docs/git.md`, aumentar a versão do plugin e fazer o commit na branch `main-4h1677`?

### Engineer

A palavra-chave que você mencionou, eu acabei de lembrar, era realmente o uso de sustenido número da issue, que mantinha o link entre a issue e o PR. Não precisamos colocar closes, eu acho que só colocar issue e colocar o número da issue, issue 2 pontos e a lista de issues que aquele PR relativo resolve já seria o suficiente. Closes dá uma ideia de ação, assim mesmo como fixes e resolves. Eu acho que issues já fica mais genérico. Ele deve ser obrigatório conforme você sugeriu. Eu não faria as branches de tarefa ficarem somente locais. Eu colocaria elas no servidor e também faria o PR delas. Assim eu consigo ter o fluxo de avaliação do code review por tarefas que são muito menores do que da história inteira. Os branches de tarefas seriam feito PR com squash da mesma forma, para facilitar qualquer rollback que desejamos fazer, qualquer revert. Para identificar uma feature de branch, eu talvez usaria um traço depois da issue, só para garantir que o número da issue fique como no topo da organização na hora de um ordering, e todas as branches que têm o mesmo número venham depois. Com isso, eu saberia que seria as branches de tarefas. Uma outra solução seria ter o type / número da issue como folder, e todas as tarefas seriam colocadas dentro dessa pasta com o número da issue. Funcionaria também. Acho que as skills não precisariam fazer referência a esses arquivos e eles deveriam ser como se fosse uma configuração geral dentro do Claude.md. No nosso caso, agents.md. Para novos projetos, ele pode fazer podemos fazer a mesma configuração de adicionar no agents.md dos projetos na hora do onboarding, porque isso são instruções de como devemos trabalhar. E provavelmente pode existir situações onde os projetos queiram fazer diferente, principalmente a parte do Git. A parte de versão é mais voltada para esse projeto, da versão do plugin no caso, né? Porém, o controle semântico delas também pode fazer parte do onboarding, de como as ações devem ser tratadas em novos projetos.

### Agent

Fechado. As decisões ficam assim:

**Ligação entre PR e issue**
- Todo PR leva, obrigatoriamente, a linha `Issues: #41, #42` na descrição. O `#número` já cria a referência cruzada: o PR aparece na linha do tempo da issue.
- Uma consequência: sem `Closes`, o GitHub não fecha a issue sozinho. Quem fecha passa a ser o processo, por exemplo a etapa de ship ou a integração do último PR da história.

**Branches de tarefa vão para o servidor e têm PR próprio**
- Cada tarefa tem um PR com squash para a feature branch. O code review é feito por tarefa, e o revert fica fácil.
- A feature branch tem um PR com squash para a `main`.

**Nomes: juntei as suas duas ideias, e elas funcionam juntas**
- **Feature:** `feat/41-user-login`, com o traço depois do número.
- **Tarefas:** `feat/41/validate-email`, dentro da pasta com o número da issue.

Como o `-` vem antes do `/` na ordenação, a feature aparece primeiro e as tarefas logo abaixo, todas agrupadas pelo número 41. A issue 410 vem só depois de todas as da 41. O git também aceita os dois nomes ao mesmo tempo, porque não é o caso proibido em que um branch tem o mesmo nome de uma pasta.

**Commits**
- O squash que chega a qualquer branch de destino leva um corpo curto, dizendo o que mudou e por quê, mais a linha `Issues:`.
- Commits intermediários podem ter só o cabeçalho.
- Isso ainda está como proposta minha. Você não comentou, então confirme junto com o resto.

**As convenções moram no `AGENTS.md`, não nas skills**

Concordo, e isso é uma regra da fundação: as skills seguem as convenções do projeto, sem embuti-las. O onboarding escreve no `AGENTS.md` de cada projeto novo as convenções de git e, se fizer sentido, as de versionamento semântico. Cada projeto pode mudar as suas.

Encontrei um ponto prático: três skills atuais apontam para `docs/git.md`. São elas `build-loop`, `architecture` e o nó `build` do loop. Como elas serão reescritas, proponho:
1. Escrever as convenções novas direto no `AGENTS.md` deste repositório.
2. Deixar o `docs/git.md` como está, só para as skills antigas, e apagá-lo quando elas forem reescritas. Assim não mexemos em algo que elas leem e não precisamos mudar a versão agora.
3. Registrar na fundação, em `principles.md` e `onboarding.md`, que as convenções ficam no `AGENTS.md` do projeto e que o onboarding as cria.
4. Manter o `docs/versioning.md` como está, já que ele é específico deste plugin.

Posso aplicar essas mudanças e fazer o commit na branch `main-4h1677`?

### Engineer

Sobre a parte do GitHub não fechar a issue, não vejo problema, até melhor, porque a issue só é realmente entregue uma vez que o deploy acontece. Nas parênteses de tarefa, para que o número da issue não fique muito solto, podemos adicionar issue-41, assim fica bem claro que é relativo àquela issue. Da sua proposta, eu só não deixaria de editar o git.md por causa das outras skills. A única coisa que eu não faria é remover os links agora. O versioning.md podemos manter, mas extrair a regra de versionamento semântico para que possamos levar isso para outros repositórios. Um outro detalhe que pensei é que não conseguimos referenciar um documento do plugin no outro repositório. Ao menos eu não tenho noção de como isso poderia ser feito. Talvez o git.md e o versioning.md sejam como templates que seriam copiados para o repositório de destino na hora do onboarding.

### Agent

Atualizei as convenções e criei os templates. O commit `b3f33cb` já está na branch `main-4h1677`.

**O que mudou**
- **`templates/git.md`** (novo): é a convenção que o onboarding copia para cada projeto.
  - Feature branch: `feat/issue-41-user-login`.
  - Branch de tarefa: `feat/issue-41/validate-email`. A tarefa também vai para o servidor, tem PR próprio com squash para a feature branch e entra logo abaixo da feature na listagem.
  - Todo PR leva a linha `Issues: #41`, sem `Closes`. A issue é fechada pelo processo, depois do deploy.
  - Depois do merge, o branch e a worktree são apagados, seja qual for o branch de destino.
  - Commits seguem o Conventional Commits. O squash leva um corpo curto e a linha `Issues:`.
- **`templates/versioning.md`** (novo): só a regra geral de versionamento semântico, sem nada específico do plugin.
- **`docs/git.md`**: agora é a cópia deste repositório do template. Os links das skills atuais continuam funcionando.
- **`docs/versioning.md`**: aponta para o template e mantém só o que é do plugin: `plugin.json` e `claude plugin tag`.
- **Fundação**: `principles.md` ganhou a regra de que as skills seguem as convenções do projeto, e `onboarding.md` ganhou o passo de copiar os templates.
- **Versão do plugin**: subiu de 0.21.1 para 0.21.2, porque mudou um documento que as skills leem.

**Sobre referenciar documentos do plugin em outro repositório**

Durante a execução, uma skill consegue ler os arquivos do plugin. É assim que as skills atuais leem o `docs/git.md`. O que não funciona é o `AGENTS.md` do projeto apontar para eles. Por isso os templates copiados são o caminho certo, e o projeto passa a ser dono das próprias convenções.

**Uma inconsistência temporária**

A skill `build-loop` atual cria branches no formato antigo (`feat/41-...`) e mantém as branches de tarefa só no local. Isso fica fixo no código dela, não vem do `git.md`. Até ser reescrita, ela não segue as regras novas. Não mexi nela, porque ela vai ser refeita.

**Uma observação**

No corpo do commit escrevi `Issues: none`, porque este trabalho não tem issue. Pela regra nova, todo branch pertence a uma issue, então este repositório também precisa de issues para o próprio trabalho a partir de agora.

Continua pendente o roadmap. Ele propõe montar o eval primeiro e depois fazer o onboard, enquanto esta conversa está fresca.

Aprova o roadmap nessa ordem?

### Engineer

Se queremos linkar o PR na issue, não precisamos adicionar a issue line no commit. Pelo que você falou também, somente os títulos são usados para questão de changelog. Então não faço muita questão de ter a description. Pensei que a description era parte do changelog também.

### Agent

Removi do `templates/git.md` e do `docs/git.md` a exigência do corpo e da linha `Issues:` nos commits. O commit `2c69fd3` já está na `main-4h1677`. A regra ficou assim:

- **Cabeçalho:** obrigatório e precisa descrever a mudança sozinho, porque é ele que vai para o changelog.
- **Corpo:** opcional.
- **Issues:** quem liga é o PR, com a linha `Issues: #41` na descrição. O commit não precisa dela.

Sobre o changelog, sua suposição não estava totalmente errada. Na configuração padrão, ferramentas como release-please e semantic-release montam a lista só com os cabeçalhos. A exceção é o rodapé `BREAKING CHANGE:`, que elas costumam incluir no changelog. Por isso essa parte continua na regra.

Não mudei a versão de novo: a 0.21.2 já cobre as mudanças desta branch.

Ainda está pendente o roadmap. A ordem proposta é montar o eval primeiro e depois o onboard.

Aprova o roadmap nessa ordem?

### Engineer

Eu concordo com o limite de 1,5 vezes o custo da versão anterior.

A parte que tínhamos de confirmar sobre subagentes aceitarem esforço fixo, eu não entendi muito bem. Porém, eu acho que isso é como se fosse uma parte do trabalho da eval. Precisamos entender quais atividades precisam de quais modelos e de qual esforço para realizar o serviço. Imagino que provavelmente iríamos executar a mesma tarefa, o mesmo caso, 5 vezes para cada modelo com esforços diferentes para entender qual que é a melhor baseline para aquela tarefa. 

Eu concordo com o roadmap, so acho que não precisamos fazer o onboard como se fosse a primeira tarefa a ser realizada depois da eval. Porém, quando realizarmos a tarefa, ela precisa mais ou menos seguir o molde dessa conversa, como levamos essa conversa, quais foram os critérios que entendemos e tudo mais. Então, essa conversa seria como um caso de uso a ser analisado e generalizado para ser transformado no que será o onboarding.

### Agent

Registrei tudo. O commit `072741c` já está na `main-4h1677`, e a fundação não tem mais itens pendentes.

**Sobre o esforço fixo, explicando melhor**

Você está certo: escolher o modelo e o esforço é trabalho do eval. A dúvida era outra: depois que o eval escolhe, por exemplo, "build em Sonnet high", dá para fixar isso na skill ou no subagente daquela etapa? Se não desse, o resultado do eval não teria como ser aplicado.

Confirmei na documentação do Claude Code que dá. Subagentes e skills aceitam o campo `effort` no cabeçalho, ao lado do `model`. A única coisa que passa por cima dele é a variável de ambiente `CLAUDE_CODE_EFFORT_LEVEL`.

Encontrei uma limitação no próprio eval. Os casos do `claude plugin eval` não têm campo de esforço, e o comando também não tem uma opção para isso. Para testar cada nível, criamos uma variante da skill ou do subagente com o `effort` daquele nível e fixamos o modelo com `--model`. Funciona, só dá um pouco mais de trabalho.

**O que ficou registrado**
- **Limite de custo:** 1,5 vez o custo da versão anterior está decidido, e pode ser ajustado com o uso.
- **Modelo e esforço por etapa:** os mesmos casos rodam 5 vezes para cada par de modelo e esforço, e o par com o melhor custo por tarefa concluída vira a linha de base da etapa. Como essa grade multiplica o custo, ela roda quando a etapa é criada e periodicamente, não a cada mudança.
- **Roadmap aprovado:** evals → spec → plan → build loop → regressão, PR e review → ship → retrospectiva → **onboard** → arquitetura → monitoramento. O onboard ficou depois da retrospectiva, e o documento diz que ele nasce desta conversa, tratada como caso de uso.

**Uma sugestão para não perder o caso de uso**

O `onboarding.md` guarda os passos que eu extraí, mas a conversa em si é o material mais rico para analisar e generalizar. Ela também pode virar um caso de eval do onboard, já que o eval reproduz conversas gravadas. A transcrição existe neste ambiente, mas o ambiente é temporário e ela se perde quando a sessão terminar.

Posso extrair só as nossas mensagens, sem os bastidores das ferramentas, e salvar em `docs/foundation/onboarding-session.md`. Uma ressalva: o começo da conversa foi resumido quando o contexto encheu, então essa parte pode estar só como resumo.

Salvo a transcrição desta conversa no repositório como caso de uso do onboard?

### Engineer

Quando você fala o melhor custo por tarefa, é o melhor resultado com o melhor preço, certo?
Podemos salvar a conversa ou o que nós temos dela. E na hora do onboard a gente resolve como que isso vai ficar. Eu não acredito que o onboard iria seguir exatamente o processo que fizemos nessa conversa. Eu provavelmente atualizaria ou alteraria partes do que aconteceram. Então, está ok, está compactado. E mesmo assim, também não faria literalmente o replay dessa conversa. Eu provavelmente usaria um cenário menor. Que consumisse menos token.

