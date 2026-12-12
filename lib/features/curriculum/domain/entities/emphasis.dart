class Emphasis {
  const Emphasis({
    required this.id,
    required this.shortName,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.semesters,
  });
  final String id, shortName, name, description, icon;
  final int color;
  final List<List<String>> semesters;
  int get courseCount =>
      semesters.fold(0, (total, semester) => total + semester.length);
}

// Perfil generalista (BTI livre), matriz ativa do IMD/UFRN: 7 períodos.
const _btiLivre = <List<String>>[
  [
    'Práticas de Leitura e Escrita em Português I',
    'Pensamento Computacional',
    'Análise Combinatória',
    'Matemática Elementar',
    'Geometria Euclidiana',
    'Práticas de Leitura em Inglês',
    'Tecnologia da Informação e Sociedade',
  ],
  [
    'Práticas de Leitura e Escrita em Português II',
    'Introdução às Técnicas de Programação',
    'Cálculo Diferencial e Integral I',
    'Fundamentos Matemáticos da Computação I',
    'Vetores e Geometria Analítica',
  ],
  [
    'Introdução à Organização e Arquitetura de Computadores',
    'Estruturas de Dados Básicas I',
    'Linguagem de Programação I',
    'Fundamentos Matemáticos da Computação II',
    'Probabilidade',
  ],
  [
    'Sistemas Operacionais',
    'Estruturas de Dados Básicas II',
    'Linguagem de Programação II',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
  ],
  [
    'Redes de Computadores',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
  ],
  [
    'Banco de Dados',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
  ],
  [
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
    'Componente Curricular Optativo',
  ],
];

const curriculumEmphases = <Emphasis>[
  Emphasis(
    id: 'bti',
    shortName: 'BTI',
    name: 'Livre',
    description:
        'Monte sua formação combinando as áreas da Tecnologia da Informação.',
    icon: '✦',
    color: 0xFF2F5BF5,
    semesters: _btiLivre,
  ),
  Emphasis(
    id: 'es',
    shortName: 'ES',
    name: 'Engenharia de Software',
    description:
        'Foco em projetar, construir e evoluir software com qualidade.',
    icon: '⌘',
    color: 0xFF7C4DFF,
    semesters: [
      [
        'Práticas de Leitura e Escrita em Português I',
        'Pensamento Computacional',
        'Análise Combinatória',
        'Matemática Elementar',
      ],
      [
        'Introdução às Técnicas de Programação',
        'Cálculo Diferencial e Integral I',
        'Fundamentos Matemáticos da Computação I',
        'Vetores e Geometria Analítica',
      ],
      [
        'Estruturas de Dados Básicas I',
        'Linguagem de Programação I',
        'Probabilidade',
        'Fundamentos Matemáticos da Computação II',
      ],
      [
        'Análise e Projeto Orientado a Objetos',
        'Projeto de Interfaces de Usuário',
        'Estruturas de Dados Básicas II',
        'Linguagem de Programação II',
      ],
      [
        'Boas Práticas de Programação',
        'Projeto Detalhado de Software',
        'Teste de Software I',
        'Desenvolvimento de Sistemas Web I',
      ],
      [
        'Lógica Aplicada a Engenharia de Software',
        'Banco de Dados',
        'Desenvolvimento de Sistemas Web II',
        'Programação Concorrente',
      ],
      [
        'Programação Distribuída',
        'Engenharia de Requisitos',
        'Métodos Formais de Engenharia de Software',
        'Engenharia de Linguagens',
      ],
    ],
  ),
  Emphasis(
    id: 'cc',
    shortName: 'CC',
    name: 'Ciência da Computação',
    description: 'Aprofunde os fundamentos teóricos e computacionais da área.',
    icon: '∑',
    color: 0xFF00A896,
    semesters: [
      [
        'Práticas de Leitura e Escrita em Português I',
        'Pensamento Computacional',
        'Análise Combinatória',
        'Matemática Elementar',
      ],
      [
        'Introdução às Técnicas de Programação',
        'Cálculo Diferencial e Integral I',
        'Fundamentos Matemáticos da Computação I',
        'Vetores e Geometria Analítica',
      ],
      [
        'Estruturas de Dados Básicas I',
        'Linguagem de Programação I',
        'Arquitetura de Computadores',
        'Fundamentos Matemáticos da Computação II',
        'Probabilidade',
      ],
      [
        'Algoritmos Avançados',
        'Sistemas Operacionais',
        'Estruturas de Dados Básicas II',
        'Linguagem de Programação II',
      ],
      [
        'Redes de Computadores',
        'Teoria da Computação',
        'Inteligência Artificial',
        'Computação Gráfica',
      ],
      [
        'Banco de Dados',
        'Compiladores',
        'Sistemas Distribuídos',
        'Optativa de Computação',
      ],
      [
        'Optativa de Computação',
        'Optativa de Computação',
        'Trabalho de Conclusão de Curso',
      ],
    ],
  ),
];

Emphasis emphasisById(String id) => curriculumEmphases.firstWhere(
  (emphasis) => emphasis.id == id,
  orElse: () => curriculumEmphases.first,
);
