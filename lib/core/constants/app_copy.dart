class AppCopy {
  const AppCopy._();

  static const appName = 'Swarah AI';
  static const appTagline =
      'Voice-first protection with premium calm under pressure.';
  static const safetyStatus = 'Swarah AI is protecting you';
  static const onboardingHeadline =
      'Safety that feels intelligent, private, and immediate.';
  static const emergencyTemplate = '''
HELP!

This is an emergency.
I need immediate assistance.

My Live Location:
{mapUrl}

Shared via Swarah AI.
''';

  static const aiCallTemplate = '''
This is Swarah AI calling for {userName}.

{userName} triggered the safety keyword and may need help. No contact response was recorded during the first safety window.

Please contact {userName} immediately or go to this live location:
{mapUrl}

If you cannot reach {userName}, call local emergency services now.
''';
}
