import 'download_stub.dart' if (dart.library.js_interop) 'download_web.dart' as impl;

/// Saves [text] as a file called [name]. In the web portal the browser
/// downloads it; returns false where that is not possible (phone app).
bool saveTextFile(String name, String text, {String mime = 'text/csv;charset=utf-8'}) => impl.saveTextFile(name, text, mime);
