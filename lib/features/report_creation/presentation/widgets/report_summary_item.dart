import 'package:material_ui/material_ui.dart';

class ReportSummaryItem extends StatelessWidget {
  const ReportSummaryItem(this.title, this.value, {super.key});
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(title: Text(title,
      style: Theme.of(context).textTheme.titleMedium), subtitle: Text(value)),
  );
}
