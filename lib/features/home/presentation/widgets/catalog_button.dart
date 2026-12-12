import 'package:flutter/material.dart';

class CatalogButton extends StatelessWidget {
  const CatalogButton({
    super.key,
    required this.disciplineCount,
    required this.professorCount,
    required this.onTap,
  });

  final int disciplineCount;
  final int professorCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: const Color(0xFF0D203A),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ver catálogo completo',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$disciplineCount disciplinas · $professorCount professores',
                    style: const TextStyle(
                      color: Color(0xFF9BAAC2),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white, size: 25),
          ],
        ),
      ),
    ),
  );
}
