# TrilaTI

## Arquitetura

O projeto segue uma organização por feature, com responsabilidades separadas
entre camadas:

- `domain/`: entidades, contratos de repositório e casos de uso. Não depende
  de Flutter, GetX ou fontes de dados concretas.
- `data/`: fontes de dados, modelos e implementações dos contratos definidos
  no domínio.
- `presentation/`: páginas, controladores e widgets reutilizáveis. Páginas
  devem compor a tela; regras de acesso a dados ficam no controlador/caso de
  uso, e cada widget deve ter uma responsabilidade visual clara.
- `core/`: dependências e configurações compartilhadas, como rotas, tema,
  injeção de dependências e tratamento de erros.

Ao adicionar uma funcionalidade, prefira criar os arquivos dentro da feature
correspondente e dependa de abstrações do domínio. A implementação concreta
deve ser conectada apenas no binding, mantendo as camadas de apresentação e
domínio testáveis e reduzindo o acoplamento.

## Dados locais

Os dados usados pelo catálogo ficam versionados em `assets/data/` para facilitar
a manutenção sem alterar a lógica da interface:

- `pes_imd_ufrn.json`: grades curriculares e componentes do PES.
- `professores/professores.json`: professores confirmados e seus códigos de
  disciplinas.
- `professores/professores_fontes.json`: fontes usadas para os vínculos.
- `professores/professores_pendentes.json`: nomes ainda sem vínculo confirmado.
- `professores/professores_prototipo.json`: lista nominal de referência.

Ao atualizar esses arquivos, mantenha os códigos das disciplinas no mesmo
formato (`IMD`/`DIM` + números) para que os vínculos sejam exibidos
corretamente no catálogo.

## Currículo acadêmico

Em **Meu painel**, o currículo acadêmico permite registrar disciplinas como
matriculadas ou concluídas. Os registros ficam salvos localmente no dispositivo
e são compartilhados entre ênfases quando o nome da disciplina é igual.
O progresso considera a proporção de disciplinas nomeadas concluídas na grade
selecionada; vagas genéricas de optativas não entram nesse cálculo. A porcentagem
não representa a carga horária total nem substitui o histórico oficial.

O cartão **Preencher currículo dos PES** lista os PES e suas disciplinas
disponíveis nos dados locais. O status é compartilhado pelo código entre PES
e com o currículo acadêmico quando o código da disciplina da graduação está
identificado nos metadados. Esses registros não calculam automaticamente a
integralização do PES.

## Mídias das disciplinas

Trailers e vídeos do YouTube exibem uma capa antes da reprodução no próprio
aplicativo. A reprodução depende da conexão e da disponibilidade de
incorporação do vídeo. Podcasts e outras mídias externas são abertos pelo
aplicativo compatível do dispositivo.