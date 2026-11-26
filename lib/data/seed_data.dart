import '../models/chef.dart';
import '../models/dish.dart';
import '../models/region.dart';

const List<CuisineRegion> seedRegions = [
  CuisineRegion(
    id: 1,
    code: 'harbin',
    name: 'Дунбэйская (Харбин)',
    chineseName: '东北菜',
    description:
        'Кухня Северо-Востока Китая (Харбин, Хэйлунцзян): щедрые порции, хрустящий крахмальный кляр, кисло-сладкие соусы и богатые закуски.',
  ),
  CuisineRegion(
    id: 2,
    code: 'sichuan',
    name: 'Сычуаньская',
    chineseName: '川菜',
    description:
        'Знаменита эффектом «мала» — сочетанием жгучего чили и вызывающего лёгкое онемение сычуаньского перца хуацзяо.',
  ),
  CuisineRegion(
    id: 3,
    code: 'canton',
    name: 'Кантонская (Гуандун)',
    chineseName: '粤菜',
    description:
        'Эталон южной гастрономии: димсамы, блюда на пару, хрустящая глазированная утка и акцент на естественной свежести продуктов.',
  ),
  CuisineRegion(
    id: 4,
    code: 'beijing',
    name: 'Пекинская',
    chineseName: '京菜',
    description:
        'Наследие императорской кухни: утка по-пекински, блюда на открытом огне и сытная пшеничная лапша с соевыми пастами.',
  ),
  CuisineRegion(
    id: 5,
    code: 'hunan',
    name: 'Хунаньская',
    chineseName: '湘菜',
    description:
        'Прямая, насыщенная острота свежего и маринованного чили без онемения, копчёности и быстрая обжарка на сильном огне.',
  ),
  CuisineRegion(
    id: 6,
    code: 'shanghai',
    name: 'Шанхайская и Цзянсу',
    chineseName: '沪菜 / 苏菜',
    description:
        'Изящная подача, томление в густом сладковатом «красном соусе» хуншао и тончайшие суповые пельмени сяолунбао.',
  ),
  CuisineRegion(
    id: 7,
    code: 'fujian',
    name: 'Фуцзяньская',
    chineseName: '闽菜',
    description:
        'Искусство сложных прозрачных бульонов, деликатная работа с морепродуктами и лёгкие кисло-сладкие ноты.',
  ),
  CuisineRegion(
    id: 8,
    code: 'shandong',
    name: 'Шаньдунская',
    chineseName: '鲁菜',
    description:
        'Древнейшая из северных школ: морепродукты Бохайского залива, густые соусы и мастерская техника быстрого вока.',
  ),
  CuisineRegion(
    id: 9,
    code: 'xinjiang',
    name: 'Синьцзянская (Уйгурская)',
    chineseName: '新疆菜',
    description:
        'Кухня Великого шёлкового пути: баранина на углях с зирой, тянутая лапша лагман, пряный цомянь и лепёшки из тандыра.',
  ),
];

const List<Chef> seedChefs = [
  Chef(
    id: 1,
    fullName: 'Ван Цзяньго',
    hometown: 'Харбин, пров. Хэйлунцзян',
    specialtyRegionId: 1,
    rank: 'Бренд-шеф',
    experienceYears: 24,
    bio: 'Потомственный повар из Харбина, 15 лет работал в ресторанах старого города Даоли. Специализируется на классическом гобаожоу и холодных закусках Дунбэя.',
  ),
  Chef(
    id: 2,
    fullName: 'Чэнь Минхэ',
    hometown: 'Чэнду, пров. Сычуань',
    specialtyRegionId: 2,
    rank: 'Мастер вока',
    experienceYears: 18,
    bio: 'Выпускник Сычуаньского института кулинарии. Лично отбирает сычуаньский перец и ферментированную бобовую пасту писянь доубаньцзян.',
  ),
  Chef(
    id: 3,
    fullName: 'Лян Вэйцзе',
    hometown: 'Гуанчжоу, пров. Гуандун',
    specialtyRegionId: 3,
    rank: 'Мастер димсамов',
    experienceYears: 21,
    bio: 'Специалист по утреннему чаепитию «ямча» и кантонскому жаркому. Отвечает за линейку паровых димсамов и хрустящую свинину чашао.',
  ),
  Chef(
    id: 4,
    fullName: 'Чжао Дэлинь',
    hometown: 'Пекин',
    specialtyRegionId: 4,
    rank: 'Шеф-повар горячего цеха',
    experienceYears: 26,
    bio: 'Мастер запекания утки по-пекински на фруктовых дровах и приготовления традиционной лапши чжацзянмянь.',
  ),
  Chef(
    id: 5,
    fullName: 'Пэн Сяолун',
    hometown: 'Чанша, пров. Хунань',
    specialtyRegionId: 5,
    rank: 'Мастер вока',
    experienceYears: 14,
    bio: 'Специалист по огненной хунаньской кухне, копчёным деликатесам и блюдам с ферментированным чили доучи.',
  ),
  Chef(
    id: 6,
    fullName: 'Шэнь Юйлин',
    hometown: 'Шанхай',
    specialtyRegionId: 6,
    rank: 'Су-шеф',
    experienceYears: 16,
    bio: 'Эксперт по шанхайскому томлению в красном соусе и лепке сяолунбао с 18 защипами на каждом пельмене.',
  ),
  Chef(
    id: 7,
    fullName: 'Линь Гоцин',
    hometown: 'Фучжоу, пров. Фуцзянь',
    specialtyRegionId: 7,
    rank: 'Шеф супового цеха',
    experienceYears: 19,
    bio: 'Специалист по многочасовым прозрачным бульонам, морским гребешкам и блюдам из креветок.',
  ),
  Chef(
    id: 8,
    fullName: 'Сунь Чжэньхай',
    hometown: 'Циндао, пров. Шаньдун',
    specialtyRegionId: 8,
    rank: 'Шеф рыбного цеха',
    experienceYears: 22,
    bio: 'Мастер работы с морепродуктами Жёлтого моря и классическими шаньдунскими соусами.',
  ),
  Chef(
    id: 9,
    fullName: 'Абдулла Турсун',
    hometown: 'Урумчи, Синьцзян',
    specialtyRegionId: 9,
    rank: 'Мастер мангала и лапши',
    experienceYears: 15,
    bio: 'Виртуоз ручной тянутой лапши лагман и пряных шашлычков из баранины с зирой и кунжутом.',
  ),
];

const List<Dish> seedDishes = [
  // --- 1. Дунбэйская / Харбинская (regionId: 1) ---
  Dish(
    id: 1,
    articleCode: 'DB-001',
    title: 'Свинина Гобаожоу',
    originalTitle: '锅包肉 (Guōbāoròu)',
    regionId: 1,
    chefId: 1,
    category: DishCategory.hotMains,
    spicinessLevel: 0,
    price: 780,
    weightGrams: 450,
    description:
        'Визитная карточка Харбина: тонкие ломтики свиной вырезки в хрустящем картофельном кляре под янтарным кисло-сладким соусом с имбирём и кинзой.',
  ),
  Dish(
    id: 2,
    articleCode: 'DB-002',
    title: 'Салат «Харбин»',
    originalTitle: '哈尔滨大拉皮 (Hāěrbīn Dàlāpí)',
    regionId: 1,
    chefId: 1,
    category: DishCategory.coldAppetizers,
    spicinessLevel: 1,
    price: 540,
    weightGrams: 420,
    description:
        'Широкая прозрачная лапша из картофельного крахмала с огурцом, морковью, пекинской капустой, кинзой и кунжутно-чесночной заправкой.',
  ),
  Dish(
    id: 3,
    articleCode: 'DB-003',
    title: 'Чисанчи (Баклажаны, картофель и перец)',
    originalTitle: '地三鲜 (Dìsānxiān)',
    regionId: 1,
    chefId: 1,
    category: DishCategory.hotMains,
    spicinessLevel: 0,
    price: 620,
    weightGrams: 480,
    isVegetarian: true,
    description:
        '«Три земные свежести» — обжаренные на сильном огне баклажаны, картофель и сладкий зелёный перец в глянцевом чесночно-соевом соусе.',
  ),
  Dish(
    id: 4,
    articleCode: 'DB-004',
    title: 'Харбинские пельмени со свининой и черемшой',
    originalTitle: '东北水饺 (Dōngběi Shuǐjiǎo)',
    regionId: 1,
    chefId: 1,
    category: DishCategory.dimSum,
    spicinessLevel: 0,
    price: 590,
    weightGrams: 360,
    description:
        'Сочные отварные пельмени ручной лепки по северо-восточному рецепту, подаются с чёрным рисовым уксусом и чесночным маслом.',
  ),

  // --- 2. Сычуаньская (regionId: 2) ---
  Dish(
    id: 5,
    articleCode: 'SC-001',
    title: 'Курица Гунбао с арахисом',
    originalTitle: '宫保鸡丁 (Gōngbǎo Jīdīng)',
    regionId: 2,
    chefId: 2,
    category: DishCategory.hotMains,
    spicinessLevel: 3,
    price: 740,
    weightGrams: 380,
    description:
        'Кубики куриного филе, обжаренные в воке с жареным арахисом, сушёным чили, луком-пореем и сычуаньским перцем.',
  ),
  Dish(
    id: 6,
    articleCode: 'SC-002',
    title: 'Мапо Тофу по-сычуаньски',
    originalTitle: '麻婆豆腐 (Mápó Dòufu)',
    regionId: 2,
    chefId: 2,
    category: DishCategory.hotMains,
    spicinessLevel: 4,
    price: 650,
    weightGrams: 400,
    description:
        'Нежный шёлковый тофу в густом пряном соусе на основе ферментированной пасты доубаньцзян с рубленой говядиной и перцем хуацзяо.',
  ),
  Dish(
    id: 7,
    articleCode: 'SC-003',
    title: 'Битые огурцы с чесноком и чили',
    originalTitle: '拍黄瓜 (Pāi Huángguā)',
    regionId: 2,
    chefId: 2,
    category: DishCategory.coldAppetizers,
    spicinessLevel: 2,
    price: 420,
    weightGrams: 260,
    isVegetarian: true,
    description:
        'Хрустящие свежие огурцы в маринаде из чёрного уксуса, кунжутного масла, дробленого чеснока и масла чили.',
  ),
  Dish(
    id: 8,
    articleCode: 'SC-004',
    title: 'Лапша Даньдань с кунжутным соусом',
    originalTitle: '担担面 (Dàndànmiàn)',
    regionId: 2,
    chefId: 2,
    category: DishCategory.noodlesAndRice,
    spicinessLevel: 4,
    price: 610,
    weightGrams: 350,
    description:
        'Пшеничная лапша в орехово-кунжутном бульоне с пряным мясным фаршем, маринованной зеленью яцай и острым маслом.',
  ),

  // --- 3. Кантонская / Гуандунская (regionId: 3) ---
  Dish(
    id: 9,
    articleCode: 'GD-001',
    title: 'Димсамы Хар Гау с тигровыми креветками',
    originalTitle: '虾饺 (Xiājiǎo)',
    regionId: 3,
    chefId: 3,
    category: DishCategory.dimSum,
    spicinessLevel: 0,
    price: 690,
    weightGrams: 220,
    description:
        'Классические кантонские димсамы в полупрозрачном крахмальном тесте с цельными тигровыми креветками и побегами бамбука.',
  ),
  Dish(
    id: 10,
    articleCode: 'GD-002',
    title: 'Свинина Чашао в медовой глазури',
    originalTitle: '叉烧 (Chāshāo)',
    regionId: 3,
    chefId: 3,
    category: DishCategory.hotMains,
    spicinessLevel: 0,
    price: 890,
    weightGrams: 320,
    description:
        'Запечённая свиная шея в маринаде из соуса хойсин, ферментированного красного тофу и цветочного мёда.',
  ),
  Dish(
    id: 11,
    articleCode: 'GD-003',
    title: 'Суп с вонтонами и креветками',
    originalTitle: '鲜虾云吞面 (Xiānxiā Yúntūn Miàn)',
    regionId: 3,
    chefId: 3,
    category: DishCategory.soups,
    spicinessLevel: 0,
    price: 640,
    weightGrams: 420,
    description:
        'Прозрачный курино-креветочный бульон с тонкими вонтонами, яичной лапшой и зелёным луком.',
  ),

  // --- 4. Пекинская (regionId: 4) ---
  Dish(
    id: 12,
    articleCode: 'BJ-001',
    title: 'Утка по-пекински (половина тушки)',
    originalTitle: '北京烤鸭 (Běijīng Kǎoyā)',
    regionId: 4,
    chefId: 4,
    category: DishCategory.hotMains,
    spicinessLevel: 0,
    price: 2150,
    weightGrams: 650,
    description:
        'Хрустящая карамелизованная утка из печи. Подаётся с тонкими паровыми блинчиками, соломкой огурца, луком-пореем и соусом тяньмяньцзян.',
  ),
  Dish(
    id: 13,
    articleCode: 'BJ-002',
    title: 'Лапша Чжацзянмянь по-пекински',
    originalTitle: '老北京炸酱面 (Lǎo Běijīng Zhájiàngmiàn)',
    regionId: 4,
    chefId: 4,
    category: DishCategory.noodlesAndRice,
    spicinessLevel: 1,
    price: 580,
    weightGrams: 410,
    description:
        'Упругая пшеничная лапша с обжаренным в сладкой бобовой пасте мясным соусом и семью видами свежих овощей.',
  ),

  // --- 5. Хунаньская (regionId: 5) ---
  Dish(
    id: 14,
    articleCode: 'HN-001',
    title: 'Свинина по-хунаньски с зелёным чили',
    originalTitle: '湖南小炒肉 (Húnán Xiǎochǎoròu)',
    regionId: 5,
    chefId: 5,
    category: DishCategory.hotMains,
    spicinessLevel: 5,
    price: 760,
    weightGrams: 370,
    description:
        'Тонко нарезанная грудинка, стремительно обжаренная в воке со свежим зелёным перцем чили, чесноком и ферментированными чёрными бобами.',
  ),
  Dish(
    id: 15,
    articleCode: 'HN-002',
    title: 'Говядина с маринованным перцем «Глаз дракона»',
    originalTitle: '野山椒炒牛肉 (Yěshānjiāo Chǎo Niúròu)',
    regionId: 5,
    chefId: 5,
    category: DishCategory.hotMains,
    spicinessLevel: 5,
    price: 880,
    weightGrams: 360,
    description:
        'Мраморная говядина в воке с острым квашеным перцем, имбирём и сельдереем.',
  ),

  // --- 6. Шанхайская и Цзянсу (regionId: 6) ---
  Dish(
    id: 16,
    articleCode: 'SH-001',
    title: 'Сяолунбао с бульоном и свининой',
    originalTitle: '上海小笼包 (Shànghǎi Xiǎolóngbāo)',
    regionId: 6,
    chefId: 6,
    category: DishCategory.dimSum,
    spicinessLevel: 0,
    price: 670,
    weightGrams: 260,
    description:
        'Знаменитые шанхайские паровые пельмени с насыщенным горячим бульоном внутри, подаются с тонкой соломкой имбиря и чёрным уксусом.',
  ),
  Dish(
    id: 17,
    articleCode: 'SH-002',
    title: 'Свинина Хуншао по-шанхайски',
    originalTitle: '上海红烧肉 (Shànghǎi Hóngshāoròu)',
    regionId: 6,
    chefId: 6,
    category: DishCategory.hotMains,
    spicinessLevel: 0,
    price: 840,
    weightGrams: 380,
    description:
        'Тающая во рту свиная грудинка, медленно томлёная в карамели, шаосинском вине, соевом соусе и бадьяне.',
  ),
  Dish(
    id: 18,
    articleCode: 'SH-003',
    title: 'Жареный рис по-янчжоуски',
    originalTitle: '扬州炒饭 (Yángzhōu Chǎofàn)',
    regionId: 6,
    chefId: 6,
    category: DishCategory.noodlesAndRice,
    spicinessLevel: 0,
    price: 560,
    weightGrams: 390,
    description:
        'Рассыпчатый рис в воке с креветками, яйцом, зелёным горошком, ветчиной и зелёным луком.',
  ),

  // --- 7. Фуцзяньская (regionId: 7) ---
  Dish(
    id: 19,
    articleCode: 'FJ-001',
    title: 'Суп «Будда прыгает через стену» (малая порция)',
    originalTitle: '佛跳墙 (Fótiàoqiáng)',
    regionId: 7,
    chefId: 7,
    category: DishCategory.soups,
    spicinessLevel: 0,
    price: 1490,
    weightGrams: 400,
    description:
        'Легендарный фуцзяньский деликатесный суп на наваристом золотистом бульоне с морским гребешком, грибами шиитаке, креветками и перепелиным яйцом.',
  ),
  Dish(
    id: 20,
    articleCode: 'FJ-002',
    title: 'Свинина в личи-соусе по-фучжоуски',
    originalTitle: '荔枝肉 (Lìzhīròu)',
    regionId: 7,
    chefId: 7,
    category: DishCategory.hotMains,
    spicinessLevel: 0,
    price: 750,
    weightGrams: 370,
    description:
        'Кусочки свинины с насечками, при жарке напоминающие плоды личи, в ароматном томатно-рисовом кисло-сладком соусе.',
  ),

  // --- 8. Шаньдунская (regionId: 8) ---
  Dish(
    id: 21,
    articleCode: 'SD-001',
    title: 'Карп в кисло-сладком соусе по-шаньдунски',
    originalTitle: '糖醋鲤鱼 (Tángcù Lǐyú)',
    regionId: 8,
    chefId: 8,
    category: DishCategory.hotMains,
    spicinessLevel: 0,
    price: 1380,
    weightGrams: 720,
    description:
        'Цельный карп с хрустящей корочкой, поданный в форме прыгающей рыбы под густым кисло-сладким соусом.',
  ),
  Dish(
    id: 22,
    articleCode: 'SD-002',
    title: 'Салат с древесными грибами муэр и кинзой',
    originalTitle: '凉拌木耳 (Liángbàn Mùěr)',
    regionId: 8,
    chefId: 8,
    category: DishCategory.coldAppetizers,
    spicinessLevel: 1,
    price: 460,
    weightGrams: 270,
    isVegetarian: true,
    description:
        'Хрустящие чёрные древесные грибы в кунжутно-уксусной заправке с чесноком, свежей кинзой и сладким перцем.',
  ),

  // --- 9. Синьцзянская / Уйгурская (regionId: 9) ---
  Dish(
    id: 23,
    articleCode: 'XJ-001',
    title: 'Шашлычки из баранины Чуаньр с зирой',
    originalTitle: '新疆羊肉串 (Xīnjiāng Yángròuchuàn)',
    regionId: 9,
    chefId: 9,
    category: DishCategory.hotMains,
    spicinessLevel: 2,
    price: 790,
    weightGrams: 280,
    description:
        'Ароматные шпажки из молодой баранины, обжаренные на углях с щедрой посыпкой из кумина (зиры), кунжута и хлопьев чили.',
  ),
  Dish(
    id: 24,
    articleCode: 'XJ-002',
    title: 'Синьцзянский Дапаньцзи (Большая тарелка курицы)',
    originalTitle: '新疆大盘鸡 (Xīnjiāng Dàpánjī)',
    regionId: 9,
    chefId: 9,
    category: DishCategory.noodlesAndRice,
    spicinessLevel: 3,
    price: 960,
    weightGrams: 680,
    description:
        'Тушёная в пряном соусе курица с картофелем, сладким перцем и бадьяном, подаётся поверх широкой домашней лапши.',
  ),
];