const _courseCodes = {
  'Práticas de Leitura e Escrita em Português I': 'IMD0017',
  'Pensamento Computacional': 'IMD1004',
  'Análise Combinatória': 'IMD1002',
  'Matemática Elementar': 'IMD1001',
  'Geometria Euclidiana': 'IMD1003',
  'Práticas de Leitura em Inglês': 'IMD0018',
  'Tecnologia da Informação e Sociedade': 'IMD0020',
  'Práticas de Leitura e Escrita em Português II': 'IMD0027',
  'Introdução às Técnicas de Programação': 'IMD1012',
  'Circuitos Lógicos': 'IMD0120',
  'Estruturas de Dados Básicas II': 'IMD0039',
  'Linguagem de Programação II': 'IMD0040',
  'Cálculo Diferencial e Integral I': 'IMD0024',
  'Fundamentos Matemáticos da Computação I': 'IMD0028',
  'Vetores e Geometria Analítica': 'IMD0034',
  'Introdução à Organização e Arquitetura de Computadores': 'IMD0121',
  'Estruturas de Dados Básicas I': 'IMD0029',
  'Linguagem de Programação I': 'IMD0030',
  'Fundamentos Matemáticos da Computação II': 'IMD0038',
  'Probabilidade': 'IMD0033',
  'Sistemas Operacionais': 'IMD0036',
  'Redes de Computadores': 'IMD0043',
  'Banco de Dados': 'IMD0401',
};

const _courseHoursByName = {
  'Práticas de Leitura e Escrita em Português I': '30h',
  'Análise Combinatória': '30h',
  'Matemática Elementar': '60h',
  'Geometria Euclidiana': '30h',
  'Práticas de Leitura em Inglês': '30h',
  'Tecnologia da Informação e Sociedade': '30h',
  'Práticas de Leitura e Escrita em Português II': '30h',
  'Introdução às Técnicas de Programação': '90h',
  'Cálculo Diferencial e Integral I': '90h',
  'Fundamentos Matemáticos da Computação I': '90h',
  'Vetores e Geometria Analítica': '60h',
  'Fundamentos Matemáticos da Computação II': '90h',
  'Probabilidade': '60h',
};

String courseCode(String name) => _courseCodes[name] ?? 'IMD •';

String courseHours(String name) => _courseHoursByName[name] ?? '60h';
