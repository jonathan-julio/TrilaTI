import 'emphasis.dart';

enum AcademicStatus { enrolled, completed }

bool isNamedCurriculumCourse(String name) =>
    name != 'Componente Curricular Optativo' &&
    name != 'Optativa de Computação';

class AcademicProgress {
  AcademicProgress(this.emphasis, this.statuses);

  final Emphasis emphasis;
  final Map<String, AcademicStatus> statuses;

  Set<String> get courses => {
    for (final semester in emphasis.semesters)
      for (final name in semester)
        if (isNamedCurriculumCourse(name)) name,
  };

  AcademicStatus? statusFor(String name) => statuses[name];

  int get completed =>
      courses.where((name) => statusFor(name) == AcademicStatus.completed).length;

  int get enrolled =>
      courses.where((name) => statusFor(name) == AcademicStatus.enrolled).length;

  int get total => courses.length;
  double get fraction => total == 0 ? 0 : completed / total;
  int get percentage => (fraction * 100).round();
}
