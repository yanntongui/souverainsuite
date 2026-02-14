import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:souverainsuite_portal_frontend/theme/app_theme.dart';

class AppCard extends StatelessWidget {
  final String name;
  final String description;
  final String icon;
  final String url;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.name,
    required this.description,
    required this.icon,
    required this.url,
    this.onTap,
  });

  IconData get _iconData {
    const iconMap = {
      'cloud': Icons.cloud,
      'description': Icons.description,
      'email': Icons.email,
      'chat': Icons.chat,
      'videocam': Icons.videocam,
      'assignment': Icons.assignment,
      'storage': Icons.storage,
      'apps': Icons.apps,
      'menu_book': Icons.menu_book,
      'psychology': Icons.psychology,
      'how_to_vote': Icons.how_to_vote,
      'fact_check': Icons.fact_check,
    };
    return iconMap[icon] ?? Icons.apps;
  }

  Color get _categoryColor {
    if (name.toLowerCase().contains('ia') || name.toLowerCase().contains('assistant')) {
      return const Color(0xFF805AD5);
    }
    if (name.toLowerCase().contains('chat') || name.toLowerCase().contains('messagerie')) {
      return const Color(0xFF3182CE);
    }
    if (name.toLowerCase().contains('cloud') || name.toLowerCase().contains('bureau')) {
      return const Color(0xFF38A169);
    }
    return AppTheme.primaryColor;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap ?? () async {
          if (url.isNotEmpty) {
            final uri = Uri.parse(url);
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _categoryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _iconData,
                  color: _categoryColor,
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
