/// Subscription service directory: well-known services with brand colors and
/// suggested icons, plus the custom icon palette. Pure Dart; Flutter widgets
/// resolve keys to IconData in ui/icons.dart.

class DirectoryEntry {
  final String name;
  final String category;
  final String iconKey;
  final int colorValue;
  const DirectoryEntry(this.name, this.category, this.iconKey, this.colorValue);
}

const List<String> kCategories = [
  'streaming',
  'music',
  'cloud',
  'software',
  'gaming',
  'fitness',
  'food',
  'transport',
  'utilities',
  'telecom',
  'education',
  'news',
  'finance',
  'health',
  'shopping',
  'other',
];

const List<DirectoryEntry> kDirectory = [
  DirectoryEntry('Netflix', 'streaming', 'tv', 0xFFE50914),
  DirectoryEntry('YouTube Premium', 'streaming', 'play', 0xFFFF0000),
  DirectoryEntry('Shahid VIP', 'streaming', 'tv', 0xFF00C48C),
  DirectoryEntry('Disney+', 'streaming', 'tv', 0xFF113CCF),
  DirectoryEntry('Prime Video', 'streaming', 'tv', 0xFF00A8E1),
  DirectoryEntry('Apple TV+', 'streaming', 'tv', 0xFF555555),
  DirectoryEntry('OSN+', 'streaming', 'tv', 0xFF6C2BD9),
  DirectoryEntry('TOD', 'streaming', 'tv', 0xFF7B1FA2),
  DirectoryEntry('beIN Sports', 'streaming', 'sports', 0xFF4A148C),
  DirectoryEntry('Crunchyroll', 'streaming', 'tv', 0xFFF47521),
  DirectoryEntry('Spotify', 'music', 'music', 0xFF1DB954),
  DirectoryEntry('Apple Music', 'music', 'music', 0xFFFA243C),
  DirectoryEntry('Anghami Plus', 'music', 'music', 0xFF8A2BE2),
  DirectoryEntry('YouTube Music', 'music', 'music', 0xFFFF0000),
  DirectoryEntry('Deezer', 'music', 'music', 0xFFEF5466),
  DirectoryEntry('iCloud+', 'cloud', 'cloud', 0xFF3693F3),
  DirectoryEntry('Google One', 'cloud', 'cloud', 0xFF4285F4),
  DirectoryEntry('OneDrive', 'cloud', 'cloud', 0xFF0364B8),
  DirectoryEntry('Dropbox', 'cloud', 'cloud', 0xFF0061FF),
  DirectoryEntry('Microsoft 365', 'software', 'work', 0xFFD83B01),
  DirectoryEntry('Adobe Creative Cloud', 'software', 'design', 0xFFFA0F00),
  DirectoryEntry('Canva Pro', 'software', 'design', 0xFF00C4CC),
  DirectoryEntry('Notion', 'software', 'work', 0xFF222222),
  DirectoryEntry('ChatGPT Plus', 'software', 'sparkles', 0xFF10A37F),
  DirectoryEntry('GitHub Copilot', 'software', 'code', 0xFF24292F),
  DirectoryEntry('Figma', 'software', 'design', 0xFFF24E1E),
  DirectoryEntry('PlayStation Plus', 'gaming', 'game', 0xFF0070D1),
  DirectoryEntry('Xbox Game Pass', 'gaming', 'game', 0xFF107C10),
  DirectoryEntry('Nintendo Switch Online', 'gaming', 'game', 0xFFE60012),
  DirectoryEntry('Discord Nitro', 'gaming', 'game', 0xFF5865F2),
  DirectoryEntry('Apple Fitness+', 'fitness', 'fitness', 0xFFFA114F),
  DirectoryEntry('Strava', 'fitness', 'fitness', 0xFFFC4C02),
  DirectoryEntry('Gym membership', 'fitness', 'fitness', 0xFF455A64),
  DirectoryEntry('Talabat Pro', 'food', 'food', 0xFFFF5A00),
  DirectoryEntry('Deliveroo Plus', 'food', 'food', 0xFF00CCBC),
  DirectoryEntry('Uber One', 'transport', 'car', 0xFF000000),
  DirectoryEntry('Careem Plus', 'transport', 'car', 0xFF49B265),
  DirectoryEntry('Home internet', 'utilities', 'wifi', 0xFF0277BD),
  DirectoryEntry('Electricity & water', 'utilities', 'bolt', 0xFFF9A825),
  DirectoryEntry('Mobile plan', 'telecom', 'phone', 0xFF00838F),
  DirectoryEntry('Ooredoo', 'telecom', 'phone', 0xFFED1C24),
  DirectoryEntry('Vodafone', 'telecom', 'phone', 0xFFE60000),
  DirectoryEntry('Coursera', 'education', 'book', 0xFF0056D2),
  DirectoryEntry('Duolingo', 'education', 'book', 0xFF58CC02),
  DirectoryEntry('MasterClass', 'education', 'book', 0xFF222222),
  DirectoryEntry('LinkedIn Premium', 'education', 'work', 0xFF0A66C2),
  DirectoryEntry('Kindle Unlimited', 'education', 'book', 0xFFFF9900),
  DirectoryEntry('New York Times', 'news', 'news', 0xFF222222),
  DirectoryEntry('Bloomberg', 'news', 'news', 0xFF2800D7),
  DirectoryEntry('Amazon Prime', 'shopping', 'cart', 0xFFFF9900),
  DirectoryEntry('Noon One', 'shopping', 'cart', 0xFFFEEE00),
  DirectoryEntry('VPN', 'software', 'shield', 0xFF37474F),
  DirectoryEntry('iCloud storage', 'cloud', 'cloud', 0xFF3693F3),
];

/// Custom icon palette keys offered in the picker (resolved in ui/icons.dart).
const List<String> kIconKeys = [
  'star', 'tv', 'play', 'music', 'cloud', 'work', 'design', 'sparkles', 'code',
  'game', 'fitness', 'food', 'car', 'wifi', 'bolt', 'phone', 'book', 'news',
  'cart', 'shield', 'card', 'gift', 'home', 'plane', 'coffee', 'heart',
  'camera', 'mic', 'globe', 'calendar', 'ticket', 'bag', 'pill', 'paw',
  'leaf', 'bank',
];

/// Brand-adjacent palette for custom subscription colors.
const List<int> kColorChoices = [
  0xFF161B3C, // midnight
  0xFFBDB0EE, // lavender
  0xFFE50914, 0xFFFF5A00, 0xFFF9A825, 0xFF58CC02, 0xFF1DB954, 0xFF00A8E1,
  0xFF113CCF, 0xFF6C2BD9, 0xFFFA114F, 0xFF455A64, 0xFF00838F, 0xFF795548,
  0xFF000000,
];
