import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/study_material.dart';
import '../../models/material_type.dart' as mt;
import '../../services/firestore.dart';
import '../../services/storage.dart';

class _Degree {
  final String id;
  final String name;
  final String code;
  const _Degree(this.id, this.name, this.code);
}

class _Course {
  final String id;
  final String name;
  final String code;
  final String degreeId;
  final int year;
  final int semester;
  const _Course(this.id, this.name, this.code, this.degreeId, this.year, this.semester);
}

const _degrees = [
  _Degree('leic',  'L.EIC — Eng. Informática e Computação',    'L.EIC'),
  _Degree('lec',   'L.EC — Eng. Civil',                         'L.EC'),
  _Degree('lem',   'L.EM — Eng. Mecânica',                      'L.EM'),
  _Degree('lee',   'L.EE — Eng. Electrotécnica e Computadores', 'L.EE'),
  _Degree('leq',   'L.EQ — Eng. Química',                       'L.EQ'),
  _Degree('leb',   'L.EB — Bioengenharia',                      'L.EB'),
  _Degree('lemat', 'L.EMat — Eng. de Materiais',                'L.EMat'),
  _Degree('legi',  'L.EGI — Eng. e Gestão Industrial',          'L.EGI'),
  _Degree('leea',  'L.EEA — Eng. Aeroespacial',                 'L.EEA'),
  _Degree('lea',  'L.EA — Eng. do Ambiente',                    'L.EA'),
  _Degree('lemg',  'L.EMG — Eng. de Minas e Geo-Ambiente',      'L.EMG'),
];

const _courses = [

  // L.EIC — Year 1 - Semester 1
  _Course('leic_fp',   'Fundamentos da Programação',                 'FP',  'leic', 1, 1),
  _Course('leic_md',   'Matemática Discreta',                        'MD',    'leic', 1, 1),
  _Course('leic_am1',  'Análise Matemática I',                       'AM1',   'leic', 1, 1),
  _Course('leic_alga', 'Álgebra Linear e Geometria Analítica',       'ALGA',  'leic', 1, 1),
  _Course('leic_fsc',  'Fundamentos de Sistemas Computacionais',     'FSC',   'leic', 1, 1),

// L.EIC — Year 1 - Semester 2
  _Course('leic_prog', 'Programação',                                'PROG',  'leic', 1, 2),
  _Course('leic_tc',   'Teoria da Computação',                       'TC',    'leic', 1, 2),
  _Course('leic_am2',  'Análise Matemática II',                      'AM2',   'leic', 1, 2),
  _Course('leic_f1',   'Física I',                                   'F1',    'leic', 1, 2),
  _Course('leic_ac',   'Arquitetura de Computadores',                'AC',    'leic', 1, 2),

// L.EIC — Year 2 - Semester 1
  _Course('leic_aed',  'Algoritmos e Estruturas de Dados',           'AED',   'leic', 2, 1),
  _Course('leic_ldts', 'Lab. de Desenho e Teste de Software',        'LDTS',  'leic', 2, 1),
  _Course('leic_bd',   'Bases de Dados',                             'BD',    'leic', 2, 1),
  _Course('leic_so',   'Sistemas Operativos',                        'SO',    'leic', 2, 1),
  _Course('leic_f2',   'Física II',                                  'F2',    'leic', 2, 1),

// L.EIC — Year 2 - Semester 2
  _Course('leic_lcom', 'Laboratório de Computadores',                'LCOM',  'leic', 2, 2),
  _Course('leic_ltw',  'Linguagens e Tecnologias Web',               'LTW',   'leic', 2, 2),
  _Course('leic_esof', 'Engenharia de Software',                     'ESOF',  'leic', 2, 2),
  _Course('leic_da',   'Desenho de Algoritmos',                      'DA',    'leic', 2, 2),
  _Course('leic_me',   'Métodos Estatísticos',                       'ME',    'leic', 2, 2),

// L.EIC — Year 3 - Semester 1
  _Course('leic_ipc',  'Interação Pessoa Computador',                'IPC',   'leic', 3, 1),
  _Course('leic_lbaw', 'Lab. de Bases de Dados e Aplicações Web',    'LBAW', 'leic', 3, 1),
  _Course('leic_rcom', 'Redes de Computadores',                      'RCOM',  'leic', 3, 1),
  _Course('leic_fsi',  'Fundamentos de Segurança Informática',       'FSI',   'leic', 3, 1),
  _Course('leic_pfl',  'Programação Funcional e em Lógica',          'PFL',   'leic', 3, 1),

// L.EIC — Year 3 - Semester 2
  _Course('leic_cpd',  'Computação Paralela e Distribuída',          'CPD',   'leic', 3, 2),
  _Course('leic_c',    'Compiladores',                               'C',     'leic', 3, 2),
  _Course('leic_cg',   'Computação Gráfica',                         'CG',    'leic', 3, 2),
  _Course('leic_pi',   'Projeto Integrador',                         'PI',    'leic', 3, 2),
  _Course('leic_ia',   'Inteligência Artificial',                    'IA',    'leic', 3, 2),


// L.BIO — Year 1 - Semester 1
_Course('lbio_fqui',  'Fundamentos de Química',                      'FQUI',  'lbio', 1, 1),
_Course('lbio_mati',  'Matemática I',                                'MATI',  'lbio', 1, 1),
_Course('lbio_ipcom', 'Introdução à Programação Científica',         'IPCOM', 'lbio', 1, 1),
_Course('lbio_ffis',  'Fundamentos de Física',                       'FFIS',  'lbio', 1, 1),
_Course('lbio_cmbio', 'Ciências dos Materiais em Bioengenharia',     'CMBIO', 'lbio', 1, 1),

// L.BIO — Year 1 - Semester 2
_Course('lbio_term',  'Termodinâmica',                               'TERM',  'lbio', 1, 2),
_Course('lbio_qobi',  'Química Orgânica e Biológica',                'QOBI',  'lbio', 1, 2),
_Course('lbio_matii', 'Matemática II',                               'MATII', 'lbio', 1, 2),
_Course('lbio_biocel','Biologia Celular',                            'BIOCEL', 'lbio', 1, 2),
_Course('lbio_bfis',  'Biofísica',                                   'BFIS',  'lbio', 1, 2),

// L.BIO — Year 2 - Semester 1
_Course('lbio_matiii','Matemática III',                              'MATIII','lbio', 2, 1),
_Course('lbio_mflu',  'Mecânica dos Fluidos',                        'MFLU',  'lbio', 2, 1),
_Course('lbio_elel',  'Eletricidade e Eletromagnetismo',             'ELEL',  'lbio', 2, 1),
_Course('lbio_mger',  'Microbiologia Geral',                         'MGER',  'lbio', 2, 1),
_Course('lbio_fti',   'Fenómenos de Transferência I',                'FTI',   'lbio', 2, 1),

// L.BIO — Year 2 - Semester 2
_Course('lbio_mnes',  'Métodos Numéricos e Estatísticos',            'MNES',  'lbio', 2, 2),
_Course('lbio_iesb',  'Introdução à Engenharia de Sistemas e Bioprocessos', 'IESB', 'lbio', 2, 2),
_Course('lbio_sele',  'Sinais e Eletrónica',                         'SELE',  'lbio', 2, 2),
_Course('lbio_bmol',  'Biologia Molecular',                          'BMOL',  'lbio', 2, 2),
_Course('lbio_bioq',  'Bioquímica',                                  'BIOQ',  'lbio', 2, 2),

// L.BIO — Year 3 - Semester 1
_Course('lbio_sac',   'Sensores, Atuadores e Controlo',              'SAC',   'lbio', 3, 1),
_Course('lbio_psfi',  'Processamento de Sinais Fisiológicos',        'PSFI',  'lbio', 3, 1),
_Course('lbio_isbi',  'Interfaces em Sistemas Biológicos',           'ISBI',  'lbio', 3, 1),
_Course('lbio_eda',   'Estruturas de Dados e Algoritmos',            'EDA',   'lbio', 3, 1),
_Course('lbio_ah',    'Anatomia Humana',                             'AH',    'lbio', 3, 1),

// L.BIO — Year 3 - Semester 2
_Course('lbio_aibi',  'Análise de Imagem Biomédica',                 'AIBI',  'lbio', 3, 2),
_Course('lbio_bchu',  'Biomecânica do Corpo Humano',                 'BCHU',  'lbio', 3, 2),
_Course('lbio_eb',    'Engenharia de Biomateriais',                  'EB',    'lbio', 3, 2),
_Course('lbio_ib',    'Instrumentação Biomédica',                    'IB',    'lbio', 3, 2),
_Course('lbio_piebiom','Projeto Integrador em Engenharia Biomédica', 'PIEBIOM','lbio', 3, 2),

// L.AERO — Year 1 - Semester 1
  _Course('laero_alga',  'Álgebra Linear e Geometria Analítica',       'ALGA',  'laero', 1, 1),
  _Course('laero_ami',   'Análise Matemática I',                       'AMI',   'laero', 1, 1),
  _Course('laero_cm',    'Ciência dos Materiais',                      'CM',    'laero', 1, 1),
  _Course('laero_deac',  'Desenho de Engenharia Assistido por Computador', 'DEAC', 'laero', 1, 1),
  _Course('laero_prog',  'Programação',                                'PROG',  'laero', 1, 1),

// L.AERO — Year 1 - Semester 2
  _Course('laero_aed',   'Algoritmos e Estruturas de Dados',           'AED',   'laero', 1, 2),
  _Course('laero_amii',  'Análise Matemática II',                      'AMII',  'laero', 1, 2),
  _Course('laero_circ',  'Circuitos',                                  'CIRC',  'laero', 1, 2),
  _Course('laero_meci',  'Mecânica I',                                 'MECI',  'laero', 1, 2),
  _Course('laero_termo', 'Termodinâmica',                              'TERMO', 'laero', 1, 2),

// L.AERO — Year 2 - Semester 1
  _Course('laero_amiii', 'Análise Matemática III',                     'AMIII', 'laero', 2, 1),
  _Course('laero_cea',   'Competição em Engenharia Aeroespacial',      'CEA',   'laero', 2, 1),
  _Course('laero_pe',    'Probabilidades e Estatística',               'PE',    'laero', 2, 1),
  _Course('laero_ei',    'Eletrónica e Instrumentação',                'EI',    'laero', 2, 1),
  _Course('laero_mf',    'Mecânica dos Fluidos',                       'MF',    'laero', 2, 1),
  _Course('laero_mecii', 'Mecânica II',                                'MECII', 'laero', 2, 1),

// L.AERO — Year 2 - Semester 2
  _Course('laero_aeroi', 'Aerodinâmica I',                             'AEROI', 'laero', 2, 2),
  _Course('laero_an',    'Análise Numérica',                           'AN',    'laero', 2, 2),
  _Course('laero_ms',    'Mecânica dos Sólidos',                       'MS',    'laero', 2, 2),
  _Course('laero_ss',    'Sinais e Sistemas',                          'SS',    'laero', 2, 2),
  _Course('laero_eo',    'Eletromagnetismo e Ótica',                   'EO',    'laero', 2, 2),

// L.AERO — Year 3 - Semester 1
  _Course('laero_aeroii','Aerodinâmica II',                            'AEROII',  'laero', 3, 1),
  _Course('laero_este',  'Estruturas Aeroespaciais',                   'ESTEAERO','laero', 3, 1),
  _Course('laero_mpfa',  'Materiais e Processos de Fabrico Aeroespacial', 'MPFAERO', 'laero', 3, 1),
  _Course('laero_rc',    'Redes de Computadores',                      'RC',       'laero', 3, 1),
  _Course('laero_cont',  'Controlo',                                   'CONT',     'laero', 3, 1),

// L.AERO — Year 3 - Semester 2
  _Course('laero_fav',   'Fundamentos de Aviónica',                    'FAV',    'laero', 3, 2),
  _Course('laero_mvc',   'Mecânica de Voo e Controlo',                 'MVC',    'laero', 3, 2),
  _Course('laero_peaero','Projeto de Engenharia Aeroespacial',         'PEAERO', 'laero', 3, 2),
  _Course('laero_pt',    'Propulsão e Turbomáquinas',                  'PT',     'laero', 3, 2),

// L.EC — Year 1 - Semester 1
  _Course('lec_alg',    'Álgebra',                                     'ALG',   'lec', 1, 1),
  _Course('lec_am1',    'Análise Matemática 1',                        'AM1',   'lec', 1, 1),
  _Course('lec_c',      'Computação',                                  'C',     'lec', 1, 1),
  _Course('lec_dt',     'Desenho Técnico',                             'DT',    'lec', 1, 1),
  _Course('lec_hec',    'História da Engenharia Civil',                'HEC',   'lec', 1, 1),

// L.EC — Year 1 - Semester 2
  _Course('lec_an',     'Análise Numérica',                            'AN',    'lec', 1, 2),
  _Course('lec_m1',     'Mecânica 1',                                  'M1',    'lec', 1, 2),
  _Course('lec_tsig',   'Topografia e Sistemas de Informação Geográfica', 'TSIG', 'lec', 1, 2),
  _Course('lec_am2',    'Análise Matemática 2',                        'AM2',   'lec', 1, 2),
  _Course('lec_f',      'Física',                                      'F',     'lec', 1, 2),

// L.EC — Year 2 - Semester 1
  _Course('lec_m2',     'Mecânica 2',                                  'M2',    'lec', 2, 1),
  _Course('lec_ge',     'Geologia da Engenharia',                      'GE',    'lec', 2, 1),
  _Course('lec_rm1',    'Resistência dos Materiais 1',                 'RM1',   'lec', 2, 1),
  _Course('lec_arq',    'Arquitetura',                                 'ARQ',   'lec', 2, 1),
  _Course('lec_am3',    'Análise Matemática 3',                        'AM3',   'lec', 2, 1),

// L.EC — Year 2 - Semester 2
  _Course('lec_pe',     'Probabilidades e Estatística',                'PE',    'lec', 2, 2),
  _Course('lec_pt',     'Planeamento do Território',                   'PT',    'lec', 2, 2),
  _Course('lec_io',     'Investigação Operacional',                    'IO',    'lec', 2, 2),
  _Course('lec_rm2',    'Resistência dos Materiais 2',                 'RM2',   'lec', 2, 2),
  _Course('lec_mc',     'Materiais de Construção',                     'MC',    'lec', 2, 2),

// L.EC — Year 3 - Semester 1
  _Course('lec_fc',     'Física das Construções',                      'FC',    'lec', 3, 1),
  _Course('lec_h1',     'Hidráulica 1',                                'H1',    'lec', 3, 1),
  _Course('lec_te',     'Teoria das Estruturas',                       'TE',    'lec', 3, 1),
  _Course('lec_aut',    'Ambiente Urbano e Transportes',               'AUT',   'lec', 3, 1),
  _Course('lec_vc',     'Vias de Comunicação',                         'VC',    'lec', 3, 1),

// L.EC — Year 3 - Semester 2
  _Course('lec_h2',     'Hidráulica 2',                                'H2',    'lec', 3, 2),
  _Course('lec_pi',     'Projeto Integrador',                          'PI',    'lec', 3, 2),
  _Course('lec_tc',     'Tecnologia das Construções',                  'TC',    'lec', 3, 2),
  _Course('lec_ms',     'Mecânica dos Solos',                          'MS',    'lec', 3, 2),
  _Course('lec_be',     'Betão Estrutural',                            'BE',    'lec', 3, 2),

// L.EMAT — Year 1 - Semester 1
  _Course('lemat_alg',   'Álgebra',                                    'ALG',   'lemat', 1, 1),
  _Course('lemat_f1',    'Física I',                                   'F I',   'lemat', 1, 1),
  _Course('lemat_q1',    'Química I',                                  'Q I',   'lemat', 1, 1),
  _Course('lemat_am1',   'Análise Matemática I',                       'AM I',  'lemat', 1, 1),
  _Course('lemat_em1',   'Engenharia de Materiais I',                  'EM I',  'lemat', 1, 1),

// L.EMAT — Year 1 - Semester 2
  _Course('lemat_cp',    'Computação e Programação',                   'CP',    'lemat', 1, 2),
  _Course('lemat_dt',    'Desenho Técnico',                            'DT',    'lemat', 1, 2),
  _Course('lemat_em2',   'Engenharia de Materiais II',                 'EM II', 'lemat', 1, 2),
  _Course('lemat_am2',   'Análise Matemática II',                      'AM II', 'lemat', 1, 2),
  _Course('lemat_q2',    'Química II',                                 'Q II',  'lemat', 1, 2),

// L.EMAT — Year 2 - Semester 1
  _Course('lemat_f2',    'Física II',                                  'F II',  'lemat', 2, 1),
  _Course('lemat_lm',    'Laboratórios de Materiais',                  'LM',    'lemat', 2, 1),
  _Course('lemat_dac',   'Desenho Assistido por Computador',           'DAC',   'lemat', 2, 1),
  _Course('lemat_an',    'Análise Numérica',                           'A N',   'lemat', 2, 1),
  _Course('lemat_de',    'Diagramas de Equilíbrio',                    'DE',    'lemat', 2, 1),

// L.EMAT — Year 2 - Semester 2
  _Course('lemat_est',   'Estatística',                                'EST',   'lemat', 2, 2),
  _Course('lemat_qf',    'Química Física',                             'QF',    'lemat', 2, 2),
  _Course('lemat_fcm',   'Fundamentos de Ciência dos Materiais',       'FCM',   'lemat', 2, 2),
  _Course('lemat_tcm',   'Técnicas de Caracterização dos Materiais',   'TCM',   'lemat', 2, 2),
  _Course('lemat_cmm',   'Comportamento Mecânico dos Materiais',       'CMM',   'lemat', 2, 2),

// L.EMAT — Year 3 - Semester 1
  _Course('lemat_tt',    'Tratamentos Térmicos',                       'TT',    'lemat', 3, 1),
  _Course('lemat_mc',    'Materiais Cerâmicos',                        'MC',    'lemat', 3, 1),
  _Course('lemat_mp',    'Materiais Poliméricos',                      'MP',    'lemat', 3, 1),
  _Course('lemat_ccm',   'Complementos de Ciência dos Materiais',      'CCM',   'lemat', 3, 1),
  _Course('lemat_n',     'Nanomateriais',                              'N',     'lemat', 3, 1),

// L.EMAT — Year 3 - Semester 2
  _Course('lemat_io',    'Investigação Operacional',                   'IO',    'lemat', 3, 2),
  _Course('lemat_pl',    'Projeto de Licenciatura',                    'PL',    'lemat', 3, 2),
  _Course('lemat_mm',    'Materiais Metálicos',                        'MM',    'lemat', 3, 2),
  _Course('lemat_b',     'Biomateriais',                               'B',     'lemat', 3, 2),
  _Course('lemat_ei',    'Electroquímica e Interfaces',                'EI',    'lemat', 3, 2),

// L.EA — Year 1 - Semester 1
  _Course('lea_alg',     'Álgebra',                                    'ALG',    'lea', 1, 1),
  _Course('lea_iea',     'Introdução à Engenharia do Ambiente',        'IEA',    'lea', 1, 1),
  _Course('lea_dt',      'Desenho Técnico',                            'DT',     'lea', 1, 1),
  _Course('lea_ip',      'Informática e Programação',                  'IP',     'lea', 1, 1),
  _Course('lea_qa1',     'Química Ambiental I',                        'QA I',   'lea', 1, 1),
  _Course('lea_am1',     'Análise Matemática I',                       'AM I',   'lea', 1, 1),

// L.EA — Year 1 - Semester 2
  _Course('lea_qa2',     'Química Ambiental II',                       'QA II',  'lea', 1, 2),
  _Course('lea_lca1',    'Laboratórios de Ciências do Ambiente I',     'LCA I',  'lea', 1, 2),
  _Course('lea_f1',      'Física I',                                   'F I',    'lea', 1, 2),
  _Course('lea_ma',      'Microbiologia Ambiental',                    'MA',     'lea', 1, 2),
  _Course('lea_am2',     'Análise Matemática II',                      'AM II',  'lea', 1, 2),

// L.EA — Year 2 - Semester 1
  _Course('lea_f2',      'Física II',                                  'F II',   'lea', 2, 1),
  _Course('lea_cer',     'Caracterização de Efluentes e Resíduos',     'CER',    'lea', 2, 1),
  _Course('lea_t',       'Termodinâmica',                              'T',      'lea', 2, 1),
  _Course('lea_lca2',    'Laboratórios de Ciências do Ambiente II',    'LCA II', 'lea', 2, 1),
  _Course('lea_mn',      'Métodos Numéricos',                          'MN',     'lea', 2, 1),

// L.EA — Year 2 - Semester 2
  _Course('lea_lca3',    'Laboratórios de Ciências do Ambiente III',   'LCA III','lea', 2, 2),
  _Course('lea_ga',      'Geologia Ambiental',                         'GA',     'lea', 2, 2),
  _Course('lea_mf',      'Mecânica de Fluidos',                        'MF',     'lea', 2, 2),
  _Course('lea_ctsig',   'Cartografia, Topografia e SIG',              'CTSIG',  'lea', 2, 2),
  _Course('lea_me',      'Métodos Estatísticos',                       'ME',     'lea', 2, 2),

// L.EA — Year 3 - Semester 1
  _Course('lea_ee',      'Ecologia e Ecotoxicologia',                  'EE',     'lea', 3, 1),
  _Course('lea_tcm',     'Transferência de Calor e Massa',             'TCM',    'lea', 3, 1),
  _Course('lea_lea',     'Laboratórios de Engenharia do Ambiente',     'LEA',    'lea', 3, 1),
  _Course('lea_md',      'Métodos de Decisão',                         'MD',     'lea', 3, 1),
  _Course('lea_ha',      'Hidráulica Aplicada',                        'HA',     'lea', 3, 1),

// L.EA — Year 3 - Semester 2
  _Course('lea_rb',      'Reatores Biológicos',                        'RB',     'lea', 3, 2),
  _Course('lea_fda',     'Ferramentas de Decisão Ambiental',           'FDA',    'lea', 3, 2),
  _Course('lea_pi',      'Projeto Integrador',                         'PI',     'lea', 3, 2),
  _Course('lea_pur',     'Planeamento Urbano e Regional',              'PUR',    'lea', 3, 2),
  _Course('lea_ea',      'Energia e Ambiente',                         'EA',     'lea', 3, 2),

// L.EMG — Year 1 - Semester 1
  _Course('lemg_am1',    'Análise Matemática I',                            'AM I',   'lemg', 1, 1),
  _Course('lemg_alg',    'Álgebra',                                         'ALG',    'lemg', 1, 1),
  _Course('lemg_mp',     'Mineralogia e Petrologia',                        'MP',     'lemg', 1, 1),
  _Course('lemg_iemg',   'Introdução à Engenharia de Minas e Geo-Ambiente', 'IEMG',   'lemg', 1, 1),
  _Course('lemg_dt',     'Desenho Técnico',                                 'DT',     'lemg', 1, 1),
  _Course('lemg_q1',     'Química I',                                       'Q I',    'lemg', 1, 1),

// L.EMG — Year 1 - Semester 2
  _Course('lemg_cp',     'Computadores e Programação',                      'CP',     'lemg', 1, 2),
  _Course('lemg_am2',    'Análise Matemática II',                           'AM II',  'lemg', 1, 2),
  _Course('lemg_f1',     'Física I',                                        'F I',    'lemg', 1, 2),
  _Course('lemg_geo',    'Geologia',                                        'GEO',    'lemg', 1, 2),
  _Course('lemg_q2',     'Química II',                                      'Q II',   'lemg', 1, 2),

// L.EMG — Year 2 - Semester 1
  _Course('lemg_mn',     'Métodos Numéricos',                               'MN',     'lemg', 2, 1),
  _Course('lemg_md',     'Métodos de Decisão',                              'MD',     'lemg', 2, 1),
  _Course('lemg_rm',     'Resistência dos Materiais',                       'RM',     'lemg', 2, 1),
  _Course('lemg_f2',     'Física II',                                       'F II',   'lemg', 2, 1),

// L.EMG — Year 2 - Semester 2
  _Course('lemg_cm',     'Caracterização de Materiais',                     'CM',     'lemg', 2, 2),
  _Course('lemg_ctsig',  'Cartografia, Topografia e SIG',                   'CTSIG',  'lemg', 2, 2),
  _Course('lemg_me',     'Métodos Estatísticos',                            'ME',     'lemg', 2, 2),
  _Course('lemg_sd',     'Sistemas Dinâmicos',                              'SD',     'lemg', 2, 2),

// L.EMG — Year 3 - Semester 1
  _Course('lemg_aad',    'Aquisição e Análise de Dados',                    'AAD',    'lemg', 3, 1),
  _Course('lemg_tmpr1',  'Tratamento de Matérias Primas e Resíduos I',      'TMPR I', 'lemg', 3, 1),
  _Course('lemg_dm',     'Desmonte de Maciços',                             'DM',     'lemg', 3, 1),
  _Course('lemg_ge',     'Gestão Empresarial',                              'GE',     'lemg', 3, 1),
  _Course('lemg_pg',     'Prospecção Geofísica',                            'PG',     'lemg', 3, 1),

// L.EMG — Year 3 - Semester 2
  _Course('lemg_tmpr2',  'Tratamento de Matérias Primas e Resíduos II',     'TMPR II','lemg', 3, 2),
  _Course('lemg_met',    'Metalogénese',                                    'MET',    'lemg', 3, 2),
  _Course('lemg_ms',     'Mecânica dos Solos',                              'MS',     'lemg', 3, 2),
  _Course('lemg_pi',     'Projeto Integrador',                              'PI',     'lemg', 3, 2),
  _Course('lemg_los',    'Lavra e Obras Subterrâneas',                      'LOS',    'lemg', 3, 2),

// L.EGI — Year 1 - Semester 1
  _Course('legi_am1',   'Análise Matemática I',                         'AM I',  'legi', 1, 1),
  _Course('legi_alga',  'Álgebra Linear e Geometria Analítica',          'ALGA',  'legi', 1, 1),
  _Course('legi_di',    'Desenho Industrial',                            'DI',    'legi', 1, 1),
  _Course('legi_ee',    'Eletricidade e Eletromagnetismo',               'EE',    'legi', 1, 1),
  _Course('legi_pc1',   'Programação de Computadores I',                 'PC I',  'legi', 1, 1),

// L.EGI — Year 1 - Semester 2
  _Course('legi_am2',   'Análise Matemática II',                         'AM II', 'legi', 1, 2),
  _Course('legi_an',    'Análise Numérica',                              'A N',   'legi', 1, 2),
  _Course('legi_e',     'Economia',                                      'E',     'legi', 1, 2),
  _Course('legi_pc2',   'Programação de Computadores II',                'PC II', 'legi', 1, 2),
  _Course('legi_m',     'Materiais',                                     'M',     'legi', 1, 2),

// L.EGI — Year 2 - Semester 1
  _Course('legi_m1',    'Mecânica I',                                    'M I',   'legi', 2, 1),
  _Course('legi_t',     'Termodinâmica',                                 'T',     'legi', 2, 1),
  _Course('legi_am3',   'Análise Matemática III',                        'AM III','legi', 2, 1),
  _Course('legi_est',   'Estatística',                                   'EST',   'legi', 2, 1),
  _Course('legi_c',     'Contabilidade',                                 'C',     'legi', 2, 1),

// L.EGI — Year 2 - Semester 2
  _Course('legi_mf',    'Mecânica dos Fluidos',                          'MF',    'legi', 2, 2),
  _Course('legi_pf',    'Processos de Fabrico',                          'PF',    'legi', 2, 2),
  _Course('legi_m2',    'Mecânica II',                                   'M II',  'legi', 2, 2),
  _Course('legi_sa',    'Sensores e Atuadores',                          'SA',    'legi', 2, 2),
  _Course('legi_gf',    'Gestão Financeira',                             'GF',    'legi', 2, 2),

// L.EGI — Year 3 - Semester 1
  _Course('legi_tc',    'Transferência de Calor',                        'TC',    'legi', 3, 1),
  _Course('legi_slp',   'Sistemas Lógicos Programáveis',                 'SLP',   'legi', 3, 1),
  _Course('legi_io',    'Investigação Operacional',                      'IO',    'legi', 3, 1),
  _Course('legi_rm',    'Resistência dos Materiais',                     'RM',    'legi', 3, 1),
  _Course('legi_dac',   'Desenho Assistido por Computador',              'DAC',   'legi', 3, 1),

// L.EGI — Year 3 - Semester 2
  _Course('legi_go',    'Gestão de Operações',                           'GO',    'legi', 3, 2),
  _Course('legi_pegi',  'Projeto em Engenharia e Gestão Industrial',     'PEGI',  'legi', 3, 2),
  _Course('legi_oge',   'Organização e Gestão de Empresas',              'OGE',   'legi', 3, 2),
  _Course('legi_si',    'Sistemas de Informação',                        'SI',    'legi', 3, 2),

// L.EEC — Year 1 - Semester 1
  _Course('leec_am1',   'Análise Matemática 1',                         'AM1',   'leec', 1, 1),
  _Course('leec_alg',   'Álgebra',                                      'ALG',   'leec', 1, 1),
  _Course('leec_cir1',  'Circuitos 1',                                  'CIR1',  'leec', 1, 1),
  _Course('leec_prog',  'Programação',                                  'PROG',  'leec', 1, 1),
  _Course('leec_sd',    'Sistemas Digitais',                            'SD',    'leec', 1, 1),

// L.EEC — Year 1 - Semester 2
  _Course('leec_am2',   'Análise Matemática 2',                         'AM2',   'leec', 1, 2),
  _Course('leec_cir2',  'Circuitos 2',                                  'CIR2',  'leec', 1, 2),
  _Course('leec_eda',   'Estruturas de Dados e Algoritmos',             'EDA',   'leec', 1, 2),
  _Course('leec_mo',    'Mecânica e Ondas',                             'MO',    'leec', 1, 2),
  _Course('leec_pe',    'Probabilidades e Estatística',                 'PE',    'leec', 1, 2),

// L.EEC — Year 2 - Semester 1
  _Course('leec_emag',  'Eletromagnetismo',                             'EMAG',  'leec', 2, 1),
  _Course('leec_am3',   'Análise Matemática 3',                         'AM3',   'leec', 2, 1),
  _Course('leec_ss',    'Sinais e Sistemas',                            'SS',    'leec', 2, 1),
  _Course('leec_mn',    'Métodos Numéricos',                            'MN',    'leec', 2, 1),
  _Course('leec_ac',    'Arquitetura de Computadores',                  'AC',    'leec', 2, 1),

// L.EEC — Year 2 - Semester 2
  _Course('leec_cont',  'Controlo',                                     'CONT',  'leec', 2, 2),
  _Course('leec_tem',   'Termodinâmica e Estrutura da Matéria',         'TEM',   'leec', 2, 2),
  _Course('leec_oe',    'Ondas Eletromagnéticas',                       'OE',    'leec', 2, 2),
  _Course('leec_ele1',  'Eletrónica 1',                                 'ELE1',  'leec', 2, 2),
  _Course('leec_fme',   'Fundamentos de Máquinas Elétricas',            'FME',   'leec', 2, 2),

// L.EEC — Year 3 - Semester 1
  _Course('leec_io',    'Investigação Operacional',                     'IO',    'leec', 3, 1),
  _Course('leec_fps',   'Fundamentos de Processamento de Sinal',        'FPS',   'leec', 3, 1),
  _Course('leec_ft',    'Fundamentos de Telecomunicações',              'FT',    'leec', 3, 1),
  _Course('leec_ele2',  'Eletrónica 2',                                 'ELE2',  'leec', 3, 1),
  _Course('leec_see',   'Sistemas Elétricos de Energia',                'SEE',   'leec', 3, 1),

// L.EEC — Year 3 - Semester 2
  _Course('leec_pi',    'Projeto Integrador',                           'PI',    'leec', 3, 2),

// L.EM — Year 1 - Semester 1
  _Course('lem_oge',    'Organização e Gestão de Empresas',             'OGE',   'lem', 1, 1),
  _Course('lem_dt',     'Desenho Técnico',                              'DT',    'lem', 1, 1),
  _Course('lem_alga',   'Álgebra Linear e Geometria Analítica',         'ALGA',  'lem', 1, 1),
  _Course('lem_am1',    'Análise Matemática I',                         'AM I',  'lem', 1, 1),
  _Course('lem_cm',     'Ciência dos Materiais',                        'CM',    'lem', 1, 1),

// L.EM — Year 1 - Semester 2
  _Course('lem_t1',     'Termodinâmica I',                              'T I',   'lem', 1, 2),
  _Course('lem_pc1',    'Programação de Computadores I',                'PC I',  'lem', 1, 2),
  _Course('lem_m1',     'Mecânica I',                                   'M I',   'lem', 1, 2),
  _Course('lem_am2',    'Análise Matemática II',                        'AM II', 'lem', 1, 2),
  _Course('lem_dcm',    'Desenho de Construção Mecânica',               'DCM',   'lem', 1, 2),
  _Course('lem_iem',    'Introdução à Engenharia Mecânica',             'IEM',   'lem', 1, 2),

// L.EM — Year 2 - Semester 1
  _Course('lem_mm',     'Materiais Metálicos',                          'MM',    'lem', 2, 1),
  _Course('lem_m2',     'Mecânica II',                                  'M II',  'lem', 2, 1),
  _Course('lem_an',     'Análise Numérica',                             'A N',   'lem', 2, 1),
  _Course('lem_am3',    'Análise Matemática III',                       'AM III','lem', 2, 1),
  _Course('lem_t2',     'Termodinâmica II',                             'T II',  'lem', 2, 1),

// L.EM — Year 2 - Semester 2
  _Course('lem_msl',    'Mecânica dos Sólidos',                         'MSL',   'lem', 2, 2),
  _Course('lem_mf1',    'Mecânica dos Fluidos I',                       'MF I',  'lem', 2, 2),
  _Course('lem_mnm',    'Materiais Não-Metálicos',                      'MNM',   'lem', 2, 2),
  _Course('lem_e',      'Eletricidade',                                 'E',     'lem', 2, 2),
  _Course('lem_cfac',   'Conceção e Fabrico Assistidos por Computador', 'CFAC',  'lem', 2, 2),

// L.EM — Year 3 - Semester 1
  _Course('lem_est',    'Estatística',                                  'EST',   'lem', 3, 1),
  _Course('lem_shp',    'Sistemas Hidráulicos e Pneumáticos',           'SHP',   'lem', 3, 1),
  _Course('lem_me',     'Mecânica das Estruturas',                      'ME',    'lem', 3, 1),
  _Course('lem_mf2',    'Mecânica dos Fluidos II',                      'MF II', 'lem', 3, 1),
  _Course('lem_pf1',    'Processos de Fabrico I',                       'PF I',  'lem', 3, 1),

// L.EM — Year 3 - Semester 2
  _Course('lem_om',     'Órgãos de Máquinas',                           'OM',    'lem', 3, 2),
  _Course('lem_ai',     'Automação Industrial',                         'AI',    'lem', 3, 2),
  _Course('lem_tc',     'Transferência de Calor',                       'TC',    'lem', 3, 2),
  _Course('lem_pf2',    'Processos de Fabrico II',                      'PF II', 'lem', 3, 2),
  _Course('lem_pec',    'Projeto Experimental & Computacional',         'PEC',   'lem', 3, 2),

// L.EQ — Year 1 - Semester 1
  _Course('leq_ami',    'Análise Matemática I',                         'AMI',   'leq', 1, 1),
  _Course('leq_qoi',    'Química Orgânica I',                           'QOI',   'leq', 1, 1),
  _Course('leq_alg',    'Álgebra',                                      'ALG',   'leq', 1, 1),
  _Course('leq_ieq',    'Introdução à Engenharia Química',              'IEQ',   'leq', 1, 1),
  _Course('leq_qi',     'Química I',                                    'QI',    'leq', 1, 1),

// L.EQ — Year 1 - Semester 2
  _Course('leq_sct',    'Seminários em Competências Transversais',      'SCT',   'leq', 1, 2),
  _Course('leq_pmn',    'Programação e Métodos Numéricos',              'PMN',   'leq', 1, 2),
  _Course('leq_fi',     'Física I',                                     'FI',    'leq', 1, 2),
  _Course('leq_qii',    'Química II',                                   'QII',   'leq', 1, 2),
  _Course('leq_qoii',   'Química Orgânica II',                          'QOII',  'leq', 1, 2),
  _Course('leq_amii',   'Análise Matemática II',                        'AMII',  'leq', 1, 2),

// L.EQ — Year 2 - Semester 1
  _Course('leq_amiii',  'Análise Matemática III',                       'AMIII', 'leq', 2, 1),
  _Course('leq_fii',    'Física II',                                    'FII',   'leq', 2, 1),
  _Course('leq_mf',     'Mecânica de Fluidos',                          'MF',    'leq', 2, 1),
  _Course('leq_mia',    'Métodos Instrumentais de Análise',             'MIA',   'leq', 2, 1),
  _Course('leq_teri',   'Termodinâmica I',                              'TERI',  'leq', 2, 1),

// L.EQ — Year 2 - Semester 2
  _Course('leq_cem',    'Ciência e Engenharia dos Materiais',           'CEM',   'leq', 2, 2),
  _Course('leq_tc',     'Transferência de Calor',                       'TC',    'leq', 2, 2),
  _Course('leq_cb',     'Ciências Biológicas',                          'CB',    'leq', 2, 2),
  _Course('leq_meaeq',  'Métodos Estatísticos Aplicados à Engenharia Química', 'MEAEQ', 'leq', 2, 2),
  _Course('leq_terii',  'Termodinâmica II',                             'TERII', 'leq', 2, 2),

// L.EQ — Year 3 - Semester 1
  _Course('leq_ou',     'Operações Unitárias',                          'OU',    'leq', 3, 1),
  _Course('leq_eri',    'Engenharia das Reações I',                     'ERI',   'leq', 3, 1),
  _Course('leq_psi',    'Processos de Separação I',                     'PSI',   'leq', 3, 1),
  _Course('leq_peq',    'Projeto em Engenharia Química',                'PEQ',   'leq', 3, 1),
  _Course('leq_tm',     'Transferência de Massa',                       'TM',    'leq', 3, 1),

// L.EQ — Year 3 - Semester 2
  _Course('leq_erii',   'Engenharia das Reações II',                    'ERII',  'leq', 3, 2),
  _Course('leq_lft',    'Laboratórios de Fenómenos de Transporte',      'LFT',   'leq', 3, 2),
  _Course('leq_cep',    'Ciência e Engenharia de Polímeros',            'CEP',   'leq', 3, 2),
  _Course('leq_psii',   'Processos de Separação II',                    'PSII',  'leq', 3, 2),
  _Course('leq_qfs',    'Química-Física das Superfícies',               'QFS',   'leq', 3, 2),
  _Course('leq_aieq',   'Aplicações Informáticas para Engenharia Química', 'AIEQ', 'leq', 3, 2),
];

class UploadScreen extends StatefulWidget {
  final String userId;
  final VoidCallback? onUploadSuccess;

  const UploadScreen({
    super.key,
    required this.userId,
    this.onUploadSuccess,
  });

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();

  _Degree?  _selectedDegree;
  int?      _selectedYear;
  int?      _selectedSemester;
  _Course?  _selectedCourse;
  mt.MaterialType _selectedType = mt.MaterialType.pdf;

  PlatformFile? _pickedFile;

  bool _isUploading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  List<_Course> get _filteredCourses {
    if (_selectedDegree == null) return [];
    return _courses.where((c) {
      if (c.degreeId != _selectedDegree!.id) return false;
      if (_selectedYear != null && c.year != _selectedYear) return false;
      if (_selectedSemester != null && c.semester != _selectedSemester) return false;
      return true;
    }).toList();
  }

  List<int> get _availableYears {
    if (_selectedDegree == null) return [];
    return _courses
        .where((c) => c.degreeId == _selectedDegree!.id)
        .map((c) => c.year)
        .toSet()
        .toList()
      ..sort();
  }

  List<int> get _availableSemesters {
    if (_selectedDegree == null) return [];
    return _courses
        .where((c) =>
    c.degreeId == _selectedDegree!.id &&
        (_selectedYear == null || c.year == _selectedYear))
        .map((c) => c.semester)
        .toSet()
        .toList()
      ..sort();
  }

  void _onDegreeChanged(_Degree? d) {
    setState(() {
      _selectedDegree   = d;
      _selectedYear     = null;
      _selectedSemester = null;
      _selectedCourse   = null;
    });
  }


  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'pptx'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _pickedFile = result.files.first;
        final ext = _pickedFile!.extension?.toLowerCase();
        if (ext == 'pdf')  _selectedType = mt.MaterialType.pdf;
        if (ext == 'docx') _selectedType = mt.MaterialType.docx;
        if (ext == 'pptx') _selectedType = mt.MaterialType.slides;
      });
    }
  }

  Future<void> _upload() async {
    final title = _titleCtrl.text.trim();
    final desc  = _descCtrl.text.trim();

    if (title.isEmpty) { _snack('Adiciona um título.'); return; }
    if (_selectedDegree == null) { _snack('Seleciona uma licenciatura.'); return; }
    if (_selectedCourse == null) { _snack('Seleciona uma disciplina.'); return; }
    if (_pickedFile == null) { _snack('Seleciona um ficheiro.'); return; }

    setState(() => _isUploading = true);

    try {
      final courseId = _selectedDegree!.id;
      final courseName = _selectedDegree!.name;
      final subjectName = _selectedCourse!.name;

      final user = FirebaseAuth.instance.currentUser;
      String authorName = user?.displayName ?? '';
      if (authorName.isEmpty) {
        authorName = user?.email?.split('@').first ?? 'Anónimo';
      }

      final downloadUrl = await StorageService.uploadMaterialFile(
        platformFile: _pickedFile!,
        userId: widget.userId,
      );

      final material = StudyMaterial(
        id: 'mat_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        description: desc,
        fileURL: downloadUrl,
        type: _selectedType,
        unlockCost: 1,
        likeCount: 0,
        authorId: widget.userId,
        authorName: authorName,
        courseId: courseId,
        courseName: courseName,
        subjectName: subjectName,
      );

      await FirestoreService.saveMaterial(material);
      await FirestoreService.addCredits(widget.userId, 1);

      if (mounted) {
        _snack('Resumo submetido com sucesso!', color: const Color(0xFF2E7D32));
        _titleCtrl.clear();
        _descCtrl.clear();
        setState(() {
          _selectedDegree   = null;
          _selectedYear     = null;
          _selectedSemester = null;
          _selectedCourse   = null;
          _selectedType     = mt.MaterialType.pdf;
          _pickedFile       = null;
        });
        widget.onUploadSuccess?.call();
      }
    } catch (e, stack) {
      print('UPLOAD ERROR: $e');
      print('STACK: $stack');
      if (mounted) _snack('Erro: $e', color: Colors.red);
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _snack(String msg, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F5F5),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Partilhar Resumo',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  _card(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _field(
                        key: const Key('titleField'),
                        ctrl: _titleCtrl,
                        label: 'Título *',
                        icon: Icons.title,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Escreve tags e descreve o conteúdo do teu material para ser mais facilmente encontrado',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _field(
                        key: const Key('descriptionField'),
                        ctrl: _descCtrl,
                        label: 'Descrição / Tags',
                        icon: Icons.label_outline,
                        maxLines: 4,
                      ),
                    ],
                  )),

                  const SizedBox(height: 16),

                  _card(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Curso e Disciplina',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 14),

                      _dropdown<_Degree>(
                        key: const Key('degreeDropdown'),
                        label: 'Licenciatura *',
                        icon: Icons.school_outlined,
                        value: _selectedDegree,
                        items: _degrees,
                        itemLabel: (d) => d.name,
                        onChanged: _onDegreeChanged,
                      ),

                      if (_selectedDegree != null) ...[
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(
                            child: _dropdown<int>(
                              label: 'Ano',
                              icon: Icons.calendar_today_outlined,
                              value: _selectedYear,
                              items: _availableYears,
                              itemLabel: (y) => '${y}º ano',
                              onChanged: (y) => setState(() {
                                _selectedYear     = y;
                                _selectedSemester = null;
                                _selectedCourse   = null;
                              }),
                              nullable: true,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _dropdown<int>(
                              label: 'Semestre',
                              icon: Icons.access_time_outlined,
                              value: _selectedSemester,
                              items: _availableSemesters,
                              itemLabel: (s) => '${s}º sem.',
                              onChanged: (s) => setState(() {
                                _selectedSemester = s;
                                _selectedCourse   = null;
                              }),
                              nullable: true,
                            ),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        _filteredCourses.isEmpty
                            ? Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: const Row(children: [
                            Icon(Icons.info_outline, color: Colors.grey, size: 18),
                            SizedBox(width: 8),
                            Text('Nenhuma disciplina encontrada.',
                                style: TextStyle(color: Colors.grey)),
                          ]),
                        )
                            : _dropdown<_Course>(
                          key: const Key('courseDropdown'),
                          label: 'Disciplina *',
                          icon: Icons.menu_book_outlined,
                          value: _selectedCourse,
                          items: _filteredCourses,
                          itemLabel: (c) => '${c.code} — ${c.name}',
                          onChanged: (c) => setState(() => _selectedCourse = c),
                        ),
                      ],

                      if (_selectedCourse != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFB22222).withOpacity(0.07),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(children: [
                            const Icon(Icons.check_circle_outline,
                                color: Color(0xFFB22222), size: 16),
                            const SizedBox(width: 6),
                            Text(
                              '${_selectedDegree!.code}  ·  ${_selectedCourse!.year}º ano  ·  ${_selectedCourse!.semester}º semestre',
                              style: const TextStyle(
                                  color: Color(0xFFB22222), fontSize: 13),
                            ),
                          ]),
                        ),
                      ],
                    ],
                  )),

                  const SizedBox(height: 16),

                  _card(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ficheiro',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: _pickFile,
                        child: Container(
                          key: const Key('filePicker'),
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _pickedFile != null
                                  ? const Color(0xFFB22222)
                                  : Colors.grey.shade300,
                              width: _pickedFile != null ? 2 : 1,
                            ),
                          ),
                          child: _pickedFile == null
                              ? Column(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.upload_file,
                                size: 36, color: Colors.grey.shade400),
                            const SizedBox(height: 8),
                            const Text('Clica para selecionar ficheiro',
                                style: TextStyle(color: Colors.grey, fontSize: 14)),
                            const SizedBox(height: 4),
                            Text('PDF, DOCX ou PPTX',
                                style: TextStyle(
                                    color: Colors.grey.shade400, fontSize: 12)),
                          ])
                              : Row(children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFB22222).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.insert_drive_file,
                                  color: Color(0xFFB22222)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_pickedFile!.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14),
                                        overflow: TextOverflow.ellipsis),
                                    Text(
                                      '${(_pickedFile!.size / 1024).toStringAsFixed(1)} KB · ${_pickedFile!.extension?.toUpperCase()}',
                                      style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 12),
                                    ),
                                  ]),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.grey),
                              onPressed: () => setState(() => _pickedFile = null),
                            ),
                          ]),
                        ),
                      ),
                    ],
                  )),

                  const SizedBox(height: 16),

                  _card(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Tipo de material',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 12),
                      Row(
                        children: mt.MaterialType.values.map((t) {
                          final selected = _selectedType == t;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedType = t),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0xFFB22222)
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFFB22222)
                                        : Colors.grey.shade300,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    t.displayName,
                                    style: TextStyle(
                                      color: selected ? Colors.white : Colors.grey,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  )),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      key: const Key('uploadButton'),
                      onPressed: _isUploading ? null : _upload,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB22222),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: _isUploading
                          ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.cloud_upload_outlined),
                      label: Text(
                        _isUploading ? 'A enviar...' : 'Partilhar Resumo',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: const Color(0xFFB22222),
      padding: const EdgeInsets.only(top: 48, left: 16, right: 16, bottom: 16),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: const Center(
            child: Text('U',
                style: TextStyle(color: Color(0xFFB22222),
                    fontWeight: FontWeight.bold, fontSize: 18)),
          ),
        ),
        const SizedBox(width: 10),
        const Text('UniVault',
            style: TextStyle(
                color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _card(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.07),
              blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: child,
    );
  }

  Widget _field({
    Key? key,
    required TextEditingController ctrl,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      key: key,
      controller: ctrl,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFB22222)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFB22222), width: 2),
        ),
      ),
    );
  }

  Widget _dropdown<T>({
    Key? key,
    required String label,
    required IconData icon,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
    required void Function(T?) onChanged,
    bool nullable = false,
  }) {
    return DropdownButtonFormField<T>(
      key: key,
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFB22222)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFB22222), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      hint: Text(label.replaceAll(' *', ''),
          style: const TextStyle(color: Colors.grey)),
      items: [
        if (nullable)
          DropdownMenuItem<T>(
              value: null,
              child: const Text('Todos', style: TextStyle(color: Colors.grey))),
        ...items.map((item) => DropdownMenuItem<T>(
          value: item,
          child: Text(itemLabel(item),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14)),
        )),
      ],
      onChanged: onChanged,
    );
  }
}