# google_mlkit_text_recognition co nhac toi goi chu Trung, An, Nhat, Han nhung app chi dung
# chu Latin nen khong them cac goi do. Khong co cac dong nay thi `flutter build apk` bao loi
# "Missing class" luc R8 rut gon code. Flutter tu nap file nay cho ban release.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
