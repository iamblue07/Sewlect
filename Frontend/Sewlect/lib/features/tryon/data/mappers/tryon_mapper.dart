import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/tryon/domain/enums/tryon_request_status.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_list_page.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_quota.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_status.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_summary.dart';
import 'package:sewlect_api/sewlect_api.dart';

extension TryonStatusMapper on TryonStatusResponse {
  TryonStatus toDomain() => TryonStatus(
    requestId: id,
    status: switch (status) {
      TryonStatusResponseStatus.pending => TryonRequestStatus.pending,
      TryonStatusResponseStatus.processing => TryonRequestStatus.processing,
      TryonStatusResponseStatus.complete => TryonRequestStatus.complete,
      TryonStatusResponseStatus.failed => TryonRequestStatus.failed,
      _ => throw const AppFailure.unexpected(),
    },
    totalSteps: totalSteps,
    completedSteps: completedSteps,
    resultImageUrl: switch (resultImageUrl) {
      final url? => Uri.parse(url),
      null => null,
    },
    currentProductId: currentProductId,
  );
}

extension TryonPageMapper on TryonPageResponse {
  TryonListPage toDomain() => TryonListPage(
    items: [
      for (final item in items)
        if (item.resultImageUrl case final url?)
          TryonSummary(
            id: item.id,
            outfitId: item.outfitId,
            imageUrl: Uri.parse(url),
            completedAt: item.completedAt ?? item.createdAt,
          ),
    ],
    totalCount: totalElements,
    pageIndex: page,
    hasMore: page + 1 < totalPages,
  );
}

extension TryonQuotaMapper on TryonQuotaResponse {
  TryonQuota toDomain() => TryonQuota(
    limit: limit,
    remaining: remaining,
    resetsAt: resetsAt,
    freeTryonAvailable: freeTryonAvailable,
  );
}
