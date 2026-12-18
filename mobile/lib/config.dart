/// Run against the on-device mock backend (the default) or the WeCollab API.
///
///   flutter run --dart-define=USE_MOCK=false \
///               --dart-define=API_BASE_URL=http://localhost:5274
///
/// The API has no creator-facing endpoints yet, so `false` will throw as soon
/// as a screen asks for data. See README.md.
const bool kUseMockBackend =
    bool.fromEnvironment('USE_MOCK', defaultValue: true);
