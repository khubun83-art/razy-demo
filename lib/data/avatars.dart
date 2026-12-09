/// A profile picture a learner can choose.
class Avatar {
  const Avatar(this.id, this.emoji);

  final String id;
  final String emoji;
}

const avatars = [
  Avatar('cat', '🐱'),
  Avatar('dog', '🐶'),
  Avatar('chicken', '🐔'),
  Avatar('rabbit', '🐰'),
  Avatar('fox', '🦊'),
  Avatar('panda', '🐼'),
  Avatar('frog', '🐸'),
  Avatar('monkey', '🐵'),
  Avatar('lion', '🦁'),
  Avatar('penguin', '🐧'),
  Avatar('tiger', '🐯'),
  Avatar('pig', '🐷'),
  Avatar('cow', '🐮'),
  Avatar('bear', '🐻'),
  Avatar('koala', '🐨'),
  Avatar('unicorn', '🦄'),
  Avatar('owl', '🦉'),
  Avatar('octopus', '🐙'),
  Avatar('dino', '🦖'),
  Avatar('robot', '🤖'),
];

/// The emoji for an avatar id, or null for none or an unknown id.
String? avatarEmoji(String? id) {
  for (final a in avatars) {
    if (a.id == id) return a.emoji;
  }
  return null;
}
