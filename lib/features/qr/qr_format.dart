/// Module 3: npub rút gọn dưới mã QR, như khung 18 của Figma:
/// "npub1q8x4k2m9vd…haha7f3a" (15 ký tự đầu, "…", 8 ký tự cuối).
String shortQrNpub(String npub) {
  if (npub.length <= 26) return npub;
  return '${npub.substring(0, 15)}…${npub.substring(npub.length - 8)}';
}
