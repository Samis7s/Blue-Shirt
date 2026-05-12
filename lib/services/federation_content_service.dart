import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../pages/federations/federation_data.dart';

class FederationContentService {
  final SupabaseClient _client;

  FederationContentService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Stream<FederationPublicContent> watchContent(Federation federation) {
    return Stream<Object?>.periodic(
      const Duration(seconds: 5),
    ).startWith(null).asyncMap((_) => getContent(federation));
  }

  Future<FederationPublicContent> getContent(Federation federation) async {
    final content = await _client
        .from('federation_content')
        .select()
        .eq('federation_id', federation.id)
        .maybeSingle();
    final gallery = await _client
        .from('gallery_images')
        .select()
        .eq('owner_type', 'federation')
        .eq('federation_id', federation.id)
        .order('sort_order');
    final socials = await _client
        .from('social_links')
        .select()
        .eq('owner_type', 'federation')
        .eq('federation_id', federation.id);

    return FederationPublicContent.fromSupabase(
      content: content,
      gallery: gallery,
      socials: socials,
      fallback: federation,
      publicUrlForPath: _publicUrlForPath,
    );
  }

  Future<void> saveContent({
    required String federationId,
    required String description,
    required String? membershipImageUrl,
    required List<FederationGalleryImage> galleryImages,
    required FederationContactInfo contact,
    required Map<String, FederationSocialLink> socials,
  }) async {
    await _client.from('federation_content').upsert({
      'federation_id': federationId,
      'description': description.trim(),
      'membership_image_path': _storagePathFromUrl(membershipImageUrl),
      ...contact.toSupabaseColumns(),
      'updated_by': _client.auth.currentUser?.id,
    });

    await _client
        .from('social_links')
        .delete()
        .eq('owner_type', 'federation')
        .eq('federation_id', federationId);
    await _client
        .from('gallery_images')
        .delete()
        .eq('owner_type', 'federation')
        .eq('federation_id', federationId);

    final socialRows = socials.entries.map((entry) {
      return {
        'owner_type': 'federation',
        'federation_id': federationId,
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
        'owner_type': 'federation',
        'federation_id': federationId,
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
    required String federationId,
    required String folder,
    required PlatformFile file,
  }) async {
    final bytes = file.bytes;
    if (bytes == null) {
      throw const FederationContentException('تعذر قراءة الصورة المختارة');
    }

    final extension = _extensionFor(file.name);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final path = 'federations/$federationId/$folder/$timestamp$extension';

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

class FederationPublicContent {
  final String description;
  final String? membershipImageUrl;
  final List<FederationGalleryImage> galleryImages;
  final FederationContactInfo contact;
  final Map<String, FederationSocialLink> socials;

  const FederationPublicContent({
    required this.description,
    required this.membershipImageUrl,
    required this.galleryImages,
    required this.contact,
    required this.socials,
  });

  factory FederationPublicContent.defaults(Federation fallback) {
    return FederationPublicContent(
      description: fallback.description,
      membershipImageUrl: null,
      galleryImages: const [],
      contact: const FederationContactInfo(),
      socials: defaultFederationSocials,
    );
  }

  factory FederationPublicContent.fromSupabase({
    required Map<String, dynamic>? content,
    required List<dynamic> gallery,
    required List<dynamic> socials,
    required Federation fallback,
    required String Function(String path) publicUrlForPath,
  }) {
    if (content == null && gallery.isEmpty && socials.isEmpty) {
      return FederationPublicContent.defaults(fallback);
    }

    final membershipPath = _nullableString(content?['membership_image_path']);
    return FederationPublicContent(
      description: content?['description']?.toString().trim().isNotEmpty == true
          ? content!['description'].toString()
          : fallback.description,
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

class FederationGalleryImage {
  final String url;
  final String title;

  const FederationGalleryImage({required this.url, this.title = ''});

  factory FederationGalleryImage.fromSupabase(
    Map<dynamic, dynamic> data, {
    required String Function(String path) publicUrlForPath,
  }) {
    final path = data['storage_path']?.toString() ?? '';
    return FederationGalleryImage(
      url: path.isEmpty ? '' : publicUrlForPath(path),
      title: data['title']?.toString() ?? '',
    );
  }
}

class FederationContactInfo {
  final String website;
  final String email;
  final String phone;
  final String fax;
  final String address;

  const FederationContactInfo({
    this.website = '',
    this.email = '',
    this.phone = '',
    this.fax = '',
    this.address = '',
  });

  factory FederationContactInfo.fromSupabase(Map<dynamic, dynamic> data) {
    return FederationContactInfo(
      website: data['website']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      fax: data['fax']?.toString() ?? '',
      address: data['address']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toSupabaseColumns() {
    return {
      'website': website.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'fax': fax.trim(),
      'address': address.trim(),
    };
  }
}

class FederationSocialLink {
  final bool enabled;
  final String url;

  const FederationSocialLink({this.enabled = false, this.url = ''});
}

const federationSocialLabels = {
  'instagram': 'إنستغرام',
  'x': 'إكس',
  'tiktok': 'تيك توك',
  'youtube': 'يوتيوب',
  'snapchat': 'سناب شات',
  'whatsapp': 'واتساب',
};

const defaultFederationSocials = {
  'instagram': FederationSocialLink(),
  'x': FederationSocialLink(),
  'tiktok': FederationSocialLink(),
  'youtube': FederationSocialLink(),
  'snapchat': FederationSocialLink(),
  'whatsapp': FederationSocialLink(),
};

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

class FederationContentException implements Exception {
  final String message;

  const FederationContentException(this.message);

  @override
  String toString() => message;
}

extension _StartWith<T> on Stream<T> {
  Stream<T> startWith(T value) async* {
    yield value;
    yield* this;
  }
}
