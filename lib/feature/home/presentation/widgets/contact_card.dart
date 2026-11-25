
import 'package:flutter/material.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.imageUrl,
    this.onTap,
    this.onVoiceCall,
  });

  final String name;
  final String subtitle;
  final String imageUrl;
  final VoidCallback? onTap;
  final VoidCallback? onVoiceCall;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 5,
      ),
      leading: CircleAvatar(
        radius: 27,
        backgroundColor: Colors.grey.shade200,
        backgroundImage:
        imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
        child: imageUrl.isEmpty
            ? const Icon(Icons.person, color: Colors.grey)
            : null,
      ),
      title: Text(
        name,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 13,
          color: Colors.grey.shade600,
        ),
      ),
      trailing: IconButton(
        onPressed: onVoiceCall,
        icon: const Icon(Icons.call_outlined),
        color: Colors.green,
        tooltip: 'Voice call',
      ),
    );
  }
}
