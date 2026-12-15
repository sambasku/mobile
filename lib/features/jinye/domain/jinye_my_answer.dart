/// Ringkasan jawaban viewer pada satu Jinye tanya.
class JinyeMyAnswer {
  const JinyeMyAnswer({
    required this.count,
    required this.verifiedCount,
    required this.pendingCount,
    required this.rejectedCount,
  });

  final int count;
  final int verifiedCount;
  final int pendingCount;
  final int rejectedCount;

  factory JinyeMyAnswer.fromJson(Map<String, dynamic> json) {
    return JinyeMyAnswer(
      count: (json['count'] as num?)?.toInt() ?? 0,
      verifiedCount: (json['verified_count'] as num?)?.toInt() ?? 0,
      pendingCount: (json['pending_count'] as num?)?.toInt() ?? 0,
      rejectedCount: (json['rejected_count'] as num?)?.toInt() ?? 0,
    );
  }
}

enum JinyeAskAnswerTone {
  onePending,
  oneVerified,
  oneRejected,
  allPending,
  allVerified,
  allRejected,
  mixed,
}

class JinyeAskAnswerCopy {
  const JinyeAskAnswerCopy({
    required this.tone,
    required this.count,
    required this.verifiedCount,
    required this.pendingCount,
    required this.rejectedCount,
  });

  final JinyeAskAnswerTone tone;
  final int count;
  final int verifiedCount;
  final int pendingCount;
  final int rejectedCount;
}

/// Null bila viewer belum menjawab. Dipakai banner story dan detail.
JinyeAskAnswerCopy? describeJinyeMyAnswer(JinyeMyAnswer? answer) {
  if (answer == null || answer.count <= 0) return null;
  final verified = answer.verifiedCount;
  final pending = answer.pendingCount;
  final rejected = answer.rejectedCount;
  final count = answer.count;
  if (count == 1 && pending == 1) {
    return JinyeAskAnswerCopy(
      tone: JinyeAskAnswerTone.onePending,
      count: count,
      verifiedCount: verified,
      pendingCount: pending,
      rejectedCount: rejected,
    );
  }
  if (count == 1 && verified == 1) {
    return JinyeAskAnswerCopy(
      tone: JinyeAskAnswerTone.oneVerified,
      count: count,
      verifiedCount: verified,
      pendingCount: pending,
      rejectedCount: rejected,
    );
  }
  if (count == 1 && rejected == 1) {
    return JinyeAskAnswerCopy(
      tone: JinyeAskAnswerTone.oneRejected,
      count: count,
      verifiedCount: verified,
      pendingCount: pending,
      rejectedCount: rejected,
    );
  }
  if (pending == count) {
    return JinyeAskAnswerCopy(
      tone: JinyeAskAnswerTone.allPending,
      count: count,
      verifiedCount: verified,
      pendingCount: pending,
      rejectedCount: rejected,
    );
  }
  if (verified == count) {
    return JinyeAskAnswerCopy(
      tone: JinyeAskAnswerTone.allVerified,
      count: count,
      verifiedCount: verified,
      pendingCount: pending,
      rejectedCount: rejected,
    );
  }
  if (rejected == count) {
    return JinyeAskAnswerCopy(
      tone: JinyeAskAnswerTone.allRejected,
      count: count,
      verifiedCount: verified,
      pendingCount: pending,
      rejectedCount: rejected,
    );
  }
  return JinyeAskAnswerCopy(
    tone: JinyeAskAnswerTone.mixed,
    count: count,
    verifiedCount: verified,
    pendingCount: pending,
    rejectedCount: rejected,
  );
}
