import 'dart:math';

const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

String newMerangkaiSubmitId() {
  final rand = Random.secure();
  return List.generate(
    26,
    (_) => _alphabet[rand.nextInt(_alphabet.length)],
  ).join();
}