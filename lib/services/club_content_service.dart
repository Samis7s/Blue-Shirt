import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'federation_content_service.dart';

class ClubContentService {
  final SupabaseClient _client;

  ClubContentService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Stream<ClubPublicContent> watchContent({
    required String clubId,
    required String fallbackTitle,
  }) {
    return Stream<Object?>.periodic(const Duration(seconds: 5))
        .startWith(null)
        .asyncMap(
          (_) => getContent(clubId: clubId, fallbackTitle: fallbackTitle),
        );
  }

  Future<ClubPublicContent> getContent({
    required String clubId,
    required String fallbackTitle,
  }) async {
    final content = await _client
        .from('club_content')
        .select()
        .eq('club_id', clubId)
        .maybeSingle();
    final gallery = await _client
        .from('gallery_images')
        .select()
        .eq('owner_type', 'club')
        .eq('club_id', clubId)
        .order('sort_order');
    final socials = await _client
        .from('social_links')
        .select()
        .eq('owner_type', 'club')
        .eq('club_id', clubId);

    return ClubPublicContent.fromSupabase(
      content: content,
      gallery: gallery,
      socials: socials,
      fallbackTitle: fallbackTitle,
      publicUrlForPath: _publicUrlForPath,
    );
  }

  Future<void> saveContent({
    required String clubId,
    required String description,
    required String? membershipImageUrl,
    required List<FederationGalleryImage> galleryImages,
    required FederationContactInfo contact,
    required Map<String, FederationSocialLink> socials,
  }) async {
    await _client.from('club_content').upsert({
      'club_id': clubId,
      'description': description.trim(),
      'membership_image_path': _storagePathFromUrl(membershipImageUrl),
      ...contact.toSupabaseColumns(),
      'updated_by': _client.auth.currentUser?.id,
    });

    await _client
        .from('social_links')
        .delete()
        .eq('owner_type', 'club')
        .eq('club_id', clubId);
    await _client
        .from('gallery_images')
        .delete()
        .eq('owner_type', 'club')
        .eq('club_id', clubId);

    final socialRows = socials.entries.map((entry) {
      return {
        'owner_type': 'club',
        'club_id': clubId,
        'platform': entry.key,
        'enabled': entry.value.enabled,
        'url': entry.value.url.trim(),
      };
    }).toList();
    if (socialRows.isNotEmpty) {
      await _client.from('social_links').insert(socialRows);
    }

    final galleryRows = <Map<String, dynamic>>[];
    for (var i = 0; i < galleryImages.length; i++) {
      final image = galleryImages[i];
      final path = _storagePathFromUrl(image.url);
      if (path == null || path.isEmpty) continue;
      galleryRows.add({
        'owner_type': 'club',
        'club_id': clubId,
        'title': image.title.trim(),
        'storage_path': path,
        'sort_order': i,
      });
    }
    if (galleryRows.isNotEmpty) {
      await _client.from('gallery_images').insert(galleryRows);
    }
  }

  Future<String> uploadImage({
    required String clubId,
    required String folder,
    required PlatformFile file,
  }) async {
    final bytes = file.bytes;
    if (bytes == null) {
      throw const ClubContentException('تعذر قراءة الصورة المختارة');
    }

    final extension = _extensionFor(file.name);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final path = 'clubs/$clubId/$folder/$timestamp$extension';

    await _client.storage
        .from('organization-media')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: _contentTypeFor(extension),
            upsert: true,
          ),
        );
    return _publicUrlForPath(path);
  }

  String _publicUrlForPath(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return _client.storage.from('organization-media').getPublicUrl(path);
  }

  String? _storagePathFromUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final marker = '/storage/v1/object/public/organization-media/';
    final index = text.indexOf(marker);
    if (index == -1) return text;
    return Uri.decodeFull(text.substring(index + marker.length));
  }

  String _extensionFor(String fileName) {
    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex == -1) return '.png';
    return fileName.substring(dotIndex).toLowerCase();
  }

  String _contentTypeFor(String extension) {
    return switch (extension) {
      '.jpg' || '.jpeg' => 'image/jpeg',
      '.webp' => 'image/webp',
      _ => 'image/png',
    };
  }
}

class ClubPublicContent {
  final String description;
  final String? membershipImageUrl;
  final List<FederationGalleryImage> galleryImages;
  final FederationContactInfo contact;
  final Map<String, FederationSocialLink> socials;

  const ClubPublicContent({
    required this.description,
    required this.membershipImageUrl,
    required this.galleryImages,
    required this.contact,
    required this.socials,
  });

  factory ClubPublicContent.defaults(String fallbackTitle) {
    return ClubPublicContent(
      description:
          'صفحة $fallbackTitle مهيأة لعرض بيانات النادي وشعاره وأخباره ومعلومات التواصل الخاصة به لاحقاً.',
      membershipImageUrl: null,
      galleryImages: const [],
      contact: const FederationContactInfo(),
      socials: defaultFederationSocials,
    );
  }

  factory ClubPublicContent.fromSupabase({
    required Map<String, dynamic>? content,
    required List<dynamic> gallery,
    required List<dynamic> socials,
    required String fallbackTitle,
    required String Function(String path) publicUrlForPath,
  }) {
    if (content == null && gallery.isEmpty && socials.isEmpty) {
      return ClubPublicContent.defaults(fallbackTitle);
    }

    final membershipPath = _nullableString(content?['membership_image_path']);
    return ClubPublicContent(
      description: content?['description']?.toString().trim().isNotEmpty == true
          ? content!['description'].toString()
          : ClubPublicContent.defaults(fallbackTitle).description,
      membershipImageUrl: membershipPath == null
          ? null
          : publicUrlForPath(membershipPath),
      galleryImages: gallery
          .whereType<Map>()
          .map(
            (item) => FederationGalleryImage.fromSupabase(
              item,
              publicUrlForPath: publicUrlForPath,
            ),
          )
          .where((image) => image.url.isNotEmpty)
          .toList(),
      contact: content == null
          ? const FederationContactInfo()
          : FederationContactInfo.fromSupabase(content),
      socials: _socialsFromRows(socials),
    );
  }
}

Map<String, FederationSocialLink> _socialsFromRows(dynamic rows) {
  final result = Map<String, FederationSocialLink>.from(
    defaultFederationSocials,
  );

  if (rows is List) {
    for (final row in rows.whereType<Map>()) {
      final platform = row['platform']?.toString() ?? '';
      if (!federationSocialLabels.containsKey(platform)) continue;
      result[platform] = FederationSocialLink(
        enabled: row['enabled'] == true,
        url: row['url']?.toString() ?? '',
      );
    }
  }

  return result;
}

String? _nullableString(dynamic value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? null : text;
}

class ClubContentException implements Exception {
  final String message;

  const ClubContentException(this.message);

  @override
  String toString() => message;
}

extension _StartWith<T> on Stream<T> {
  Stream<T> startWith(T value) async* {
    yield value;
    yield* this;
  }
}
