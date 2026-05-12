import 'dart:typed_data';

class RegistrationFile {
  final String name;
  final Uint8List bytes;

  const RegistrationFile({required this.name, required this.bytes});
}

class NamedRegistrationFile {
  final String title;
  final RegistrationFile file;

  const NamedRegistrationFile({required this.title, required this.file});
}

class PlayerRegistrationFiles {
  final Map<String, RegistrationFile?> singleFiles;
  final List<NamedRegistrationFile> certificates;
  final List<NamedRegistrationFile> medicalReports;

  const PlayerRegistrationFiles({
    this.singleFiles = const {},
    this.certificates = const [],
    this.medicalReports = const [],
  });

  RegistrationFile? operator [](String key) => singleFiles[key];
}
