part of 'yours_workout_share_poster_page.dart';

const Set<String> _kManagedPosterTempDirs = <String>{
  'YoursPoster',
  'poster_backgrounds',
};

bool isManagedPosterTempPhotoPath(String? path) {
  final raw = path?.trim();
  if (raw == null || raw.isEmpty) {
    return false;
  }
  final normalized = raw.replaceAll(r'\', '/');
  final slash = normalized.lastIndexOf('/');
  if (slash <= 0 || slash == normalized.length - 1) {
    return false;
  }
  final fileName = normalized.substring(slash + 1);
  if (!fileName.startsWith('poster-background-')) {
    return false;
  }
  final parentPath = normalized.substring(0, slash);
  final parentSlash = parentPath.lastIndexOf('/');
  final parentName = parentSlash < 0 ? parentPath : parentPath.substring(parentSlash + 1);
  return _kManagedPosterTempDirs.contains(parentName);
}

void evictPosterPhotoFromCache(
  String? path, {
  Iterable<ImageProvider<Object>> providers = const <ImageProvider<Object>>[],
}) {
  final cache = PaintingBinding.instance.imageCache;
  for (final provider in providers) {
    unawaited(provider.evict(cache: cache));
  }
  final trimmed = path?.trim();
  if (trimmed != null && trimmed.isNotEmpty) {
    unawaited(FileImage(File(trimmed)).evict(cache: cache));
  }
}

void deleteManagedPosterTempPhoto(String? path) {
  if (!isManagedPosterTempPhotoPath(path)) {
    return;
  }
  try {
    final file = File(path!.trim());
    if (file.existsSync()) {
      file.deleteSync();
    }
  } on FileSystemException {
    // Ignore missing or already-removed temporary file.
  }
}

int sweepOrphanedPosterTempPhotos({
  Directory? tempDirectory,
  Directory? extraDirectory,
  String? keepPath,
}) {
  final keepNormalized = keepPath?.trim();
  final dirs = <String, Directory>{};
  final defaultPosterTemp = Directory(
    '${(tempDirectory ?? Directory.systemTemp).path}${Platform.pathSeparator}YoursPoster',
  );
  dirs[defaultPosterTemp.path] = defaultPosterTemp;
  if (extraDirectory != null) {
    final name = extraDirectory.uri.pathSegments
        .where((s) => s.isNotEmpty)
        .lastOrNull;
    if (name != null && _kManagedPosterTempDirs.contains(name)) {
      dirs[extraDirectory.path] = extraDirectory;
    }
  }

  var deleted = 0;
  for (final dir in dirs.values) {
    try {
      if (!dir.existsSync()) {
        continue;
      }
      for (final entity in dir.listSync(followLinks: false)) {
        if (entity is! File) {
          continue;
        }
        if (keepNormalized != null &&
            keepNormalized.isNotEmpty &&
            entity.path == keepNormalized) {
          continue;
        }
        if (!isManagedPosterTempPhotoPath(entity.path)) {
          continue;
        }
        try {
          entity.deleteSync();
          deleted++;
        } on FileSystemException {
          // Skip locked or concurrently removed temp file.
        }
      }
    } on FileSystemException {
      // Ignore missing/unreadable temp directory.
    }
  }
  return deleted;
}

extension _PosterPhotoResources on _YoursWorkoutSharePosterPageState {
  ImageProvider<Object> _resolvePhotoProvider(String path, double dpr) {
    final provider = buildPosterPhotoProvider(path, devicePixelRatio: dpr);
    _photoProviders.add(provider);
    return provider;
  }

  void _releasePhotoResources(
    String? path, {
    Directory? sweepDir,
    String? keepPath,
  }) {
    if (path != null && path.trim().isNotEmpty) {
      evictPosterPhotoFromCache(path, providers: _photoProviders.toList());
      _photoProviders.clear();
      deleteManagedPosterTempPhoto(path);
    }
    if (sweepDir != null) {
      sweepOrphanedPosterTempPhotos(
        extraDirectory: sweepDir,
        keepPath: keepPath,
      );
    }
  }

  void _replacePhotoTempFile(String nextPath) {
    final previousPath = _photoPath;
    if (previousPath != null && previousPath != nextPath) {
      _releasePhotoResources(
        previousPath,
        sweepDir: File(nextPath).parent,
        keepPath: nextPath,
      );
    } else {
      sweepOrphanedPosterTempPhotos(
        extraDirectory: File(nextPath).parent,
        keepPath: nextPath,
      );
    }
  }
}
