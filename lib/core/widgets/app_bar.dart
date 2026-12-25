// شريط عنوان مشترك مع زر رجوع قابل للتخصيص.
import 'package:material_ui/material_ui.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.actions,
    this.showBackButton = true,
    this.onBack,
    this.titleDirection,
  });
  final String title;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBack;
  final TextDirection? titleDirection;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: SizedBox(
      width: double.infinity,
      child: Text(
        title,
        textDirection: titleDirection,
        textAlign: TextAlign.start,
      ),
    ),
    automaticallyImplyLeading: showBackButton,
    leading: onBack == null || !showBackButton
        ? null
        : BackButton(onPressed: onBack),
    actions: actions,
    centerTitle: false,
  );
}
