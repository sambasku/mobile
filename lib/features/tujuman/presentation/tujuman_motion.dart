/// Tempo animasi papan Tujuman, dipakai papan dan halaman supaya suara, getar,
/// dan hasil muncul tepat setelah ubin terakhir terbuka.
const kTujumanFlipDuration = Duration(milliseconds: 320);
const kTujumanFlipStagger = Duration(milliseconds: 120);
const kTujumanBounceDuration = Duration(milliseconds: 420);
const kTujumanBounceStagger = Duration(milliseconds: 70);

Duration tujumanRevealDuration(int letterCount) =>
    kTujumanFlipDuration + kTujumanFlipStagger * (letterCount - 1);

Duration tujumanBounceDuration(int letterCount) =>
    kTujumanBounceDuration + kTujumanBounceStagger * (letterCount - 1);
