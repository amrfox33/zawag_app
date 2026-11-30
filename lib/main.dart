import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_login_facebook/flutter_login_facebook.dart';

// قائمة عالمية لحفظ الأشخاص المعجب بهم والمحادثات النشطة
List<dynamic> likedUsers = [];
List<dynamic> globalChats = [];
List<dynamic> activeChats = [];

void main() {
  runApp(const ZawagApp());
}

class AppState {
  static bool isVip = true;
}

class ZawagApp extends StatefulWidget {
  const ZawagApp({super.key});

  @override
  State<ZawagApp> createState() => _ZawagAppState();
}

class _ZawagAppState extends State<ZawagApp> {
  void toggleVipTheme() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ريحانة للزواج',
      theme: ThemeData(
        primarySwatch: AppState.isVip ? Colors.amber : Colors.pink,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        fontFamily: 'Cairo',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppState.isVip ? Colors.amber.shade800 : Colors.pinkAccent,
          primary: AppState.isVip ? Colors.amber.shade800 : Colors.pinkAccent,
        ),
      ),
      home: const AuthScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final VoidCallback onThemeChanged;
  const MainNavigationScreen({super.key, required this.onThemeChanged});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens = [
    const HomeScreen(),
    const ChatsScreen(),
    const SubscriptionScreen(),
    const LikesScreen(),
    ProfileScreen(onThemeChanged: widget.onThemeChanged),
  ];

  @override
  Widget build(BuildContext context) {
    final activeColor = AppState.isVip ? Colors.amber.shade800 : Colors.pinkAccent;
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens, // قائمة الشاشات بتاعتك
        ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: activeColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LikesScreen()),
            );
          } else {
            setState(() {
              _currentIndex = index;
            });
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'الاستكشاف'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'المحادثات'),
          BottomNavigationBarItem(icon: Icon(Icons.star, color: Colors.amber), label: 'الباقات'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite, color: Colors.pinkAccent), label: 'الحبايب'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'حسابي'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<Map<String, dynamic>> allProfiles;
  List<Map<String, dynamic>> filteredProfiles = [];
  int currentIndex = 0;

  List<String> selectedNationalities = [];
  List<String> selectedCities = [];
  List<String> selectedSocialStatus = [];
  List<String> selectedKids = [];
  String selectedEducation = 'all';
  bool filterActiveOnly = false;

  final List<String> allNationalities = [
    'مصري', 'سعودي', 'إماراتي', 'كويتي', 'قطري', 'بحريني', 'عماني', 'أردني', 'سوري', 'لبناني',
    'فلسطيني', 'عراقي', 'يمني', 'سوداني', 'ليبي', 'تونسي', 'جزائري', 'مغربي', 'موريتاني', 'صومالي'
  ];

  final List<String> allEgyptianCities = [
    'القاهرة', 'الجيزة', 'الإسكندرية', 'الدقهلية', 'الشرقية', 'المنوفية', 'القليوبية', 
    'البحيرة', 'الغربية', 'بورسعيد', 'الإسماعيلية', 'السويس', 'دمياط', 'كفر الشيخ', 
    'الفيوم', 'بني سويف', 'المنيا', 'أسيوط', 'سوهاج', 'قنا', 'أسوان', 'الأقصر', 
    'المعادي', 'مدينة نصر', 'التجمع الخامس', 'مصر الجديدة', 'المهندسين', 'الدقي', 
    'الزمالك', 'مدينة الشروق', 'مدينة العبور', 'الشيخ زايد', '6 أكتوبر', 'طنطا', 'المنصورة'
  ];

  final List<String> educationList = ['بدون شهادة', 'جامعي', 'دراسات عليا', 'تعليم متوسط'];
  final List<String> socialStatusList = ['أعزب / أنسة', 'مطلق / مطلقة', 'أرمل / أرملة', 'منفصل'];
  final List<String> kidsList = ['بدون أطفال', 'يوجد أطفال', 'الأطفال ليسوا معهم'];
  final List<String> activityList = ['نشط منذ ساعتين', 'نشط منذ 3 أيام', 'نشط منذ أسبوعين', 'نشط منذ 3 أسابيع', 'نشط منذ شهر ونصف', 'نشط منذ 3 أشهر'];

  @override
  void initState() {
    super.initState();
    allProfiles = generate100Profiles();
    filteredProfiles = List.from(allProfiles);
  }

  List<Map<String, dynamic>> generate100Profiles() {
    final Random random = Random(42);
    List<Map<String, dynamic>> list = [];
    List<String> maleNames = ['محمود', 'أحمد', 'محمد', 'علي', 'حازم', 'كريم', 'إسلام', 'يوسف', 'عمر', 'إبراهيم', 'حسن', 'مصطفى', 'عبدالله', 'خالد', 'زياد'];
    List<String> femaleNames = ['سارة', 'مريم', 'فاطمة', 'نوران', 'هبة', 'ياسمين', 'رنا', 'آية', 'ندى', 'هدى', 'ملك', 'دينا', 'روان', 'جهاد', 'سمية'];
    List<String> maleJobs = ['مهندس برمجيات', 'محاسب', 'طبيب بشرى', 'صيدلي', 'معلم', 'محامى', 'مهندس مدني', 'محتوى رقمي', 'رائد أعمال', 'مصمم جرافيك'];
    List<String> femaleJobs = ['طبيبة أسنان', 'صيدلانية', 'معلمة لغة إنجليزية', 'مهندسة ديكور', 'محاسبة', 'إدارية', 'طبيبة بشرية', 'كاتبة ومترجمة', 'طاهية', 'أخصائية تغذية'];
    
    for (int i = 1; i <= 100; i++) {
      bool isFemale = i % 2 == 0;
      String name = isFemale 
          ? '${femaleNames[random.nextInt(femaleNames.length)]}، ${20 + random.nextInt(15)} سنة'
          : '${maleNames[random.nextInt(maleNames.length)]}، ${22 + random.nextInt(18)} سنة';
      
      String job = isFemale ? femaleJobs[random.nextInt(femaleJobs.length)] : maleJobs[random.nextInt(maleJobs.length)];
      String city = allEgyptianCities[random.nextInt(allEgyptianCities.length)];
      String nationality = allNationalities[random.nextInt(allNationalities.length)];
      String status = socialStatusList[random.nextInt(socialStatusList.length)];
      String kids = kidsList[random.nextInt(kidsList.length)];
      String education = educationList[random.nextInt(educationList.length)];
      String activity = activityList[random.nextInt(activityList.length)];
      
      String reliableImage = isFemale 
          ? (i % 3 == 0 ? 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=500' : 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=500')
          : (i % 3 == 0 ? 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=500' : 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=500');
      
      list.add({
        'id': i,
        'name': name,
        'job': job,
        'city': city,
        'nationality': nationality,
        'status': status,
        'kids': kids,
        'education': education,
        'activity': activity,
        'bio': 'بروفايل تجريبي رقم $i - أبحث عن شراكة حياة صالحة مبنية على الاحترام المتبادل والود.',
        'image': reliableImage,
        'isFemale': isFemale,
        'messages': [ChatMessage(text: 'أهلاً بحضرتك، تم فتح المحادثة مباشرة...', isMe: false, time: 'الآن')],
      });
    }
    return list;
  }

  void applyFilters() {
    setState(() {
      filteredProfiles = allProfiles.where((p) {
        if (selectedNationalities.isNotEmpty && !selectedNationalities.contains(p['nationality'])) {
          return false;
        }
        if (selectedCities.isNotEmpty && !selectedCities.contains(p['city'])) {
          return false;
        }
        if (selectedSocialStatus.isNotEmpty && !selectedSocialStatus.contains(p['status'])) {
          return false;
        }
        if (selectedKids.isNotEmpty && !selectedKids.contains(p['kids'])) {
          return false;
        }
        if (selectedEducation != 'all' && p['education'] != getEducationText(selectedEducation)) {
          return false;
        }
        if (filterActiveOnly) {
          String act = p['activity'];
          if (act.contains('شهر ونصف') || act.contains('3 أشهر')) {
            return false;
          }
        }
        return true;
      }).toList();
      currentIndex = 0;
    });
  }

  String getEducationText(String code) {
    switch (code) {
      case 'none': return 'بدون شهادة';
      case 'uni': return 'جامعي';
      case 'post': return 'دراسات عليا';
      case 'high': return 'تعليم متوسط';
      default: return 'all';
    }
  }

  void nextProfile() {
    setState(() {
      if (filteredProfiles.isNotEmpty) {
        currentIndex = (currentIndex + 1) % filteredProfiles.length;
      }
    });
  }

  void _openNationalitySearchDialog(StateSetter setStateModal) {
    showDialog(
      context: context,
      builder: (context) {
        String searchQuery = "";
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            final filteredList = allNationalities.where((n) => n.contains(searchQuery)).toList();
            return AlertDialog(
              title: const Text('اختر الجنسيات', style: TextStyle(fontSize: 16)),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        labelText: 'ابحث عن الجنسية...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onChanged: (val) => setStateDialog(() => searchQuery = val),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          final nat = filteredList[index];
                          final isSelected = selectedNationalities.contains(nat);
                          return CheckboxListTile(
                            title: Text(nat),
                            value: isSelected,
                            activeColor: Colors.amber.shade800,
                            onChanged: (bool? value) {
                              setStateDialog(() {
                                if (value == true) {
                                  selectedNationalities.add(nat);
                                } else {
                                  selectedNationalities.remove(nat);
                                }
                              });
                              setStateModal(() {});
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('تم'))],
            );
          },
        );
      },
    );
  }

  void _openCitySearchDialog(StateSetter setStateModal) {
    showDialog(
      context: context,
      builder: (context) {
        String searchQuery = "";
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            final filteredList = allEgyptianCities.where((c) => c.contains(searchQuery)).toList();
            return AlertDialog(
              title: const Text('اختر المدن والمحافظات', style: TextStyle(fontSize: 16)),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        labelText: 'ابحث عن المدينة...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onChanged: (val) => setStateDialog(() => searchQuery = val),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          final city = filteredList[index];
                          final isSelected = selectedCities.contains(city);
                          return CheckboxListTile(
                            title: Text(city),
                            value: isSelected,
                            activeColor: Colors.amber.shade800,
                            onChanged: (bool? value) {
                              setStateDialog(() {
                                if (value == true) {
                                  selectedCities.add(city);
                                } else {
                                  selectedCities.remove(city);
                                }
                              });
                              setStateModal(() {});
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('تم'))],
            );
          },
        );
      },
    );
  }

  void _openFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            final themeColor = AppState.isVip ? Colors.amber.shade800 : Colors.pinkAccent;
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        '✨ فلاتر البحث المتقدمة ',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: themeColor),
                      ),
                    ),
                    const Divider(height: 30),
                    const Text('الجنسية:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => _openNationalitySearchDialog(setStateModal),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.grey.shade50,
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: Colors.grey, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                selectedNationalities.isEmpty ? 'اختر الجنسيات...' : selectedNationalities.join(', '),
                                style: TextStyle(fontSize: 13, color: selectedNationalities.isEmpty ? Colors.grey : Colors.black87),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('المدينة (محافظات ومدن مصر):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => _openCitySearchDialog(setStateModal),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.amber.shade700),
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.amber.shade50,
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.location_city, color: Colors.amber.shade800, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                selectedCities.isEmpty ? 'اختر المدن المصرية...' : selectedCities.join(', '),
                                style: TextStyle(fontSize: 13, color: selectedCities.isEmpty ? Colors.grey.shade700 : Colors.black87, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down, color: Colors.amber),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('الحالة الاجتماعية:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: socialStatusList.map((status) {
                        bool isSelected = selectedSocialStatus.contains(status);
                        return FilterChip(
                          label: Text(status, style: const TextStyle(fontSize: 12)),
                          selected: isSelected,
                          selectedColor: Colors.amber.shade200,
                          onSelected: (bool value) {
                            setStateModal(() {
                              if (value) {
                                selectedSocialStatus.add(status);
                              } else {
                                selectedSocialStatus.remove(status);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    const Text('الأطفال:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: kidsList.map((kid) {
                        bool isSelected = selectedKids.contains(kid);
                        return FilterChip(
                          label: Text(kid, style: const TextStyle(fontSize: 12)),
                          selected: isSelected,
                          selectedColor: Colors.amber.shade200,
                          onSelected: (bool value) {
                            setStateModal(() {
                              if (value) {
                                selectedKids.add(kid);
                              } else {
                                selectedKids.remove(kid);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedEducation,
                      decoration: InputDecoration(
                        labelText: 'التعليم',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'all', child: Text('جميع المستويات')),
                        DropdownMenuItem(value: 'none', child: Text('بدون شهادة')),
                        DropdownMenuItem(value: 'uni', child: Text('جامعي')),
                        DropdownMenuItem(value: 'post', child: Text('دراسات عليا')),
                        DropdownMenuItem(value: 'high', child: Text('تعليم متوسط')),
                      ],
                      onChanged: (val) => setStateModal(() => selectedEducation = val!),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber),
                      ),
                      child: CheckboxListTile(
                        title: const Text('نشط (خلال آخر شهر فقط)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        value: filterActiveOnly,
                        activeColor: Colors.amber.shade800,
                        onChanged: (bool? val) {
                          setStateModal(() {
                            filterActiveOnly = val ?? false;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: themeColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                          applyFilters();
                          Navigator.pop(context);
                        },
                        child: Text('تطبيق الفلتر ', 
                          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appBarColor = AppState.isVip ? Colors.amber.shade800 : Colors.pinkAccent;
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          'ريحانة (تجربة 100 بروفايل: ${filteredProfiles.length} متاح)',
          style: TextStyle(
            color: appBarColor,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, color: appBarColor),
            onPressed: () => _openFilterBottomSheet(context),
          ),
        ],
      ),
      body: filteredProfiles.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off, size: 60, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text('لا توجد نتائج مطابقة لهذه الفلاتر!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        selectedNationalities.clear();
                        selectedCities.clear();
                        selectedSocialStatus.clear();
                        selectedKids.clear();
                        selectedEducation = 'all';
                        filterActiveOnly = false;
                        filteredProfiles = List.from(allProfiles);
                      });
                    },
                    child: const Text('إعادة ضبط الفلاتر'),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: Image.network(
                                filteredProfiles[currentIndex]['image'],
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 16,
                              right: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black87,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.greenAccent),
                                ),
                                child: Text(
                                  '⏱️ ${filteredProfiles[currentIndex]['activity']}',
                                  style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 24,
                              right: 24,
                              left: 24,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    filteredProfiles[currentIndex]['name'],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.work_outline, color: Colors.white70, size: 16),
                                      const SizedBox(width: 4),
                                      Text(filteredProfiles[currentIndex]['job'], style: const TextStyle(color: Colors.white70, fontSize: 14)),
                                      const SizedBox(width: 12),
                                      const Icon(Icons.location_on_outlined, color: Colors.white70, size: 16),
                                      const SizedBox(width: 4),
                                      Text(filteredProfiles[currentIndex]['city'], style: const TextStyle(color: Colors.white70, fontSize: 14)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Text(
                                        'الحالة: ${filteredProfiles[currentIndex]['gender'] == 'female' ? (filteredProfiles[currentIndex]['status'].toString().contains('آنسة') ? 'آنسة' : (filteredProfiles[currentIndex]['status'].toString().contains('مطلقة') ? 'مطلقة' : 'أرملة')) : (filteredProfiles[currentIndex]['status'].toString().contains('أعزب') ? 'أعزب' : (filteredProfiles[currentIndex]['status'].toString().contains('مطلق') ? 'مطلق' : 'أرمل'))}',
                                        style: const TextStyle(color: Colors.amberAccent, fontSize: 12),
                                        ),
                                      const SizedBox(width: 12),
                                      Text('الأطفال: ${filteredProfiles[currentIndex]['kids']}', style: const TextStyle(color: Colors.amberAccent, fontSize: 12)),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    filteredProfiles[currentIndex]['bio'],
                                    style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.3),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      FloatingActionButton(
                        heroTag: 'reject_btn',
                        backgroundColor: Colors.white,
                        onPressed: nextProfile,
                        child: const Icon(Icons.close, color: Colors.redAccent, size: 30),
                      ),
                      FloatingActionButton.large(
                        heroTag: 'like_btn',
                        backgroundColor: AppState.isVip ? Colors.red : Colors.pinkAccent,
                        onPressed: () {
                          setState(() {
                            if (filteredProfiles.isNotEmpty) {
                              final current = filteredProfiles[currentIndex];
                              if (!likedUsers.contains(current)) {
                                likedUsers.add(current);
                              }
                            }
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم إرسال الإعجاب بنجاح!')),
                          );
                          nextProfile();
                        },
                        child: const Icon(Icons.favorite, color: Colors.white, size: 36),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isMe;
  final String time;
  ChatMessage({required this.text, required this.isMe, required this.time});
}

class ChatUser {
  final String name;
  final String lastMessage;
  final String time;
  bool isVip;
  final bool isFemale;
  final String bio;
  final List<ChatMessage> messages;
  ChatUser({
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.isVip,
    required this.isFemale,
    required this.bio,
    required this.messages,
  });
}

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  @override
  Widget build(BuildContext context) {
    List<ChatUser> processedChats = globalChats.asMap().entries.map((entry) {
      int index = entry.key;
      ChatUser chat = entry.value;
      chat.isVip = index >= 5 && index < 20;
      return chat;
    }).toList();
    
    final freeChats = processedChats.where((c) => !c.isVip).toList();
    final vipChats = processedChats.where((c) => c.isVip).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('المحادثات المباشرة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: globalChats.isEmpty
          ? const Center(
              child: Text(
                'لا توجد محادثات نشطة حالياً.\nابدأ محادثة جديدة من شاشة "الحبايب" أو "الاستكشاف" ❤️',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
            )
          : ListView(
              children: [
                if (freeChats.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 6),
                    child: Text('💬 المحادثات المجانية (متاحة للجميع)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey)),
                  ),
                  ...freeChats.map((chat) => _buildChatTile(context, chat)),
                ],
                if (freeChats.isNotEmpty && vipChats.isNotEmpty)
                  const Divider(height: 30, thickness: 2, indent: 16, endIndent: 16),
                if (vipChats.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                    child: Row(
                      children: [
                        const Text('⭐ محادثات الأعضاء المشتركين (VIP)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.amber)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(8)),
                          child: const Text('من 6 إلى 20', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber)),
                        ),
                      ],
                    ),
                  ),
                  ...vipChats.map((chat) => _buildChatTile(context, chat)),
                ],
                const SizedBox(height: 20),
              ],
            ),
    );
  }

  Widget _buildChatTile(BuildContext context, ChatUser chat) {
    return ListTile(
      leading: Stack(
        children: [
          CircleAvatar(
            backgroundColor: chat.isVip ? Colors.amber.shade800 : Colors.pinkAccent,
            child: const Icon(Icons.person, color: Colors.white),
          ),
          if (chat.isVip)
            const Positioned(
              top: 0,
              right: 0,
              child: Icon(Icons.star, size: 14, color: Colors.amberAccent),
            ),
        ],
      ),
      title: Row(
        children: [
          Text(chat.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          if (chat.isVip) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(4)),
              child: const Text('VIP', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ]
        ],
      ),
      subtitle: Text(chat.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(chat.time, style: const TextStyle(color: Colors.grey, fontSize: 11)),
      onTap: () {
        if (chat.isVip && !AppState.isVip) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('ميزة خاصة بالأعضاء (VIP) ⭐'),
              content: const Text('هذه المحادثة مخصصة للمشتركين فقط. قم بترقية حسابك الآن لفتح والتواصل مع جميع الأعضاء بلا حدود!'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber.shade800),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('ترقية الحساب', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatDetailScreen(chatUser: chat),
            ),
          );
        }
      },
    );
  }
}

class ChatDetailScreen extends StatefulWidget {
  final dynamic chatUser;
  const ChatDetailScreen({super.key, required this.chatUser});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  bool _isTyping = false;
  bool _showEmojiPicker = false;
  late TabController _emojiTabController;

  final Map<String, List<String>> whatsappEmojis = {
    'الابتسامات': [
      '😀', '😃', '😄', '😁', '😆', '😅', '🤣', '😂', '🙂', '🙃', '😉', '😊', '😇', '🥰', '😍', '🤩', '😘', '😗', '😚', '😙',
      '😋', '😛', '😜', '🤪', '😝', '🤑', '🤗', '🤭', '🤫', '🤔', '🤐', '🤨', '😐', '😑', '😶', '😏', '😒', '🙄', '😬', '🤥',
      '😌', '😔', '😪', '🤤', '😴', '😷', '🤒', '🤕', '🤢', '🤮', '🤧', '🥵', '🥶', '🥴', '😵', '🤯', '🤠', '🥳', '😎', '🤓',
      '🧐', '😕', '😟', '🙁', '😮', '😯', '😲', '😳', '🥺', '😦', '😧', '😨', '😰', '😢', '😭', '😱', '😖', '😣', '😞', '😓',
      '🥱', '😤', '😡', '😠', '🤬', '😈', '👿', '💀', '☠️', '💩', '🤡', '👹', '👺', '👻', '👽', '👾', '🤖', '😺', '😸', '😹',
    ],
    'الأشخاص': [
      '👋', '🤚', '🖐️', '✋', '🖖', '👌', '🤌', '🤏', '✌️', '🤞', '🫰', '🤟', '🤘', '🤙', '👈', '👉', '👆', '🖕', '👇', '☝️',
      '👍', '👎', '✊', '👊', '🤛', '🤜', '👏', '🙌', '👐', '🤲', '🤝', '🙏', '✍️', '💅', '🤳', '💪', '🦾', '🦿', '🦵', '🦶',
      '👂', '🦻', '👃', '🧠', '🫀', '🫁', '🦷', '🦴', '👀', '👁️', '👅', '👄', '👶', '👧', '🧒', '👦', '👩', '🧑', '👨', '👩‍🦱',
    ],
    'الحيوانات': [
      '🐵', '🐒', '🦍', '🦧', '🐶', '🐕', '🦮', '🐕‍🦺', '🐩', '🐺', '🦊', '🦝', '🐱', '🐈', '🐈‍⬛', '🦁', '🐯', '🐅', '🐆', '🐴',
      '🐎', '🦄', '🦓', '🦌', '🐮', '🐂', '🐃', '🐄', '🐷', '🐖', '🐗', '🐽', '🐏', '🐑', '🐐', '🐪', '🐫', '🦒', '🐘', '🦣',
      '🌵', '🎄', '🌲', '🌳', '🌴', '🌱', '🌿', '☘️', '🍀', '🎍', '🎋', '🍃', '🍂', '🍁', '🍄', '🐚', '🌾', '💐', '🌷', '🌹',
    ],
    'الأطعمة': [
      '🍏', '🍎', '🍐', '🍊', '🍋', '🍌', '🍉', '🍇', '🍓', '🫐', '🍈', '🍒', '🍑', '🥭', '🍍', '🥥', '🥝', '🍅', '🍆', '🥑',
      '🥦', '🥬', '🥒', '🌶️', '🫑', '🌽', '🥕', '🫒', '🧅', '🥔', '🍠', '🥐', '🥯', '🍞', '🥖', '🥨', '🧀', '🥚', '🍳', '🥞',
      '☕', '🍵', '🧃', '🧉', '🍾', '🍷', '🍸', '🍹', '🍺', '🍻', '🥂', '🥃', '🥤', '🧋', '🫖', '🥄', '🍴', '🍽️', '🥣', '🥡',
    ],
    'الأنشطة': [
      '⚽', '🏀', '🏈', '⚾', '🥎', '🎾', '🏐', '🏉', '🥏', '🎱', '🪀', '🏓', '🏸', '🏒', '🏑', '🥍', '🏏', '🪃', '🥅', '⛳',
      '🪁', '🏹', '🎣', '🤿', '🥊', '🥋', '🎽', '🛹', '🛼', '🛷', '🥌', '🎿', '⛷️', '🏂', '🪂', '🏋️', '🤼', '🤸', '⛹️', '🤺',
    ],
    'الرموز': [
      '❤️', '🧡', '💛', '💚', '💙', '💜', '🤎', '🖤', '🤍', '💔', '❣️', '💕', '💞', '💓', '💗', '💖', '💘', '💝', '💟', '☮️',
      '✝️', '☪️', '🕉️', '☸️', '✡️', '🔯', '🕎', '☯️', '☦️', '🛐', '⛎', '♈', '♉', '♊', '♋', '♌', '♍', '♎', '♏', '♐',
      '💯', '🔥', '✨', '🌟', '⭐', '🌠', '💥', '💢', '💬', '👁️‍🗨️', '🗨️', '🗯️', '💭', '💤', '🏳️', '🏴', '🏁', '🚩', '🏴‍☠️',
    ]
  };

  @override
  void initState() {
    super.initState();
    _emojiTabController = TabController(length: whatsappEmojis.length, vsync: this);
    
    final messages = widget.chatUser is Map 
        ? (widget.chatUser['messages'] as List?) 
        : widget.chatUser.messages;
        
    if (messages != null) {
      messages.removeWhere((msg) => msg.text.contains('أهلاً بحضرتك') || msg.text.contains('فتح المحادثة'));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _emojiTabController.dispose();
    super.dispose();
  }

  Future<String> _callRealAiForProfile(String userMessage, dynamic profile) async {
    const apiKey = 'AQ.Ab8RN6KLf8PN41d_unR9rNKdwKb5MvuPCpwWT43_-RRArV4mCg';
    if (apiKey.isEmpty) return 'عذراً، برجاء إدخال مفتاح الـ API.';
    
    final name = profile is Map ? (profile['name'] ?? 'مستخدم') : (profile.name ?? 'مستخدم');
    final bio = profile is Map ? (profile['bio'] ?? '') : (profile.bio ?? '');
    final isFemale = profile is Map ? (profile['isFemale'] ?? false) : (profile.isFemale ?? false);
    String genderText = isFemale ? 'بنت مصرية' : 'شاب مصري';
    
    String systemPrompt = '''
    أنت الآن تتقمص شخصية في تطبيق زواج وتعارف مصري.
    تفاصيل شخصيتك هي:
    - الاسم: $name
    - الجنس: $genderText
    - نبذة عنك (Bio): $bio
    
    تعليمات صارمة للرد:
    1. رد باللهجة المصرية الطبيعية تماماً وبدون تكلف.
    2. تفاعل كأنك بني آدم حقيقي ولا تقل أبداً أنك ذكاء اصطناعي.
    3. حافظ على أسلوب محترم، لطيف، وراقي.
    4. لو حد اتكلم معاك بالانجليزى رد عليه بمستوى جيد فى الانجليزى وليس اتقان تام للغه و لو اتكلم بأى لغة تانيه قوله مش بعرف أتكلم لغات تانيه .
    5. انت بتتكلم لغتين بس عربى و انجليزى .
    ''';

    try {
      final model = GenerativeModel(
        model: 'gemini-3.6-flash',
        apiKey: apiKey,
        systemInstruction: Content.text(systemPrompt),
      );
      final chat = model.startChat();
      var response = await chat.sendMessage(Content.text(userMessage));
      return response.text ?? 'يا هلا بحضرتك.. منورني والله';
    } catch (e) {
      return 'خطأ تقني: $e';
    }
  }

    void _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;
    String userText = _controller.text;
    
    dynamic targetUser = widget.chatUser;
    if (targetUser is Map) {
      String name = targetUser['name'] ?? 'مستخدم';
      targetUser['messages'] ??= [];
      int index = globalChats.indexWhere((c) => c.name == name);
      if (index != -1) {
        targetUser = globalChats[index];
      } else {
        targetUser = ChatUser(
          name: name,
          lastMessage: userText,
          time: 'الآن',
          isVip: false,
          isFemale: targetUser['isFemale'] ?? false,
          bio: targetUser['bio'] ?? '',
          messages: targetUser['messages'],
        );
        globalChats.insert(0, targetUser);
      }
    } else {
      if (!globalChats.contains(targetUser)) {
        globalChats.insert(0, targetUser);
      } else {
        globalChats.remove(targetUser);
        globalChats.insert(0, targetUser);
      }
    }


    setState(() {
      var messagesList = targetUser is Map 
          ? (targetUser['messages'] as List) 
          : targetUser.messages;
      
      messagesList.add(ChatMessage(text: userText, isMe: true, time: 'الآن'));
      _isTyping = true;
      _showEmojiPicker = false;
    });
    _controller.clear();

    try {
      String aiReply = await _callRealAiForProfile(userText, targetUser);
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        var messagesList = targetUser is Map ? (targetUser['messages'] as List) : targetUser.messages;
        messagesList.add(ChatMessage(text: aiReply, isMe: false, time: 'الآن'));
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _isTyping = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = AppState.isVip ? Colors.amber.shade800 : Colors.pinkAccent;
    final userName = widget.chatUser is Map ? widget.chatUser['name'] : widget.chatUser.name;
    final userMessages = widget.chatUser is Map 
        ? (widget.chatUser['messages'] ??= []) 
        : widget.chatUser.messages;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: themeColor,
              child: const Icon(Icons.person, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Text(userName, style: TextStyle(color: themeColor, fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: IconThemeData(color: themeColor),
      ),
      body: Column(
        children: [
          Expanded(
            child: userMessages.isEmpty
                ? const Center(
                    child: Text(
                      'لا توجد رسائل بعد، ابدأ المحادثة الآن!',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: userMessages.length,
                    itemBuilder: (context, index) {
                      final msg = userMessages[index];
                      return Align(
                        alignment: msg.isMe ? Alignment.centerLeft : Alignment.centerRight,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: msg.isMe ? themeColor : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5, offset: const Offset(0, 2))],
                          ),
                          child: Text(msg.text, style: TextStyle(color: msg.isMe ? Colors.white : Colors.black87, fontSize: 14)),
                        ),
                      );
                    },
                  ),
          ),
          if (_isTyping)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Text('$userName تكتب ردًا...', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          // شريط إدخال الرسالة
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.white,
            child: Row(
              children: [
                IconButton(
                  icon: Icon(_showEmojiPicker ? Icons.keyboard : Icons.emoji_emotions_outlined, color: themeColor),
                  onPressed: () {
                    setState(() {
                      _showEmojiPicker = !_showEmojiPicker;
                    });
                  },
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onTap: () {
                      setState(() { _showEmojiPicker = false; });
                    },
                    onSubmitted: (value) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالتك...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: themeColor,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 18),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
          // لوحة الإيموجي المتجاورة
          if (_showEmojiPicker)
            Container(
              height: 220,
              color: const Color(0xFFF0F2F5),
              child: Column(
                children: [
                  Container(
                    color: Colors.white,
                    child: TabBar(
                      controller: _emojiTabController,
                      labelColor: themeColor,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: themeColor,
                      tabs: const [
                        Tab(icon: Icon(Icons.face, size: 18)),
                        Tab(icon: Icon(Icons.accessibility_new, size: 18)),
                        Tab(icon: Icon(Icons.pets, size: 18)),
                        Tab(icon: Icon(Icons.fastfood, size: 18)),
                        Tab(icon: Icon(Icons.sports_soccer, size: 18)),
                        Tab(icon: Icon(Icons.favorite, size: 18)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _emojiTabController,
                      children: whatsappEmojis.values.map((emojisList) {
                        return GridView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 12,
                            mainAxisSpacing: 4,
                            crossAxisSpacing: 4,
                            childAspectRatio: 1.0,
                          ),
                          itemCount: emojisList.length,
                          itemBuilder: (context, index) {
                            final emoji = emojisList[index];
                            return InkWell(
                              borderRadius: BorderRadius.circular(4),
                              onTap: () {
                                setState(() {
                                  _controller.text += emoji;
                                  _controller.selection = TextSelection.fromPosition(
                                    TextPosition(offset: _controller.text.length),
                                  );
                                });
                              },
                              child: Container(
                                alignment: Alignment.center,
                                child: Text(emoji, style: const TextStyle(fontSize: 20)),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('باقات ريحانة المميزة', style: TextStyle(color: AppState.isVip ? Colors.amber.shade800 : Colors.pinkAccent, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text(
              'أنت الآن تجرب كافة المميزات والفلترة على 100 بروفايل افتراضي مجاناً وبدون قيود!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.green, fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppState.isVip ? Colors.amber.shade800 : Colors.pinkAccent, width: 2),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الباقة الماسية (3 شهور)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppState.isVip ? Colors.amber.shade800 : Colors.pinkAccent)),
                  const SizedBox(height: 8),
                  const Text('699 ج.م', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                  const Divider(height: 24),
                  const Text('✅ 100 بروفايل تجريبي للاختبار\n✅ فلترة مستقلة للحالة الاجتماعية والأطفال\n✅ فلترة النشط خلال آخر شهر فقط', style: TextStyle(fontSize: 14, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  final VoidCallback onThemeChanged;
  const ProfileScreen({super.key, required this.onThemeChanged});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final themeColor = AppState.isVip ? Colors.amber.shade800 : Colors.pinkAccent;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: Text('حسابي الشخصي', style: TextStyle(color: themeColor, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.settings_outlined, color: themeColor),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Row(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: themeColor,
                      child: const Icon(Icons.person, size: 50, color: Colors.white),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                        child: const Icon(Icons.check, size: 14, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('عمرو عاطف، 35', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(AppState.isVip ? '⭐ عضوية ماسية متميزة (VIP)' : 'عضوية عادية', 
                        style: TextStyle(color: themeColor, fontSize: 13, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: 0.85,
                          backgroundColor: Colors.grey.shade200,
                          color: themeColor,
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text('اكتمال الملف الشخصي: 85%', style: TextStyle(color: Colors.grey, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SubscriptionScreen()));
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.amber.shade700, Colors.amber.shade900]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.star, color: Colors.white, size: 30),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('احصل على ريحانة جولد / VIP', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        SizedBox(height: 2),
                        Text('شاهد من اعجب بك، تصفح بدون إعلانات، ومميزات بلا حدود', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('إدارة الحساب', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                _buildMenuItem(Icons.edit_outlined, 'تعديل الملف الشخصي وصور السيرة', () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen()));
                }),
                const Divider(height: 1, indent: 50),
                _buildMenuItem(Icons.tune, 'شروط البحث والمواصفات المطلوبة', () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const SearchPreferencesScreen()));
                }),
                const Divider(height: 1, indent: 50),
                _buildMenuItem(Icons.verified_user_outlined, 'توثيق الحساب (بالبطاقة / السيلفي)', () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const VerificationScreen()));
                }),
                const Divider(height: 1, indent: 50),
                _buildMenuItem(Icons.lock_outline, 'إعدادات الخصوصية وظهور الحساب', () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacySettingsScreen()));
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('الأمان والالتزام الشرعي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                _buildMenuItem(Icons.family_restroom, 'خدمة الولي / المراقب (إضافة بريد الولي)', () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const WaliFeatureScreen()));
                }),
                const Divider(height: 1, indent: 50),
                _buildMenuItem(Icons.security, 'نصائح الأمان والمقابلة الآمنة', () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const SafetyTipsScreen()));
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('الإعدادات والمساعدة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                _buildMenuItem(Icons.notifications_outlined, 'إعدادات الإشعارات والتنبيهات', () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsSettingsScreen()));
                }),
                const Divider(height: 1, indent: 50),
                _buildMenuItem(Icons.headset_mic_outlined, 'الدعم الفني والاتصال بنا', () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const SupportScreen()));
                }),
                const Divider(height: 1, indent: 50),
                _buildMenuItem(Icons.info_outline, 'عن تطبيق ريحانة', () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const AboutAppScreen()));
                }),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () {},
            child: const Text('تسجيل الخروج', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 15)),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppState.isVip ? Colors.amber.shade800 : Colors.pinkAccent),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: onTap,
    );
  }
}

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تعديل الملف الشخصي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('صور البروفايل', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildPhotoBox(true, 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=500'),
                _buildPhotoBox(false, ''),
                _buildPhotoBox(false, ''),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TextField(decoration: InputDecoration(labelText: 'النبذة التعريفية (عن نفسي)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), maxLines: 3),
          const SizedBox(height: 16),
          TextField(decoration: InputDecoration(labelText: 'الوظيفة', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          const SizedBox(height: 16),
          TextField(decoration: InputDecoration(labelText: 'مكان الإقامة (المدينة)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            onPressed: () => Navigator.pop(context),
            child: const Text('حفظ التعديلات', style: TextStyle(fontSize: 16, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoBox(bool hasImage, String url) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
        image: hasImage ? DecorationImage(image: NetworkImage(url), fit: BoxFit.cover) : null,
      ),
      child: !hasImage ? const Center(child: Icon(Icons.add, color: Colors.grey)) : null,
    );
  }
}

class SearchPreferencesScreen extends StatefulWidget {
  const SearchPreferencesScreen({super.key});

  @override
  State<SearchPreferencesScreen> createState() => _SearchPreferencesScreenState();
}

class _SearchPreferencesScreenState extends State<SearchPreferencesScreen> {
  double minAge = 20;
  double maxAge = 35;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('شروط والمواصفات المطلوبة')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('الفئة العمرية المطلوبة:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            RangeSlider(
              values: RangeValues(minAge, maxAge),
              min: 18,
              max: 60,
              divisions: 42,
              labels: RangeLabels('${minAge.toInt()} سنة', '${maxAge.toInt()} سنة'),
              onChanged: (RangeValues values) {
                setState(() {
                  minAge = values.start;
                  maxAge = values.end;
                });
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${minAge.toInt()} سنة', style: const TextStyle(color: Colors.grey)),
                Text('${maxAge.toInt()} سنة', style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const Divider(height: 30),
            const Text('الحالة الاجتماعية المفضلة:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            CheckboxListTile(title: const Text('أعزب / أنسة'), value: true, onChanged: (v) {}),
            CheckboxListTile(title: const Text('مطلق / أرمل'), value: false, onChanged: (v) {}),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppState.isVip ? Colors.amber.shade800 : Colors.pinkAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('حفظ شروط البحث', style: TextStyle(color: Colors.white, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VerificationScreen extends StatelessWidget {
  const VerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('توثيق الحساب بالسيلفي')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Icon(Icons.verified, size: 80, color: Colors.blue),
            const SizedBox(height: 16),
            const Text('لماذا التوثيق؟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'الحسابات الموثقة تحصل على ثقة أكبر بمعدل 5 أضعاف. قم بأخذ صورة سيلفي لتوثيق حسابك فوراً.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, height: 1.4),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.camera_alt, color: Colors.white),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('جاري فتح الكاميرا للتوثيق...')));
                },
                label: const Text('ابدأ التوثيق السريع بالسيلفي', style: TextStyle(color: Colors.white, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool hideAge = false;
  bool incognitoMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات الخصوصية')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('إخفاء العمر'),
            subtitle: const Text('عدم إظهار سنك الحقيقي للآخرين'),
            value: hideAge,
            onChanged: (val) => setState(() => hideAge = val),
          ),
          SwitchListTile(
            title: const Text('الوضع الخفي (Incognito)'),
            subtitle: const Text('لا تظهر في نتائج الاستكشاف إلا لمن أعجبت بهم'),
            value: incognitoMode,
            onChanged: (val) => setState(() => incognitoMode = val),
          ),
        ],
      ),
    );
  }
}

class WaliFeatureScreen extends StatelessWidget {
  const WaliFeatureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة بريد الولي (ميزة شرعية آمنة)')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('يمكنك إضافة البريد الإلكتروني الخاص بولي الأمر ليتم إرسال نسخة من المحادثات لضمان الأمان والشفافية.',
              style: TextStyle(height: 1.4, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            TextField(decoration: InputDecoration(labelText: 'البريد الإلكتروني للولي', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال دعوة الرقابة للولي بنجاح')));
                },
                child: const Text('إرسال وتفعيل رقابة الولي', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SafetyTipsScreen extends StatelessWidget {
  const SafetyTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('نصائح الأمان والمقابلة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(leading: Icon(Icons.check_circle, color: Colors.green), title: Text('اجعل المقابلات الأولى في الأماكن العامة.')),
          ListTile(leading: Icon(Icons.check_circle, color: Colors.green), title: Text('لا تقم بتحويل أي أموال أو مساعدات مالية لأشخاص تعرفت عليهم حديثاً.')),
          ListTile(leading: Icon(Icons.check_circle, color: Colors.green), title: Text('أبلغ عن أي حساب مشبوه أو مسيء فوراً.')),
        ],
      ),
    );
  }
}

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  State<NotificationsSettingsScreen> createState() => _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState extends State<NotificationsSettingsScreen> {
  bool notifLikes = true;
  bool notifMessages = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات الإشعارات')),
      body: ListView(
        children: [
          SwitchListTile(title: const Text('إشعارات الإعجابات'), value: notifLikes, onChanged: (v) => setState(() => notifLikes = v)),
          SwitchListTile(title: const Text('إشعارات الرسائل الجديدة'), value: notifMessages, onChanged: (v) => setState(() => notifMessages = v)),
        ],
      ),
    );
  }
}

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الدعم الفني والاتصال')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Icon(Icons.headset_mic, size: 80, color: Colors.amber),
            const SizedBox(height: 16),
            const Text('كيف يمكننا مساعدتك اليوم؟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('فريق دعم ريحانة متواجد على مدار الساعة لمساعدتك.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم فتح محادثة الدعم الفني بنجاح')));
                },
                child: const Text('تواصل مع فريق الدعم المباشر', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('عن التطبيق'),
        backgroundColor: Colors.white,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'تطبيق ريحانة للزواج والتعارف',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'منصة آمنة وموثوقة للبحث عن شريك الحياة وفق الضوابط الشرعية.',
              style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class LikesScreen extends StatefulWidget {
  const LikesScreen({super.key});

  @override
  State<LikesScreen> createState() => _LikesScreenState();
}

class _LikesScreenState extends State<LikesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = AppState.isVip ? Colors.amber.shade800 : Colors.pinkAccent;
    final sentLikes = likedUsers;
    final List<dynamic> incomingLikes = []; 
    final actualMutual = sentLikes.where((u) => incomingLikes.contains(u)).toList();
    final admirers = incomingLikes.where((u) => !sentLikes.contains(u)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الحبايب ❤️', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: IconThemeData(color: themeColor),
        bottom: TabBar(
          controller: _tabController,
          labelColor: themeColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: themeColor,
          tabs: const [
            Tab(text: 'الإعجاب'),
            Tab(text: 'المتبادل'),
            Tab(text: 'المعجبون'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUserList(sentLikes, 'لسه مفيش حد هنا.. ابدأ استكشف واختار اللي يعجبك! ❤️', themeColor, isAdmirerTab: false),
          _buildUserList(actualMutual, 'لا يوجد إعجاب متبادل حتى الآن.. انتظر القادم! 💫', themeColor, isAdmirerTab: false),
          _buildUserList(admirers, 'مفيش معجبين جدد دلوقتي.. اصبر شوية والكل هيجيلك! ✨', themeColor, isAdmirerTab: true),
        ],
      ),
    );
  }

  Widget _buildUserList(List<dynamic> users, String emptyMessage, Color themeColor, {required bool isAdmirerTab}) {
    if (users.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            emptyMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 2,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: themeColor,
              child: const Icon(Icons.person, color: Colors.white),
            ),
            title: Text(
              user['name'],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Text(
              user['bio'],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.grey),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isAdmirerTab) ...[
                  IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.pinkAccent),
                    onPressed: () {
                      setState(() {
                        if (!likedUsers.contains(user)) {
                          likedUsers.add(user);
                        }
                      });
                    },
                  ),
                ],
                CircleAvatar(
                  backgroundColor: themeColor.withValues(alpha: 0.1),
                  child: IconButton(
                    icon: Icon(Icons.chat_bubble_outline, color: themeColor),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatDetailScreen(chatUser: user),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
// ==========================================
// نموذج بيانات المستخدم والتسجيل السريع
// ==========================================
class UserProfileData {
  static String name = '';
  static int age = 0;
  static String email = '';
  static String profileImage = '';
  static double completionPercentage = 0.0;
  static bool isVip = false;
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLoading = false;

  // 1. كود تسجيل الدخول الحقيقي بـ Google
  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser != null) {
        // سحب البيانات الحقيقية من حساب جوجل
        UserProfileData.name = googleUser.displayName ?? 'مستخدم جوجل';
        UserProfileData.email = googleUser.email;
        UserProfileData.profileImage = googleUser.photoUrl ?? '';
        UserProfileData.completionPercentage = 60.0;
        UserProfileData.isVip = false;

        if (!mounted) return;
        
        // الانتقال لشاشة التطبيق الرئيسية بعد نجاح الربط
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => MainNavigationScreen(onThemeChanged: () {}),
          ),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل تسجيل الدخول بجوجل: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // 2. كود تسجيل الدخول الحقيقي بـ Facebook
  Future<void> _signInWithFacebook() async {
  setState(() {
    _isLoading = true;
  });
  try {
    final fb = FacebookLogin();
    
    // طلب الصلاحيات
    final response = await fb.logIn(permissions: [
      FacebookPermission.publicProfile,
      FacebookPermission.email,
    ]);

    switch (response.status) {
      case FacebookLoginStatus.success:
        final accessToken = response.accessToken;
        if (accessToken != null) {
          // يمكننا جلب البيانات عبر الـ Graph API مباشرة باستخدام الـ Token
          UserProfileData.name = 'مستخدم فيسبوك'; // أو جلب الاسم الحقيقي من الـ API
          UserProfileData.email = ''; // يمكن جلبها من الـ Graph API
          UserProfileData.profileImage = 'https://graph.facebook.com/${accessToken.userId}/picture?width=200&access_token=${accessToken.token}';
          UserProfileData.completionPercentage = 60.0;
          UserProfileData.isVip = false;
          
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => MainNavigationScreen(onThemeChanged: () {}),
            ),
          );
        }
        break;
        
      case FacebookLoginStatus.cancel:
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إلغاء تسجيل الدخول عبر فيسبوك')),
        );
        break;
        
      case FacebookLoginStatus.error:
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل تسجيل الدخول: ${response.error?.developerMessage ?? "خطأ غير معروف"}')),
        );
        break;
    }
  } catch (error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('خطأ: $error')),
    );
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
}

  @override
  Widget build(BuildContext context) {
    const primaryColor = Colors.amber;
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: primaryColor.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite, size: 60, color: Colors.amber),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'تطبيق ريحانة',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'زواج آمن، جاد، وبضوابط شرعية',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _signInWithGoogle,
                      icon: const Icon(Icons.g_mobiledata, size: 28, color: Colors.red),
                      label: const Text(
                        'متابعة باستخدام Google',
                        style: TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade100,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _signInWithFacebook,
                      icon: const Icon(Icons.facebook, size: 24, color: Colors.blue),
                      label: const Text(
                        'متابعة باستخدام Facebook',
                        style: TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade100,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text('أو', style: TextStyle(color: Colors.grey)),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MainNavigationScreen(onThemeChanged: () {}),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade800,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'إنشاء حساب بريد جديد',
                        style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  if (_isLoading) ...[
                    const SizedBox(height: 24),
                    const CircularProgressIndicator(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}