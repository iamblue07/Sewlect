import 'package:sewlect/features/tryon/domain/models/tryon_image.dart';

abstract interface class TryonImageRepository {
  Future<TryonImage> download(Uri url);
}
