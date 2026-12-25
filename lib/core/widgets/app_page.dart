// هيكل شاشة مشترك يربط AppHeader ومحتوى الشاشة.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/widgets/app_bar.dart';

class AppPage extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? bottomNavigationBar;
  final bool showBackButton;
  const AppPage({
    super.key,
    required this.title,
    required this.child,
    this.bottomNavigationBar,
    this.showBackButton = true,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppHeader(
      title: title,
      showBackButton: showBackButton,
      onBack: () => Navigator.maybePop(context),
    ),
    body: SafeArea(child: child),
    bottomNavigationBar: bottomNavigationBar,
  );
}
