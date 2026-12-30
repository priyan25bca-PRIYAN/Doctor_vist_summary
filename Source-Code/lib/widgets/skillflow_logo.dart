import 'package:material_ui/material_ui.dart';

class SkillFlowLogo extends StatelessWidget {
  const SkillFlowLogo({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/skillflow_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
