import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/service/artifact_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/cubit/info_state.dart';

class InfoCubit extends Cubit<InfoState> {
  InfoCubit({Map<String, dynamic>? Function(int id)? lookupArtifact})
      : _lookupArtifact = lookupArtifact ?? ArtifactRepository.byId,
        super(const InfoState());

  final Map<String, dynamic>? Function(int id) _lookupArtifact;

  Future<void> loadFromArguments(Object? args) async {
    final data = args is Map ? args : const <dynamic, dynamic>{};
    final rawId = data['id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId');
    var artifact = id == null ? null : _lookupArtifact(id);

    if (artifact == null && id != null) {
      await ArtifactRepository.load();
      artifact = _lookupArtifact(id);
    }

    if (isClosed) return;

    if (artifact == null) {
      emit(const InfoState(isLoading: false, isAvailable: false));
      return;
    }

    final title = artifact['title']?.toString() ?? 'Ancient Artifact';
    final period = artifact['period']?.toString() ?? 'Ancient Egypt';
    final category = artifact['category']?.toString() ?? 'Artifact';
    final start = artifact['start_bce'];
    final end = artifact['end_bce'];
    final dates = start is num && end is num
        ? '${start.abs().toInt()} – ${end.abs().toInt()} BCE'
        : period;

    final photoPath = data['photoPath']?.toString();
    final score = data['score'] is num ? (data['score'] as num).toDouble() : null;
    final description =
        artifact['description']?.toString() ??
        '$title is part of the ancient Egyptian collection. Explore its period, category, and cultural context with your AI tour guide.';

    emit(
      InfoState(
        isLoading: false,
        artifactId: id,
        title: title,
        description: description,
        period: period,
        category: category,
        dates: dates,
        photoPath: photoPath,
        score: score,
        isAvailable: true,
      ),
    );
  }
}
