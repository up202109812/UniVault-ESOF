class CourseData {
  final String id;
  final String name;
  final String code;
  const CourseData(this.id, this.name, this.code);
}

const List<CourseData> availableDegrees = [
  CourseData('leic', 'L.EIC — Eng. Informática e Computação', 'L.EIC'),
  CourseData('lec', 'L.EC — Eng. Civil', 'L.EC'),
  CourseData('lem', 'L.EM — Eng. Mecânica', 'L.EM'),
  CourseData('lee', 'L.EE — Eng. Electrotécnica e Computadores', 'L.EE'),
  CourseData('leq', 'L.EQ — Eng. Química', 'L.EQ'),
  CourseData('leb', 'L.EB — Bioengenharia', 'L.EB'),
  CourseData('lemat', 'L.EMat — Eng. de Materiais', 'L.EMat'),
  CourseData('legi', 'L.EGI — Eng. e Gestão Industrial', 'L.EGI'),
  CourseData('leea', 'L.EEA — Eng. Aeroespacial', 'L.EEA'),
  CourseData('lea', 'L.EA — Eng. do Ambiente', 'L.EA'),
  CourseData('lemg', 'L.EMG — Eng. de Minas e Geo-Ambiente', 'L.EMG'),
];
