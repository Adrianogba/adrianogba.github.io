import '../models/skill_model.dart';

class SkillService {
  /// Retorna uma lista de habilidades agrupadas por categoria
  Future<Map<String, List<SkillModel>>> getSkillsByCategory() async {
    // Agrupadas por área, na mesma ordem da seção Stack do Início. A
    // categoria é a chave do título do grupo (skillGroup_<categoria>).
    final List<SkillModel> allSkills = [
      SkillModel(name: 'Flutter', proficiency: 1.00, category: 'mobile'),
      SkillModel(name: 'Dart', proficiency: 0.99, category: 'mobile'),
      SkillModel(name: 'Android', proficiency: 0.98, category: 'mobile'),
      SkillModel(name: 'Kotlin', proficiency: 0.97, category: 'mobile'),
      SkillModel(name: 'Compose Multiplatform', proficiency: 0.96, category: 'mobile'),
      SkillModel(name: 'iOS', proficiency: 0.95, category: 'mobile'),
      SkillModel(name: 'Swift', proficiency: 0.94, category: 'mobile'),
      SkillModel(name: 'SwiftUI', proficiency: 0.93, category: 'mobile'),
      SkillModel(name: 'Go', proficiency: 1.00, category: 'backend'),
      SkillModel(name: 'Spring', proficiency: 0.99, category: 'backend'),
      SkillModel(name: 'Java', proficiency: 0.98, category: 'backend'),
      SkillModel(name: 'Node.js', proficiency: 0.97, category: 'backend'),
      SkillModel(name: 'Python', proficiency: 0.96, category: 'backend'),
      SkillModel(name: 'PostgreSQL', proficiency: 0.95, category: 'backend'),
      SkillModel(name: 'MySQL', proficiency: 0.94, category: 'backend'),
      SkillModel(name: 'Firebase', proficiency: 0.93, category: 'backend'),
      SkillModel(name: 'TypeScript', proficiency: 1.00, category: 'web'),
      SkillModel(name: 'JavaScript', proficiency: 0.99, category: 'web'),
      SkillModel(name: 'React', proficiency: 0.98, category: 'web'),
      SkillModel(name: 'Vue', proficiency: 0.97, category: 'web'),
      SkillModel(name: 'Docker', proficiency: 1.00, category: 'infra'),
      SkillModel(name: 'GitHub Actions', proficiency: 0.99, category: 'infra'),
      SkillModel(name: 'Grafana', proficiency: 0.98, category: 'infra'),
      SkillModel(name: 'Git', proficiency: 0.97, category: 'infra'),
      SkillModel(name: 'DevSecOps', proficiency: 0.96, category: 'infra'),
      SkillModel(name: 'Scrum', proficiency: 1.00, category: 'practices'),
      SkillModel(name: 'Kanban', proficiency: 0.99, category: 'practices'),
      SkillModel(name: 'TDD', proficiency: 0.98, category: 'practices'),
    ];

    // Agrupar habilidades por categoria
    final Map<String, List<SkillModel>> skillsByCategory = {};

    for (final skill in allSkills) {
      if (!skillsByCategory.containsKey(skill.category)) {
        skillsByCategory[skill.category] = [];
      }

      skillsByCategory[skill.category]!.add(skill);
    }

    return skillsByCategory;
  }

  /// Retorna uma lista de todas as habilidades
  Future<List<SkillModel>> getAllSkills() async {
    final Map<String, List<SkillModel>> skillsByCategory = await getSkillsByCategory();

    final List<SkillModel> allSkills = [];

    for (final category in skillsByCategory.keys) {
      allSkills.addAll(skillsByCategory[category]!);
    }

    return allSkills;
  }
}
