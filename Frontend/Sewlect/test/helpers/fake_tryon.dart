import 'dart:typed_data';

import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/tryon/tryon.dart';

final Uri testResultUrl = Uri.parse('https://storage.test/result.png');

final Uint8List testPngBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);

TryonStatus testTryonStatus({
  TryonRequestStatus status = TryonRequestStatus.processing,
  String requestId = 'r1',
  int completedSteps = 1,
  int totalSteps = 4,
  Uri? resultImageUrl,
}) => TryonStatus(
  requestId: requestId,
  status: status,
  totalSteps: totalSteps,
  completedSteps: status == TryonRequestStatus.complete
      ? totalSteps
      : completedSteps,
  resultImageUrl: status == TryonRequestStatus.complete
      ? resultImageUrl ?? testResultUrl
      : null,
);

final TryonImage testImage = TryonImage(
  bytes: testPngBytes,
  mimeType: 'image/png',
);

const TryonQuota testQuota = TryonQuota(limit: 5, remaining: 3);

final class FakeTryonRepository implements TryonRepository {
  Future<TryonStatus?> Function(String outfitId)? latestHandler;
  Future<TryonStatus> Function(String outfitId, {required bool fresh})?
  submitHandler;
  Future<TryonStatus> Function(String requestId)? statusHandler;
  Future<TryonQuota> Function()? quotaHandler;

  final List<String> calls = [];

  int countOf(String call) => calls.where((entry) => entry == call).length;

  @override
  Future<TryonStatus?> latest(String outfitId) {
    calls.add('latest:$outfitId');
    return latestHandler?.call(outfitId) ?? Future.value();
  }

  @override
  Future<TryonStatus> submit(String outfitId, {required bool fresh}) {
    calls.add('submit:$outfitId:$fresh');
    return switch (submitHandler) {
      final handler? => handler(outfitId, fresh: fresh),
      null => Future.value(testTryonStatus(completedSteps: 0)),
    };
  }

  @override
  Future<TryonStatus> status(String requestId) {
    calls.add('status:$requestId');
    return switch (statusHandler) {
      final handler? => handler(requestId),
      null => Future.value(testTryonStatus(requestId: requestId)),
    };
  }

  @override
  Future<TryonQuota> quota() {
    calls.add('quota');
    return switch (quotaHandler) {
      final handler? => handler(),
      null => Future.value(testQuota),
    };
  }
}

final class FakeTryonImageRepository implements TryonImageRepository {
  Future<TryonImage> Function(Uri url)? downloadHandler;
  final List<Uri> downloads = [];

  @override
  Future<TryonImage> download(Uri url) {
    downloads.add(url);
    return downloadHandler?.call(url) ?? Future.value(testImage);
  }
}

final class FakePhotoGallery implements PhotoGallery {
  AppFailure? failure;
  final List<String> saved = [];

  @override
  Future<void> save(Uint8List bytes, {required String name}) async {
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
    saved.add(name);
  }
}
