import 'package:flutter/material.dart';

class ProfileCardFixed extends StatelessWidget {
  final String apiBaseUrl; // e.g. "https://beautyleap.onrender.com"  (NO trailing slash)
  final Map<String, dynamic> profile; // the raw GET /api/profile response
  final VoidCallback? onShare;
  final VoidCallback? onEdit;
  final VoidCallback? onBack;

  const ProfileCardFixed({
    super.key,
    required this.apiBaseUrl,
    required this.profile,
    this.onShare,
    this.onEdit,
    this.onBack,
  });

  String? _fullUrl(dynamic path) {
    if (path == null) return null;
    final p = path.toString().trim();
    if (p.isEmpty) return null;
    if (p.startsWith('http://') || p.startsWith('https://')) return p;
    final base = apiBaseUrl.endsWith('/') ? apiBaseUrl.substring(0, apiBaseUrl.length - 1) : apiBaseUrl;
    final rel = p.startsWith('/') ? p : '/$p';
    return '$base$rel';
  }

  @override
  Widget build(BuildContext context) {
    final profileImageUrl = _fullUrl(profile['profileImage'] ?? profile['avatar'] ?? profile['image']);
    final bannerImageUrl = _fullUrl(profile['bannerImage'] ?? profile['banner']);
    final name = profile['name']?.toString() ?? '';
    final email = profile['email']?.toString() ?? '';
    final phone = profile['phone']?.toString() ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    // ---- DEBUG logging ----
    // ignore: avoid_print
    print('[ProfileCardFixed] raw profile map: $profile');
    // ignore: avoid_print
    print('[ProfileCardFixed] profileImage raw="${profile['profileImage']}" resolved="$profileImageUrl"');
    // ignore: avoid_print
    print('[ProfileCardFixed] bannerImage raw="${profile['bannerImage']}" resolved="$bannerImageUrl"');

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF752FED), Color(0xFF9125BF)],
        ),
        // ---- BANNER IMAGE behind the gradient ----
        image: bannerImageUrl != null
            ? DecorationImage(
                image: NetworkImage(bannerImageUrl),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.deepPurple.withOpacity(0.45), BlendMode.darken),
                onError: (exception, stackTrace) {
                  // ignore: avoid_print
                  print('[ProfileCardFixed] BANNER FAILED TO LOAD: $exception');
                },
              )
            : null,
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Column(
        children: [
          // ---- BACK BUTTON ----
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: onBack ?? () => Navigator.maybePop(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.chevron_left,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // ---- PROFILE IMAGE (circle avatar) ----
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.6), width: 2),
              color: Colors.white.withOpacity(0.15),
            ),
            child: ClipOval(
              child: profileImageUrl != null
                  ? Image.network(
                      profileImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        // ignore: avoid_print
                        print('[ProfileCardFixed] PROFILE IMAGE FAILED TO LOAD: $error');
                        return _initialsAvatar(initial);
                      },
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          ),
                        );
                      },
                    )
                  : _initialsAvatar(initial),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            name,
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(email, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13)),
          Text(phone, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13)),
          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            children: [
              if ((profile['businessName'] ?? '').toString().isNotEmpty) _tagChip(profile['businessName']),
              if ((profile['location'] ?? '').toString().isNotEmpty) _tagChip(profile['location']),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onShare,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withOpacity(0.6)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  icon: const Icon(Icons.share, size: 18),
                  label: const Text('Share'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withOpacity(0.6)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Edit'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _initialsAvatar(String initial) {
    return Container(
      color: Colors.white.withOpacity(0.2),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _tagChip(dynamic text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
      ),
      child: Text(
        text.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
