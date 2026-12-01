import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect_api/sewlect_api.dart';

extension AuthResponseTokens on AuthResponse {
  TokenPair toTokenPair() => TokenPair.received(
    accessToken: accessToken,
    refreshToken: refreshToken,
    expiresIn: expiresIn,
  );
}
