import 'package:material_ui/material_ui.dart';

class ExperienceThumbnail extends StatelessWidget {
  const ExperienceThumbnail({required this.url, this.size = 48, super.key});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    const placeholder = Center(child: Icon(Icons.work_outline));
    return SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: url.isEmpty
            ? placeholder
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}
