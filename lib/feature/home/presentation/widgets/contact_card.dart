
import 'package:flutter/material.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.imageUrl,
    this.onTap,
    this.onVoiceCall,
    this.onVideoCall,
  });

  final String name;
  final String subtitle;
  final String imageUrl;
  final VoidCallback? onTap;
  final VoidCallback? onVoiceCall;
  final VoidCallback? onVideoCall;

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
        backgroundImage: NetworkImage(imageUrl),
        onBackgroundImageError: (_, __) {},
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
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onVoiceCall,
            icon: const Icon(Icons.call_outlined),
            color: Colors.green,
            tooltip: 'Voice call',
          ),
          IconButton(
            onPressed: onVideoCall,
            icon: const Icon(Icons.videocam_outlined),
            color: Colors.blue,
            tooltip: 'Video call',
          ),
        ],
      ),
    );
  }
}
