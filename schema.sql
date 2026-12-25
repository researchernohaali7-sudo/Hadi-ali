-- قاعدة بيانات «أثَر» — Cloudflare D1 (SQLite)
-- التنفيذ:  npx wrangler d1 execute athar-db --remote --file=./schema.sql

CREATE TABLE IF NOT EXISTS messages (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT    NOT NULL,
  title       TEXT    NOT NULL,
  body        TEXT    NOT NULL,
  category    TEXT    NOT NULL,
  color       TEXT    NOT NULL DEFAULT 'ivory',
  status      TEXT    NOT NULL DEFAULT 'published',   -- published | pending | hidden
  is_sample   INTEGER NOT NULL DEFAULT 0,             -- 1 = رسالة تجريبية (مثال)
  likes       INTEGER NOT NULL DEFAULT 0,
  ip_hash     TEXT,
  created_at  INTEGER NOT NULL                        -- milliseconds since epoch
);
CREATE INDEX IF NOT EXISTS idx_messages_status_created ON messages (status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_messages_category ON messages (category);

CREATE TABLE IF NOT EXISTS message_likes (
  message_id INTEGER NOT NULL,
  ip_hash    TEXT    NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (message_id, ip_hash)
);

CREATE TABLE IF NOT EXISTS suggestions (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  type        TEXT    NOT NULL,                       -- word | question | idea
  name        TEXT,
  content     TEXT    NOT NULL,
  status      TEXT    NOT NULL DEFAULT 'pending',     -- pending | approved | rejected
  ip_hash     TEXT,
  created_at  INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_suggestions_status ON suggestions (status, created_at DESC);

CREATE TABLE IF NOT EXISTS rate_events (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  ip_hash     TEXT    NOT NULL,
  kind        TEXT    NOT NULL,
  created_at  INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_rate_lookup ON rate_events (ip_hash, kind, created_at);

-- رسائل تجريبية (is_sample = 1) حتى لا يظهر الجدار فارغًا. تُدخَل مرة واحدة فقط.
INSERT INTO messages (name, title, body, category, color, status, is_sample, likes, created_at)
SELECT 'سلمى', 'بيتي الأول', 'العربية هي اللغة التي نطقتُ بها أول كلمة لأمي. كلما كتبتُ بها شعرتُ أنني أعود إلى البيت.', 'love', 'ivory', 'published', 1, 12, 1797580800000
WHERE NOT EXISTS (SELECT 1 FROM messages WHERE is_sample = 1 AND title = 'بيتي الأول');
INSERT INTO messages (name, title, body, category, color, status, is_sample, likes, created_at)
SELECT 'عبدالله', 'كلمة أعتز بها', '«الوفاء». أحب أنها تجمع الصدق والإخلاص والعهد في أربعة أحرف.', 'proud', 'emerald', 'published', 1, 8, 1797584400000
WHERE NOT EXISTS (SELECT 1 FROM messages WHERE is_sample = 1 AND title = 'كلمة أعتز بها');
INSERT INTO messages (name, title, body, category, color, status, is_sample, likes, created_at)
SELECT 'ريم', 'أمنية', 'أتمنى أن تمتلئ شاشاتنا بمحتوى عربي جميل يعلّمنا ويُمتعنا كما فعلت الكتب القديمة.', 'wish', 'gold', 'published', 1, 5, 1797588000000
WHERE NOT EXISTS (SELECT 1 FROM messages WHERE is_sample = 1 AND title = 'أمنية');
INSERT INTO messages (name, title, body, category, color, status, is_sample, likes, created_at)
SELECT 'يوسف', 'من قال إن الحروف صامتة؟', 'كل حرف في العربية له صوت وحكاية؛ فالضاد وحدها تحمل فخر أمة كاملة.', 'thought', 'navy', 'published', 1, 9, 1797591600000
WHERE NOT EXISTS (SELECT 1 FROM messages WHERE is_sample = 1 AND title = 'من قال إن الحروف صامتة؟');
INSERT INTO messages (name, title, body, category, color, status, is_sample, likes, created_at)
SELECT 'لينا', 'اقتباس أحبه', 'قال حافظ إبراهيم: «أنا البحرُ في أحشائهِ الدُّرُّ كامنٌ، فهل سألوا الغوّاصَ عن صدفاتي؟»', 'quote', 'lapis', 'published', 1, 14, 1797595200000
WHERE NOT EXISTS (SELECT 1 FROM messages WHERE is_sample = 1 AND title = 'اقتباس أحبه');
INSERT INTO messages (name, title, body, category, color, status, is_sample, likes, created_at)
SELECT 'محمد', 'نصيحة لمن بعدي', 'اقرأ كل يوم ولو صفحة واحدة بالعربية؛ فالكلمة التي تتعلمها اليوم قد تصبح صديقتك غدًا.', 'advice', 'ruby', 'published', 1, 7, 1797598800000
WHERE NOT EXISTS (SELECT 1 FROM messages WHERE is_sample = 1 AND title = 'نصيحة لمن بعدي');
INSERT INTO messages (name, title, body, category, color, status, is_sample, likes, created_at)
SELECT 'نورة', 'كلمة «سكينة»', 'كلما قرأتُ هذه الكلمة هدأ قلبي. أرى أن الكلمات تعرف كيف تحتضننا.', 'proud', 'gold', 'published', 1, 6, 1797602400000
WHERE NOT EXISTS (SELECT 1 FROM messages WHERE is_sample = 1 AND title = 'كلمة «سكينة»');
INSERT INTO messages (name, title, body, category, color, status, is_sample, likes, created_at)
SELECT 'خالد', 'عربيتنا مستقبلنا', 'أحب أن أرى الشباب يكتبون بالعربية في البرمجة والعلوم والفنون، فهي لغة تتسع لكل شيء.', 'wish', 'emerald', 'published', 1, 4, 1797606000000
WHERE NOT EXISTS (SELECT 1 FROM messages WHERE is_sample = 1 AND title = 'عربيتنا مستقبلنا');
