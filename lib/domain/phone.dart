/// Pakistani mobile numbers as people type them: 0300 1234567, 300-1234567,
/// 923001234567 or +92 300 1234567. Returns +923001234567, or null if it is
/// not a mobile number. Urdu digits (۰۱۲…) are accepted too.
String? normalizePkPhone(String input) {
  const urdu = '۰۱۲۳۴۵۶۷۸۹';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final buf = StringBuffer();
  for (final ch in input.split('')) {
    final u = urdu.indexOf(ch);
    final a = arabic.indexOf(ch);
    if (u >= 0) {
      buf.write(u);
    } else if (a >= 0) {
      buf.write(a);
    } else if (RegExp(r'\d').hasMatch(ch)) {
      buf.write(ch);
    }
  }
  var d = buf.toString();
  if (d.startsWith('0092')) d = d.substring(4);
  if (d.startsWith('92') && d.length == 12) d = d.substring(2);
  if (d.startsWith('0') && d.length == 11) d = d.substring(1);
  if (d.length != 10 || !d.startsWith('3')) return null;
  return '+92$d';
}

/// 03001234567 for showing a stored +923001234567 the way people write it.
String displayPkPhone(String phone) => phone.startsWith('+92') ? '0${phone.substring(3)}' : phone;
