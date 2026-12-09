import '../../models/lesson.dart';
import '../../models/lesson_block.dart';
import '../math/book1/fraction_pictures.dart';

/// 依科目和單元名稱挑一張能看懂的圖。已經有圖的課不再加。
List<LessonBlock> withLessonPictures(Lesson lesson, List<LessonBlock> blocks) {
  if (blocks.any((block) => block.kind == LessonBlockKind.figure)) {
    return blocks;
  }
  final pictures = lessonPictureBlocks(
    subjectId: lesson.subjectId,
    title: lesson.title,
    text: '${lesson.summary}\n${lesson.content}',
  );
  if (pictures.isEmpty) return blocks;
  return [...pictures, ...blocks];
}

List<LessonBlock> lessonPictureBlocks({
  required String subjectId,
  required String title,
  String text = '',
}) {
  switch (subjectId) {
    case 'math':
      return _math(title, text);
    case 'science':
      return _science(title);
    case 'social':
      return _social(title);
    case 'english':
      return _english(title);
    case 'chinese':
      return _chinese(title);
    default:
      return const [];
  }
}

LessonBlock _pic(String id, String title, String text, {String? trailing}) {
  return LessonBlock(
    kind: LessonBlockKind.figure,
    leading: id,
    title: title,
    text: text,
    trailing: trailing,
  );
}

bool _has(String title, List<String> keys) => keys.any(title.contains);

/// 「數到 10」「10 以內的數」；不含 100、1000 等更大範圍。
bool _countsToTen(String title) {
  if (title.contains('10 以內')) return true;
  final match = RegExp(r'數到\s*(\d+)').firstMatch(title);
  return match != null && match.group(1) == '10';
}

/// 一年級整點課：長針在 12 才讀幾點，還不教「幾分」。
bool _isWholeHourClock(String title, String text) {
  if (_has(title, ['幾時幾分', '時間的'])) return false;
  if (_has(title, ['幾點鐘', '讀鐘錶'])) return true;
  if (title == '時間' &&
      text.contains('整點') &&
      !text.contains('幾時幾分') &&
      !RegExp(r'5\s*分').hasMatch(text)) {
    return true;
  }
  return false;
}

List<LessonBlock> _math(String title, String text) {
  final fractions = fractionPictureBlocks(title, text);
  if (fractions.isNotEmpty) return fractions;

  if (_has(title, ['百分', '比率', '比值', '比例', '基準', '兩量', '放大', '縮小', '縮圖'])) {
    return [
      _pic('percent', '百分率', '10 格塗 4 格是 40%。先想成 100 份裡的幾份，再寫成百分之幾。'),
    ];
  }
  if (title.contains('速率')) {
    return [
      _pic('speed', '誰比較快', '同樣 1 小時，走得比較遠的比較快。先看路程，再看時間。'),
    ];
  }
  if (title.contains('小數')) {
    if (title.contains('乘')) {
      return [
        _pic('decimal', '小數點的位置', '1.25 的 1 在個位，2 在十分位，5 在百分位。'),
        _pic('mul', '幾個幾', '3 排、每排 4 個，就是 3×4＝12。'),
      ];
    }
    if (title.contains('除')) {
      return [
        _pic('decimal', '小數點的位置', '1.25 的 1 在個位，2 在十分位，5 在百分位。'),
        _pic('div', '平分', '12 個分給 3 人，每人 4 個。12÷3＝4。'),
      ];
    }
    if (title.contains('加') || title.contains('減')) {
      return [
        _pic('decimalColumn', '小數點對齊', '加小數時，小數點要上下對齊，再從右邊算過來。'),
      ];
    }
    return [
      _pic('decimal', '小數點的位置', '1.25 的 1 在個位，2 在十分位，5 在百分位。'),
      _pic('line', '數線上的小數', '0 和 1 的正中間是 0.5，也就是一半。'),
    ];
  }
  if (title.contains('十進') || title.contains('位值') || title.contains('大數')) {
    return [
      _pic('place', '十和一', '2 個十和 3 個一合起來是 23。左邊是十，右邊是一。'),
    ];
  }
  if (_has(title, ['因數', '倍數', '公因', '公倍', '質'])) {
    return [
      _pic('factors', '排成方形', '12 可以排成 3 排、每排 4 個。3 和 4 都是 12 的因數。'),
    ];
  }
  if (_has(title, ['統計', '長條', '折線', '圓形圖', '紀錄', '報讀', '表格']) ||
      (title.contains('分類') && !title.contains('圖形') && !title.contains('立體'))) {
    return [
      _pic('chart', '比比看', '長條愈高，數量愈多。先看標題，再比哪一條最高。'),
    ];
  }
  if (title.contains('立體') && title.contains('面')) {
    return [
      _pic('grid', '面積', '長 4、寬 3 的長方形，裡面有 12 格，面積是 12。'),
      _pic('solids', '立體', '正方體、圓柱、球占的空間不一樣，要看它有多厚。'),
    ];
  }
  // 一年級「方盒、圓罐、球」只分辨滾不滾、能不能疊，不教體積。
  if (_has(title, ['方盒', '圓罐'])) {
    return [
      _pic('solids', '誰會滾', '方盒有平面，可以疊。圓罐立起可疊、放倒會滾。球沒有平面，會到處滾。'),
    ];
  }
  if (_has(title, ['立方', '體積', '表面積', '柱', '錐', '球', '立體', '方體'])) {
    return [
      _pic('solids', '立體', '1 個小方塊是 1 立方單位。疊 3 個，體積就是 3。'),
    ];
  }
  if (_has(title, ['公里'])) {
    return [
      _pic('road', '比較長的路', '量很長的路用公里。1 公里比 1 公尺長很多。'),
    ];
  }
  if ((title.contains('圓') || title.contains('扇')) && !title.contains('圓形圖')) {
    if (title.contains('面積') || title.contains('周長')) {
      return [
        _pic('circle', '圓和扇形', '扇形是圓的一塊。塗色的這塊是整圓的 1/4。'),
        _pic('grid', '面積', '格子數出來的是面積。沿著外圈走一圈是周長。'),
      ];
    }
    return [
      _pic('circle', '圓和扇形', '圓沒有角。扇形是從圓心切出來的一塊。'),
    ];
  }
  if (_has(title, ['面積', '周長', '面的大小'])) {
    return [
      _pic('grid', '面積和周長', '裡面 12 格是面積。外圈走一圈，長加寬再乘 2，是周長。'),
    ];
  }
  if (title.contains('角度') || RegExp(r'(^|、)角($|、|與)').hasMatch(title)) {
    return [
      _pic('angle', '角的大小', '角是兩條邊張開的大小。張開得愈大，角愈大。'),
    ];
  }
  if (_has(title, ['對稱', '平行', '垂直'])) {
    return [
      _pic('lines', '平行和垂直', '平行線不會相交。垂直是兩條線交成直角。'),
    ];
  }
  if (_has(title, ['三角', '四邊', '形狀', '圖形', '多邊', '全等', '平面'])) {
    return [
      _pic('shapes', '認識形狀', '三角形有 3 邊，正方形有 4 邊一樣長，圓沒有角。'),
    ];
  }
  if (_has(title, ['公斤', '公克', '重量']) && _has(title, ['公升', '毫升', '容量', '容積'])) {
    return [
      _pic('balance', '哪一邊比較重', '天平沉下去的那一邊比較重。1 公斤等於 1000 公克。'),
      _pic('cups', '裝多少', '杯子裡的水面愈高，容量愈多。1 公升等於 1000 毫升。'),
    ];
  }
  if (_has(title, ['公斤', '公克', '重量'])) {
    return [
      _pic('balance', '哪一邊比較重', '天平沉下去的那一邊比較重。重量要用公斤或公克。'),
    ];
  }
  if (_has(title, ['公升', '毫升', '容量', '容積'])) {
    return [
      _pic('cups', '裝多少', '看水面有多高。1 公升等於 1000 毫升。'),
    ];
  }
  // 「比長短」只練拉直、一端對齊，不教尺與公分。
  if (title.contains('比長短') ||
      (title.contains('長短') && !_has(title, ['公分', '公尺', '毫米']))) {
    return [
      _pic(
        'compareLength',
        '一端對齊再比',
        '兩樣東西先拉直，左端靠齊。右端伸出比較多的比較長；兩端都齊就是一樣長。',
      ),
    ];
  }
  // 同名「長度」可能是一下非標準單位，也可能是高年級公里換算。
  if (title == '長度' && text.contains('公里')) {
    return [
      _pic('road', '比較長的路', '量很長的路用公里。1 公里比 1 公尺長很多。'),
    ];
  }
  // 一下「長度／有多長」用積木、迴紋針等同一單位，還不到公分尺。
  if (_has(title, ['有多長']) ||
      (title == '長度' && !_has(text, ['公分', '公尺', '毫米', '公里']))) {
    return [
      _pic(
        'informalLength',
        '用一樣的單位量',
        '選一樣長的積木，一個接一個排，中間不留空。數有幾個，就是幾個積木長。',
      ),
    ];
  }
  if (_has(title, ['毫米'])) {
    return [
      _pic('ruler', '看小格子', '尺上 1 公分有 10 小格，每一小格是 1 毫米。'),
    ];
  }
  if (_has(title, ['公尺']) && _has(title, ['公分'])) {
    return [
      _pic(
        'ruler',
        '公尺和公分',
        '量比較長的路用公尺，量比較短的東西用公分。1 公尺比 1 公分長很多。',
      ),
    ];
  }
  if (_has(title, ['公尺'])) {
    return [
      _pic('ruler', '用公尺量', '量教室、操場這類比較長的距離，常用公尺。'),
    ];
  }
  if (_has(title, ['公分', '量長', '量長度', '認識公分', '幾公分'])) {
    return [
      _pic('ruler', '用尺量', '從 0 開始量到 6，這段是 6 公分。'),
    ];
  }
  if (_has(title, ['錢', '元'])) {
    return [
      _pic('coins', '合起來多少元', '10 元加 5 元加 1 元，合起來是 16 元。'),
    ];
  }
  if (_has(title, ['月', '年', '星期', '幾日'])) {
    return [
      _pic('calendar', '月曆', '一個月一格一格數。先找月份，再找幾號。'),
    ];
  }
  if (_has(title, ['時間', '鐘', '幾時', '幾分'])) {
    if (title.contains('乘') || title.contains('除')) {
      return [
        _pic('clock', '鐘面上的針', '短針指幾就是幾點，長針指 12 是整點，指 6 是 30 分。'),
        _pic('mul', '幾個幾', '時間也可以分組算。3 組、每組 4，就是 3×4。'),
      ];
    }
    // 一年級「幾點鐘／讀鐘錶／時間」只讀整點，不先講 30 分。
    if (_isWholeHourClock(title, text)) {
      return [
        _pic('clockHour', '讀整點', '長針指著 12 才是整點。短針指幾，就是幾點鐘。'),
      ];
    }
    return [
      _pic('clock', '鐘面上的針', '短針指幾就是幾點。長針指 12 是整點，指 6 是 30 分。'),
    ];
  }
  if (title.contains('規律')) {
    return [
      _pic('pattern', '接著會是什麼', '圓、方、圓、方，下一個還是圓。先找重複的部分。'),
    ];
  }
  if (title.contains('可能性')) {
    return [
      _pic('chance', '會不會發生', '一定會、可能會、不可能。先看有沒有機會，再比哪一個機會比較大。'),
    ];
  }
  if (title.contains('複習')) {
    return [
      _pic('steps', '回到算式', '複習時先看是哪一種計算，再一步一步寫出來。'),
    ];
  }
  if (title.contains('概數')) {
    return [
      _pic('round', '大約是多少', '17 比較靠近 20，所以約成 20。先看它離哪一個比較近。'),
    ];
  }
  if (title.contains('直式') || title.contains('進位') || title.contains('借位')) {
    return [
      _pic('column', '直式怎麼加', '個位 8+5＝13，個位寫 3，1 進到十位。十位 1+2 再加進位的 1 是 4。'),
    ];
  }
  if (_has(title, ['步驟', '解題', '四則', '併式'])) {
    return [
      _pic('steps', '一步一步算', '先算括號或先遇到的一步，寫下結果，再做下一步。'),
    ];
  }
  if (_has(title, ['除', '平分', '分裝', '分東西', '分分看'])) {
    if (title.contains('乘')) {
      return [
        _pic('mul', '幾個幾', '3 排、每排 4 個，就是 3×4＝12。'),
        _pic('div', '平分', '12 個分給 3 人，每人 4 個。乘法倒過來就是除法。'),
      ];
    }
    return [
      _pic('div', '平分', '12 個分給 3 人，每人一樣多，是 4 個。'),
    ];
  }
  if (_has(title, ['乘', '九九'])) {
    return [
      _pic('mul', '幾個幾', '3 排、每排 4 個，合起來 12 個。乘法是同數連加。'),
    ];
  }
  if (title.contains('加') && title.contains('減')) {
    return [
      _pic('addsub', '加和減', '5 個再拿來 3 個是 8 個。8 個拿走 3 個，剩下 5 個。'),
    ];
  }
  if (title.contains('加') || title.contains('分與合')) {
    return [
      _pic('add', '加起來', '5 個再拿來 3 個，合起來是 8 個。'),
    ];
  }
  if (title.contains('減')) {
    return [
      _pic('sub', '拿掉', '8 個劃掉 3 個，剩下 5 個。'),
    ];
  }
  // 第一課「數到 10／10 以內」只練點數與湊十，不教十位個位或進位。
  if (_countsToTen(title)) {
    return [
      _pic(
        'countTen',
        '數到 10',
        '一個一個點，從 1 數到 10。也可以 4 和 6 合起來湊成 10；這一課先停在 10。',
      ),
    ];
  }
  if (title.contains('數到') || title.contains('以內的數')) {
    return [
      _pic('place', '十和一', '2 個十和 3 個一合起來是 23。左邊是十，右邊是一。'),
    ];
  }
  if (title.contains('順序') || title.contains('多少')) {
    return [
      _pic('order', '比多少', '點點愈多的那邊比較多。可以一個對一個，看誰有多出來。'),
    ];
  }
  if (title.contains('數量') && title.contains('關係')) {
    return [
      _pic('ratio', '兩個量', '一邊 2 份、一邊 3 份。先看各是多少，再看差幾份。'),
    ];
  }
  if (title.contains('大單位')) {
    return [
      _pic('units', '用哪一個單位', '量長度用公尺，量重量用公斤，量容量用公升。'),
    ];
  }
  if (_has(title, ['應用', '計算'])) {
    return [
      _pic('steps', '一步一步算', '先找出題目給的兩個數，決定要加、減、乘或除，再寫出算式。'),
    ];
  }
  return const [];
}

List<LessonBlock> _science(String title) {
  if (title.contains('植物') && title.contains('動物')) {
    return [
      _pic('chain', '誰吃誰', '草被兔吃，兔被鷹吃。箭頭指向吃的那一方。'),
    ];
  }
  if (_has(title, ['動物', '生物', '生態', '繁殖'])) {
    if (title.contains('住') || title.contains('哪')) {
      return [
        _pic('homes', '住在哪裡', '有的住水裡，有的住陸上，有的在空中飛。'),
      ];
    }
    return [
      _pic('chain', '生物怎麼活', '生物需要地方住，也會吃東西、長大、再生下一代。'),
    ];
  }
  if (_has(title, ['電路', '電磁', '電與'])) {
    return [
      _pic('circuit', '電流通路', '電池、電線和燈泡接成一個圈，燈才會亮。斷掉就不會亮。'),
    ];
  }
  if (title.contains('磁')) {
    return [
      _pic('magnet', '磁鐵的兩端', 'N 和 S 靠近會吸住。兩個 N 靠近會推開。'),
    ];
  }
  if (title.contains('聲') && title.contains('光')) {
    return [
      _pic('sound', '聲音會傳', '敲下去會振動，振動傳過來，耳朵才聽得到。'),
      _pic('light', '光和影子', '光直線走。擋住光的地方，後面就出現影子。'),
    ];
  }
  if (title.contains('聲')) {
    return [
      _pic('sound', '聲音會傳', '敲下去會振動。振動傳得愈遠，聽起來愈小。'),
    ];
  }
  if (title.contains('光')) {
    return [
      _pic('light', '光和影子', '光直線走。物體擋住光，後面比較暗的就是影子。'),
    ];
  }
  if (title.contains('酸鹼') || title.contains('酸') && title.contains('鹼')) {
    return [
      _pic('ph', '酸和鹼', '酸酸的和鹼性的不能都當成水。要用方法分辨，再小心使用。'),
    ];
  }
  if (_has(title, ['太陽', '月亮', '月相', '星星', '星空', '宇宙', '白天', '夜晚', '天空'])) {
    return [
      _pic('daynight', '白天和夜晚', '太陽出來是白天，月亮和星星比較容易在夜晚看見。'),
    ];
  }
  if (_has(title, ['岩石', '礦', '大地', '地表', '岩層', '化石'])) {
    return [
      _pic('layers', '一層一層', '地表下面有不同的層。化石常常留在很久以前的岩層裡。'),
    ];
  }
  if (_has(title, ['力', '機械', '槓桿', '輪軸', '運動'])) {
    return [
      _pic('lever', '用力的位置', '支點放對地方，小力也可以抬起重的東西。'),
    ];
  }
  if (_has(title, ['熱', '溫度'])) {
    return [
      _pic('thermo', '溫度升高', '溫度計的紅線愈高，表示愈熱。受熱的東西可能變大或改變樣子。'),
    ];
  }
  if (title.contains('材料')) {
    return [
      _pic('materials', '用什麼做的', '木頭、布、金屬摸起來不一樣，能做的事也不一樣。'),
    ];
  }
  if (title.contains('實驗')) {
    return [
      _pic('experiment', '做實驗', '先看、再做、最後記下來。改變一件事，再看結果有沒有變。'),
    ];
  }
  if (_has(title, ['水', '溶解', '冰', '廚房', '物質'])) {
    return [
      _pic('states', '水的三種樣子', '冰是固體，水是液體，水蒸氣是氣體。變熱或變冷，樣子會換。'),
    ];
  }
  if (_has(title, ['植物', '農', '田', '種菜'])) {
    return [
      _pic('plant', '植物的身體', '花、葉、莖、根各做不同的事。根吸水，葉接受陽光。'),
    ];
  }
  if (_has(title, ['天氣', '氣候', '風', '空氣'])) {
    return [
      _pic('weather', '今天的天氣', '先看是晴天、多雲還是下雨，再決定衣服和活動。'),
    ];
  }
  if (title.contains('感官')) {
    return [
      _pic('senses', '用感官觀察', '眼睛看、耳朵聽、鼻子聞、手去摸。一次說一種感覺。'),
    ];
  }
  if (_has(title, ['地球', '環境', '永續', '能源', '能量', '回收'])) {
    return [
      _pic('earth', '保護地球', '少用、再用、回收。能源用完不會馬上回來，所以要節省。'),
    ];
  }
  return const [];
}

List<LessonBlock> _social(String title) {
  if (_has(title, ['民主', '公民', '法律', '權利', '規則', '自治', '義務', '規範', '法治', '媒體', '公共'])) {
    return [
      _pic('vote', '一起決定', '大家有規則，也有權利。做決定時要聽彼此的理由。'),
    ];
  }
  if (_has(title, ['產業', '工作', '經濟', '消費', '儲蓄', '貿易', '選擇', '行業', '各行'])) {
    return [
      _pic('market', '要買還是存', '錢可以換需要的東西，也可以先存起來。先想需要什麼。'),
    ];
  }
  if (title.contains('安全')) {
    return [
      _pic('safe', '先停再看', '過馬路或使用工具時，先停下，看兩邊，聽有沒有車。'),
    ];
  }
  if (title.contains('交通')) {
    return [
      _pic('road', '怎麼去', '走路、騎車、坐車，走的路不一樣。先看要去哪裡。'),
    ];
  }
  if (_has(title, ['清', '航海', '近代', '歷史', '變遷', '開發', '史前', '開港', '帝國', '原住', '故事', '未來', '畢業'])) {
    return [
      _pic('timeline', '以前和現在', '左邊是比較早的事，右邊是後來的事。先排順序再比較。'),
    ];
  }
  if (_has(title, ['環境', '永續', '資源', '土地', '守護'])) {
    return [
      _pic('earth', '人和環境', '人使用土地和資源，也要讓以後還能用。'),
    ];
  }
  if (_has(title, ['位置', '地形', '地理', '家鄉', '居住', '地方', '地圖', '世界', '洲', '風貌', '氣候', '全球', '國際', '關連', '交流', '社區'])) {
    return [
      _pic('compass', '哪一個方向', '上北、下南、左西、右東。先定方向，再找地方。'),
    ];
  }
  if (title.contains('臺灣') || title.contains('台灣')) {
    return [
      _pic('island', '我們在哪裡', '臺灣是海中的島。先找北方，再看自己在島的哪一帶。'),
    ];
  }
  if (_has(title, ['人口', '都市', '居民'])) {
    return [
      _pic('people', '人多不多', '人聚在一起會形成社區和都市。人多的地方，生活需求也多。'),
    ];
  }
  if (_has(title, ['節慶', '文化', '傳統', '多元'])) {
    return [
      _pic('festival', '不同的日子', '節慶有自己的食物和活動。不同文化可以一起被尊重。'),
    ];
  }
  if (title.contains('綜合')) {
    return [
      _pic('school', '把學過的用出來', '綜合活動是把看過、做過的事連起來，再說給別人聽。'),
    ];
  }
  if (_has(title, ['家庭', '家人', '學校', '學習', '童年', '角色', '相處', '倫理', '互動', '成長', '共好'])) {
    return [
      _pic('family', '我和別人', '家裡、學校都有一起生活的人。先聽，再說自己的想法。'),
    ];
  }
  if (title.contains('我')) {
    return [
      _pic('family', '我在哪裡', '先看自己和身邊的人，再看我們一起做的事。'),
    ];
  }
  return const [];
}

List<LessonBlock> _english(String title) {
  final lower = title.toLowerCase();
  if (lower.contains('time') || lower.contains('day') || lower.contains('get up')) {
    return [
      _pic('clock', '現在幾點', '短針指時刻，長針指分鐘。英文可以問 What time is it?'),
    ];
  }
  if (lower.contains('color') || lower.contains('colour') || RegExp(r'\bred\b').hasMatch(lower)) {
    return [
      _pic('colors', '這是什麼顏色', '先指出顏色，再說 It is red. 紅色、黃色、藍色、綠色。'),
    ];
  }
  if (lower.contains('weather') ||
      lower.contains('season') ||
      lower.contains('spring') ||
      lower.contains('rain')) {
    return [
      _pic('weather', '今天天氣', '晴天、多雲、下雨，用英文先說看到的天氣。'),
    ];
  }
  if (lower.contains('family')) {
    return [
      _pic('family', '我的家人', '指著人說 This is my family. 再說是誰。'),
    ];
  }
  if (lower.contains('hungry') ||
      lower.contains('apple') ||
      lower.contains('food') ||
      lower.contains('water') ||
      lower.contains('drink') ||
      lower.contains('eat')) {
    return [
      _pic('food', '想吃什麼', '看到食物再說想要什麼。I want some water. 是想要水。'),
    ];
  }
  if (lower.contains('cat') || lower.contains('dog') || lower.contains('animal')) {
    return [
      _pic('animal', '這是什麼動物', '先看是貓還是狗，再回答 Is it a cat? Yes, it is.'),
    ];
  }
  if (lower.contains('school') ||
      lower.contains('library') ||
      lower.contains('subject') ||
      lower.contains('bag') ||
      lower.contains('teacher') ||
      lower.contains('class')) {
    return [
      _pic('school', '在學校', '書包、教室、圖書館都是學校生活。先說地方，再說在做什麼。'),
    ];
  }
  if (lower.contains('how many') || lower.contains('how much')) {
    return [
      _pic(lower.contains('much') ? 'coins' : 'count', '先數一數', 'How many 問有幾個，How much 常問多少錢。先數再回答。'),
    ];
  }
  if (lower.contains('how tall') || lower.contains('how long') || lower.contains('how old')) {
    return [
      _pic(lower.contains('old') ? 'age' : 'ruler', '量一量', 'How tall、How long 是在問長度。How old 是在問幾歲。'),
    ];
  }
  if (lower.contains('where')) {
    return [
      _pic('compass', '在哪裡', 'Where 是在問地方。先看方向，再回答地點。'),
    ];
  }
  if (lower.contains('earth') || lower.contains('save')) {
    return [
      _pic('earth', '保護地球', 'Save 是節省、保護。少浪費水，就是在幫忙地球。'),
    ];
  }
  if (lower.contains('bigger') || lower.contains('tall')) {
    return [
      _pic('order', '哪一個比較大', '比比看哪一邊比較多、比較大，再用 bigger 說出來。'),
    ];
  }
  if (lower.contains('swim') ||
      lower.contains('dance') ||
      lower.contains('doing') ||
      lower.contains('going') ||
      lower.contains('go to')) {
    return [
      _pic('action', '正在做什麼', '圖裡的人在移動。英文用 am、is、are 加 doing，表示正在做。'),
    ];
  }
  if (lower.contains('cold') || lower.contains('feel') || lower.contains('sick')) {
    return [
      _pic('senses', '身體的感覺', '冷、累、不舒服，先說感覺，再說需要什麼。'),
    ];
  }
  if (lower.contains('fair')) {
    return [
      _pic('balance', '公不公平', '兩邊一樣多才公平。先看兩邊是否一樣。'),
    ];
  }
  if (lower.contains('weekend') ||
      lower.contains('vacation') ||
      lower.contains('party') ||
      lower.contains('year') ||
      lower.contains('finished')) {
    return [
      _pic('calendar', '哪一天', '週末、假期、明年，都要先找到是哪一天。'),
    ];
  }
  return [
    _pic(
      'talk',
      '跟著說',
      '先看對話框裡的句子，再大聲讀一次，最後換一個詞自己說。',
      trailing: title,
    ),
  ];
}

List<LessonBlock> _chinese(String title) {
  if (title.contains('雨')) {
    return [_pic('weather', '下雨了', '雲變多、雨落下來。讀課文時，把看到的天氣說出來。')];
  }
  if (title.contains('月')) {
    return [_pic('moon', '月亮', '圓圓的是滿月。課文如果寫到月亮，就先想它看起來的樣子。')];
  }
  if (_has(title, ['動物', '螞蟻', '蟋蟀'])) {
    return [_pic('animal', '動物', '先看是什麼動物，再說它在做什麼。')];
  }
  if (_has(title, ['春', '花', '植物', '自然'])) {
    return [_pic('plant', '看到的自然', '花、葉、莖、根。讀的時候指出課文寫到哪一部分。')];
  }
  if (_has(title, ['家', '母', '朋友'])) {
    return [_pic('family', '一起的人', '課文裡的人是誰，他們在做什麼，先用圖想一遍。')];
  }
  if (_has(title, ['海', '山', '臺灣', '台灣', '世界', '家鄉'])) {
    return [_pic('island', '這是哪裡', '先想地方的樣子，再讀課文怎麼描寫那裡。')];
  }
  if (title.contains('書') || title.contains('讀')) {
    return [_pic('book', '打開書', '從題目讀到句子，再把重要的詞說出來。')];
  }
  if (title.contains('節')) {
    return [_pic('festival', '過節', '節日有特別的食物和活動。讀的時候把它找出來。')];
  }
  if (title.contains('學校')) {
    return [_pic('school', '在學校', '學校裡有教室、同學和一天的活動。')];
  }
  if (title.contains('環保') || title.contains('地球')) {
    return [_pic('earth', '愛護地方', '少浪費、再使用。課文如果說到保護，就找出做法。')];
  }
  if (title.contains('色')) {
    return [_pic('colors', '有哪些顏色', '先把顏色點出來，再看課文用顏色說什麼。')];
  }
  return const [];
}
