import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:pharoh_lense/core/service/artifact_repository.dart';
import 'package:pharoh_lense/core/service/recognizer.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/repository/profile_repository.dart';

class ScanOutput {
  const ScanOutput({
    required this.photoPath,
    required this.matches,
  });

  final String photoPath;
  final List<RecMatch> matches;
}

abstract class ScannerRepository {
  Future<void> initialize();
  Future<ScanOutput?> pickAndRecognize(ImageSource source);
  Map<String, dynamic>? getArtifactById(int id);
  void dispose();
}

class LocalScannerRepository implements ScannerRepository {
  LocalScannerRepository({
    ProfileRepository? profileRepository,
    Recognizer? recognizer,
    ImagePicker? picker,
  })  : _profileRepository = profileRepository,
        _recognizer = recognizer ?? Recognizer(),
        _picker = picker ?? ImagePicker();

  final ProfileRepository? _profileRepository;
  final Recognizer _recognizer;
  final ImagePicker _picker;
  bool _ready = false;

  @override
  Future<void> initialize() async {
    if (_ready) return;
    await ArtifactRepository.load();
    await _recognizer.load();
    _ready = true;
  }

  @override
  Future<ScanOutput?> pickAndRecognize(ImageSource source) async {
    if (!_ready) {
      await initialize();
    }

    final xFile = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 90,
    );
    if (xFile == null) return null;

    final file = File(xFile.path);
    final embedding = await _recognizer.embed(file);
    final matches = _recognizer.match(embedding);

    if (matches.isNotEmpty) {
      try {
        await _profileRepository?.incrementScannedArtifacts();
      } catch (_) {
        // Non-blocking stat update.
      }
    }

    return ScanOutput(photoPath: file.path, matches: matches);
  }

  @override
  Map<String, dynamic>? getArtifactById(int id) => ArtifactRepository.byId(id);

  @override
  void dispose() {
    if (_ready) {
      _recognizer.dispose();
      _ready = false;
    }
  }
}
