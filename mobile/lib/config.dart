/// Which backend the app talks to.
///
/// By default it uses the WeCollab API (`api/`), so what you do here shows up
/// in the venue dashboard and vice versa. For a design pass with nothing else
/// running, switch to the on-device sample data:
///
///   flutter run --dart-define=USE_MOCK=true
///
/// The API address defaults to http://10.0.2.2:5274 on an Android emulator and
/// http://localhost:5274 elsewhere; override it with
/// `--dart-define=API_BASE_URL=http://192.168.1.20:5274` (e.g. a real phone).
const bool kUseMockBackend =
    bool.fromEnvironment('USE_MOCK', defaultValue: false);
