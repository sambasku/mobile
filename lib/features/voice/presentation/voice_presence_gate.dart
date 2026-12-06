/// Pure gate untuk lapor presence voice ke API/chat (#447).
bool shouldReportVoiceLeft({required bool presenceAnnounced}) =>
    presenceAnnounced;