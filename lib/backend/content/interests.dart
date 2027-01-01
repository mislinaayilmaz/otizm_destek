/// Çocuğun sevdiği bir şey.
class Interest {
  const Interest(this.emoji, this.tr, this.en);

  final String emoji;

  /// Türkçe adı; profilde de bu yazılı durur.
  final String tr;
  final String en;

  String label(String languageCode) => languageCode == 'en' ? en : tr;
}

/// Bir grup ilgi alanı. İlki grubun genel adıdır ("Hayvanlar").
class InterestGroup {
  const InterestGroup(this.tr, this.en, this.interests);

  final String tr;
  final String en;
  final List<Interest> interests;

  String label(String languageCode) => languageCode == 'en' ? en : tr;
}

/// Ebeveynin seçebileceği ilgi alanları. Listede olmayan kendi yazdığıyla
/// profilde düz metin olarak durur.
abstract final class Interests {
  /// Profilde en fazla bu kadar ilgi alanı durur.
  static const maxCount = 30;

  /// Bir ilgi alanının en uzun adı.
  static const maxLength = 30;

  static final List<Interest> all = [
    for (final group in groups) ...group.interests,
  ];

  /// Profildeki [name] listede varsa kendisi, yoksa `null`.
  static Interest? byName(String name) => _byName[name];

  static final _byName = {for (final interest in all) interest.tr: interest};

  /// Listede tam bu adda bir ilgi alanı var mı? ("trenler" → evet)
  static bool contains(String name) {
    final wanted = _fold(name.trim());
    return all.any((i) => _fold(i.tr) == wanted || _fold(i.en) == wanted);
  }

  /// [query] ile eşleşenler; onunla başlayanlar önce. "kopek", "Köpekler"i
  /// bulur.
  static List<Interest> search(String query) {
    final wanted = _fold(query.trim());
    if (wanted.isEmpty) return all;
    final starts = <Interest>[];
    final contains = <Interest>[];
    for (final interest in all) {
      final names = [_fold(interest.tr), _fold(interest.en)];
      if (names.any((name) => name.startsWith(wanted))) {
        starts.add(interest);
      } else if (names.any((name) => name.contains(wanted))) {
        contains.add(interest);
      }
    }
    return [...starts, ...contains];
  }

  /// Oyunlarda kullanılacak resimler. "Hayvanlar" gibi genel bir ad grubun
  /// bütün resimlerini getirir; ailenin kendi yazdığının resmi yoktur.
  static List<String> pictures(List<String> names) => {
    for (final group in groups)
      for (final interest in group.interests)
        if (names.contains(interest.tr) ||
            names.contains(group.interests.first.tr))
          interest.emoji,
  }.toList();

  static String _fold(String text) {
    const plain = {
      'ı': 'i', 'ş': 's', 'ğ': 'g', 'ü': 'u', 'ö': 'o', 'ç': 'c', 'â': 'a', //
    };
    return text
        .replaceAll('İ', 'i')
        .replaceAll('I', 'i')
        .toLowerCase()
        .replaceAllMapped(RegExp('[ışğüöçâ]'), (m) => plain[m[0]]!);
  }

  static const groups = [
    InterestGroup('Hayvanlar', 'Animals', [
      Interest('🐾', 'Hayvanlar', 'Animals'),
      Interest('🐶', 'Köpekler', 'Dogs'),
      Interest('🐱', 'Kediler', 'Cats'),
      Interest('🐰', 'Tavşanlar', 'Rabbits'),
      Interest('🐹', 'Hamsterlar', 'Hamsters'),
      Interest('🐴', 'Atlar', 'Horses'),
      Interest('🐮', 'İnekler', 'Cows'),
      Interest('🐑', 'Koyunlar', 'Sheep'),
      Interest('🐔', 'Tavuklar', 'Chickens'),
      Interest('🦆', 'Ördekler', 'Ducks'),
      Interest('🐦', 'Kuşlar', 'Birds'),
      Interest('🦉', 'Baykuşlar', 'Owls'),
      Interest('🐧', 'Penguenler', 'Penguins'),
      Interest('🐟', 'Balıklar', 'Fish'),
      Interest('🐬', 'Yunuslar', 'Dolphins'),
      Interest('🐳', 'Balinalar', 'Whales'),
      Interest('🦈', 'Köpekbalıkları', 'Sharks'),
      Interest('🐢', 'Kaplumbağalar', 'Turtles'),
      Interest('🐸', 'Kurbağalar', 'Frogs'),
      Interest('🦁', 'Aslanlar', 'Lions'),
      Interest('🐘', 'Filler', 'Elephants'),
      Interest('🦒', 'Zürafalar', 'Giraffes'),
      Interest('🐵', 'Maymunlar', 'Monkeys'),
      Interest('🐻', 'Ayılar', 'Bears'),
      Interest('🐼', 'Pandalar', 'Pandas'),
      Interest('🦊', 'Tilkiler', 'Foxes'),
      Interest('🦋', 'Kelebekler', 'Butterflies'),
      Interest('🐞', 'Böcekler', 'Insects'),
      Interest('🐝', 'Arılar', 'Bees'),
      Interest('🐌', 'Salyangozlar', 'Snails'),
      Interest('🦖', 'Dinozorlar', 'Dinosaurs'),
    ]),
    InterestGroup('Taşıtlar', 'Vehicles', [
      Interest('🛞', 'Taşıtlar', 'Vehicles'),
      Interest('🚂', 'Trenler', 'Trains'),
      Interest('🚇', 'Metro', 'Subway'),
      Interest('🚊', 'Tramvaylar', 'Trams'),
      Interest('🚗', 'Arabalar', 'Cars'),
      Interest('🏎️', 'Yarış arabaları', 'Race cars'),
      Interest('🚌', 'Otobüsler', 'Buses'),
      Interest('🚚', 'Kamyonlar', 'Trucks'),
      Interest('🚜', 'Traktörler', 'Tractors'),
      Interest('🏗️', 'İnşaat makineleri', 'Construction machines'),
      Interest('🚒', 'İtfaiye', 'Fire engines'),
      Interest('🚑', 'Ambulanslar', 'Ambulances'),
      Interest('🚓', 'Polis arabaları', 'Police cars'),
      Interest('🏍️', 'Motosikletler', 'Motorcycles'),
      Interest('🚲', 'Bisikletler', 'Bicycles'),
      Interest('✈️', 'Uçaklar', 'Airplanes'),
      Interest('🚁', 'Helikopterler', 'Helicopters'),
      Interest('🚢', 'Gemiler', 'Ships'),
      Interest('⛵', 'Yelkenliler', 'Sailboats'),
    ]),
    InterestGroup('Müzik ve ses', 'Music and sound', [
      Interest('🎵', 'Müzik', 'Music'),
      Interest('🎤', 'Şarkı söylemek', 'Singing'),
      Interest('🎹', 'Piyano', 'Piano'),
      Interest('🥁', 'Davul', 'Drums'),
      Interest('🎸', 'Gitar', 'Guitar'),
      Interest('🎻', 'Keman', 'Violin'),
      Interest('🎺', 'Trompet', 'Trumpet'),
      Interest('🔔', 'Ziller ve çanlar', 'Bells'),
      Interest('💃', 'Dans', 'Dancing'),
      Interest('🎧', 'Müzik dinlemek', 'Listening to music'),
    ]),
    InterestGroup('Renk, sayı, harf', 'Colors, numbers, letters', [
      Interest('🌈', 'Renkler', 'Colors'),
      Interest('🔢', 'Sayılar', 'Numbers'),
      Interest('🔤', 'Harfler', 'Letters'),
      Interest('🔺', 'Şekiller', 'Shapes'),
      Interest('🧩', 'Yapbozlar', 'Puzzles'),
      Interest('🗓️', 'Takvimler', 'Calendars'),
      Interest('🕒', 'Saatler', 'Clocks'),
      Interest('🗺️', 'Haritalar', 'Maps'),
      Interest('🏳️', 'Bayraklar', 'Flags'),
      Interest('💰', 'Paralar', 'Coins'),
      Interest('📏', 'Ölçmek', 'Measuring'),
    ]),
    InterestGroup('Uzay', 'Space', [
      Interest('🌌', 'Uzay', 'Space'),
      Interest('🪐', 'Gezegenler', 'Planets'),
      Interest('🚀', 'Roketler', 'Rockets'),
      Interest('👩‍🚀', 'Astronotlar', 'Astronauts'),
      Interest('⭐', 'Yıldızlar', 'Stars'),
      Interest('🌙', 'Ay', 'The Moon'),
      Interest('🔭', 'Teleskoplar', 'Telescopes'),
    ]),
    InterestGroup('Doğa ve hava', 'Nature and weather', [
      Interest('🌳', 'Doğa', 'Nature'),
      Interest('🌸', 'Çiçekler', 'Flowers'),
      Interest('🍂', 'Yapraklar', 'Leaves'),
      Interest('🌱', 'Bitki yetiştirmek', 'Growing plants'),
      Interest('🪨', 'Taşlar', 'Rocks'),
      Interest('🐚', 'Deniz kabukları', 'Seashells'),
      Interest('🌊', 'Deniz', 'The sea'),
      Interest('🏔️', 'Dağlar', 'Mountains'),
      Interest('🌋', 'Yanardağlar', 'Volcanoes'),
      Interest('☁️', 'Bulutlar', 'Clouds'),
      Interest('🌧️', 'Yağmur', 'Rain'),
      Interest('❄️', 'Kar', 'Snow'),
      Interest('🌞', 'Güneş', 'The Sun'),
      Interest('🏕️', 'Kamp', 'Camping'),
    ]),
    InterestGroup('Oyun ve oyuncak', 'Play and toys', [
      Interest('🧸', 'Oyuncaklar', 'Toys'),
      Interest('🧱', 'Bloklar', 'Building blocks'),
      Interest('🪆', 'Bebekler', 'Dolls'),
      Interest('🎈', 'Balonlar', 'Balloons'),
      Interest('🫧', 'Baloncuk', 'Bubbles'),
      Interest('🪀', 'Yoyo', 'Yo-yo'),
      Interest('🪁', 'Uçurtma', 'Kites'),
      Interest('🎲', 'Kutu oyunları', 'Board games'),
      Interest('🃏', 'Kart oyunları', 'Card games'),
      Interest('♟️', 'Satranç', 'Chess'),
      Interest('🎮', 'Video oyunları', 'Video games'),
      Interest('🛝', 'Oyun parkı', 'Playground'),
      Interest('🎠', 'Atlıkarınca', 'Carousel'),
      Interest('🎡', 'Dönme dolap', 'Ferris wheel'),
      Interest('🙈', 'Saklambaç', 'Hide and seek'),
    ]),
    InterestGroup('Spor ve hareket', 'Sports and movement', [
      Interest('🏅', 'Spor', 'Sports'),
      Interest('🏊', 'Yüzmek', 'Swimming'),
      Interest('⚽', 'Futbol', 'Football'),
      Interest('🏀', 'Basketbol', 'Basketball'),
      Interest('🏐', 'Voleybol', 'Volleyball'),
      Interest('🎾', 'Tenis', 'Tennis'),
      Interest('🏃', 'Koşmak', 'Running'),
      Interest('🚶', 'Yürüyüş', 'Walking'),
      Interest('🤸', 'Jimnastik', 'Gymnastics'),
      Interest('🥋', 'Karate', 'Karate'),
      Interest('🧗', 'Tırmanmak', 'Climbing'),
      Interest('⛸️', 'Buz pateni', 'Ice skating'),
      Interest('🛹', 'Kaykay', 'Skateboarding'),
      Interest('🎣', 'Balık tutmak', 'Fishing'),
      Interest('🧘', 'Yoga', 'Yoga'),
    ]),
    InterestGroup('Sanat ve el işi', 'Arts and crafts', [
      Interest('🎨', 'Resim yapmak', 'Painting'),
      Interest('🖍️', 'Boyama kitabı', 'Coloring books'),
      Interest('✂️', 'Kesip yapıştırmak', 'Cutting and gluing'),
      Interest('🏺', 'Kil ve hamur', 'Clay and dough'),
      Interest('📷', 'Fotoğraf çekmek', 'Taking photos'),
      Interest('🧵', 'Dikiş', 'Sewing'),
      Interest('📿', 'Boncuk dizmek', 'Stringing beads'),
      Interest('🔨', 'Tamir etmek', 'Fixing things'),
    ]),
    InterestGroup('Hikâye ve ekran', 'Stories and screen', [
      Interest('📚', 'Kitaplar', 'Books'),
      Interest('🧚', 'Masallar', 'Fairy tales'),
      Interest('🦸', 'Süper kahramanlar', 'Superheroes'),
      Interest('🏰', 'Şatolar', 'Castles'),
      Interest('🏴‍☠️', 'Korsanlar', 'Pirates'),
      Interest('🐉', 'Ejderhalar', 'Dragons'),
      Interest('🦄', 'Tek boynuzlu atlar', 'Unicorns'),
      Interest('📺', 'Çizgi filmler', 'Cartoons'),
      Interest('🎬', 'Filmler', 'Movies'),
      Interest('🎭', 'Tiyatro', 'Theater'),
      Interest('🎪', 'Sirk', 'Circus'),
      Interest('🪄', 'Sihirbazlık', 'Magic tricks'),
    ]),
    InterestGroup('Bilim ve makineler', 'Science and machines', [
      Interest('🔬', 'Bilim', 'Science'),
      Interest('🤖', 'Robotlar', 'Robots'),
      Interest('💻', 'Bilgisayarlar', 'Computers'),
      Interest('📱', 'Telefonlar', 'Phones'),
      Interest('⚙️', 'Çarklar', 'Gears'),
      Interest('🧲', 'Mıknatıslar', 'Magnets'),
      Interest('💡', 'Işıklar', 'Lights'),
      Interest('🛗', 'Asansörler', 'Elevators'),
      Interest('🌀', 'Vantilatörler', 'Fans'),
      Interest('🧺', 'Çamaşır makinesi', 'Washing machine'),
      Interest('🚦', 'Trafik ışıkları', 'Traffic lights'),
      Interest('🌉', 'Köprüler', 'Bridges'),
      Interest('🏙️', 'Binalar', 'Buildings'),
    ]),
    InterestGroup('Yemek ve ev', 'Food and home', [
      Interest('🧑‍🍳', 'Yemek yapmak', 'Cooking'),
      Interest('🍪', 'Kurabiye', 'Cookies'),
      Interest('🎂', 'Pasta', 'Cake'),
      Interest('🍦', 'Dondurma', 'Ice cream'),
      Interest('🍕', 'Pizza', 'Pizza'),
      Interest('🍝', 'Makarna', 'Pasta'),
      Interest('🍓', 'Meyveler', 'Fruits'),
      Interest('💧', 'Suyla oynamak', 'Playing with water'),
      Interest('🏖️', 'Kumla oynamak', 'Playing with sand'),
      Interest('🛒', 'Alışveriş', 'Shopping'),
      Interest('🧹', 'Temizlik yapmak', 'Cleaning'),
      Interest('🎁', 'Hediyeler', 'Presents'),
      Interest('🎄', 'Süslemeler', 'Decorations'),
    ]),
  ];
}
