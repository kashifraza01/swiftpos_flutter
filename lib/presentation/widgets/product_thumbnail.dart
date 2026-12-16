import 'package:material_ui/material_ui.dart';

class ProductThumbnail extends StatelessWidget {
  final String imageUrl;
  final String category;
  final double height;
  final double width;
  final double radius;

  const ProductThumbnail({
    super.key,
    required this.imageUrl,
    required this.category,
    this.height = 76,
    this.width = double.infinity,
    this.radius = 12,
  });

  IconData _categoryIcon() {
    switch (category) {
      case 'Electronics':
        return Icons.devices_other_rounded;
      case 'Accessories':
        return Icons.headphones_rounded;
      case 'Beverages':
        return Icons.local_cafe_rounded;
      case 'Smart Home':
        return Icons.lightbulb_outline_rounded;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  List<Color> _categoryGradient() {
    switch (category) {
      case 'Electronics':
        return const [Color(0xFFE0E7FF), Color(0xFFC7D2FE)];
      case 'Accessories':
        return const [Color(0xFFD1FAE5), Color(0xFFA7F3D0)];
      case 'Beverages':
        return const [Color(0xFFFEF3C7), Color(0xFFFDE68A)];
      case 'Smart Home':
        return const [Color(0xFFF3E8FF), Color(0xFFE9D5FF)];
      default:
        return const [Color(0xFFE2E8F0), Color(0xFFCBD5E1)];
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: width,
        child: imageUrl.isEmpty
            ? _buildFallback()
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return _buildFallback();
                },
                errorBuilder: (context, error, stackTrace) => _buildFallback(),
              ),
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _categoryGradient(),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        _categoryIcon(),
        size: height * 0.42,
        color: const Color(0xFF1E293B),
      ),
    );
  }
}
