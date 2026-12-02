import 'dart:math';

const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

/// ID 26 karakter untuk idempotency `POST /petakate/guess`.
String newPetakateGuessId() {
  final rand = Random.secure();
  return List.generate(
    26,
    (_) => _alphabet[rand.nextInt(_alphabet.length)],
  ).join();
}