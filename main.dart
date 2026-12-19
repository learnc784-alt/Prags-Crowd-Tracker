import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const CrowdTrackerApp());

const List<String> kWorldLanguages = [
  'English',
  'हिन्दी (Hindi)',
  'ગુજરાતી (Gujarati)',
  'Español (Spanish)',
  'Français (French)',
  'العربية (Arabic)',
  '中文 (Chinese)',
  'Português (Portuguese)',
  'Русский (Russian)',
  '日本語 (Japanese)',
  'Deutsch (German)',
  '한국어 (Korean)',
  'বাংলা (Bengali)',
  'मराठी (Marathi)',
  'தமிழ் (Tamil)',
  'తెలుగు (Telugu)',
  'Italiano (Italian)',
  'Türkçe (Turkish)',
  'Tiếng Việt (Vietnamese)',
  'Bahasa Indonesia',
  'اردو (Urdu)',
  'ਪੰਜਾਬੀ (Punjabi)',
  'Nederlands (Dutch)',
  'Polski (Polish)',
  'ไทย (Thai)',
  'فارسی (Persian)',
  'Kiswahili (Swahili)',
];

class CrowdTrackerApp extends StatelessWidget {
  const CrowdTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Prag's Crowd Tracker",
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const SplashPage(),
    );
  }
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  String _selectedLang = kWorldLanguages.first;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E8E7E),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(Icons.public, size: 48, color: Colors.white),
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: Icon(Icons.groups, size: 22, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Prag's welcomes you ✨",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Global Area & Crowd Tracker',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 32),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Select Language',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedLang,
                  isExpanded: true,
                  dropdownColor: Colors.white,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.language, color: Color(0xFF1E8E7E)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: kWorldLanguages
                      .map((lang) => DropdownMenuItem(value: lang, child: Text(lang)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedLang = val);
                  },
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => HomePage(language: _selectedLang)),
                      );
                    },
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Continue', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1E8E7E),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Place {
  final String name, subtitle;
  final double lat, lng, areaSqM;
  int crowd;
  int updatesCount;
  String? lastUpdateNote;

  Place(
    this.name,
    this.subtitle,
    this.lat,
    this.lng,
    this.areaSqM,
    this.crowd, {
    this.updatesCount = 0,
    this.lastUpdateNote,
  });

  String get id => '${name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}_${lat.toStringAsFixed(4)}_${lng.toStringAsFixed(4)}';
  int get capacity => max(15, (areaSqM / 4).round()).clamp(15, 10000);
  int get greenMax => max(5, (capacity * 0.35).round());
  int get orangeMax => max(10, (capacity * 0.70).round());
  int get radiusM => max(30, min(500, (sqrt(areaSqM) / 2).round()));

  String get areaText => areaSqM >= 1000000
      ? '${(areaSqM / 1000000).toStringAsFixed(2)} km²'
      : '${areaSqM.toStringAsFixed(0)} m²';

  Color get color => crowd <= greenMax
      ? Colors.green
      : (crowd <= orangeMax ? Colors.orange : Colors.red);

  String get status => crowd <= greenMax
      ? 'Good'
      : (crowd <= orangeMax ? 'Moderate' : 'High');
}

class HomePage extends StatefulWidget {
  final String language;
  const HomePage({super.key, required this.language});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _ctrl = TextEditingController();
  final _countCtrl = TextEditingController(text: '1');
  Timer? _debounce;
  List<Place> _results = [];
  Place? _selected;

  final Map<String, int> _savedCounts = {};
  final Map<String, int> _savedUpdates = {};

  bool _previewMode = true;
  bool _loading = false;
  bool _gpsBusy = false;
  bool _isInsideArea = false;
  bool _gpsOffMode = false; // Must be checked to enable manual count updates
  double? _distM;
  String _exactStreet = '';
  String _msg = '';

  String _tr(String key) {
    final isHi = widget.language.contains('Hindi');
    final isGu = widget.language.contains('Gujarati');
    const en = {
      'titlePreview': 'Crowd Tracker • Preview',
      'titleLive': 'Crowd Tracker • Live GPS',
      'hint': 'Search any place in the world...',
      'empty': 'Type any city, street, society, campus, cafe, or landmark.',
      'updateBtn': 'Update Crowd',
      'lockedAreaBtn': 'Locked (Outside Area)',
      'lockedBoxBtn': 'Check GPS-OFF box to Update',
      'initMsg': 'Preview ON (estimated counts). Turn switch OFF for Live GPS.',
    };
    const hi = {
      'titlePreview': 'क्राउड ट्रैकर • प्रीव्यू',
      'titleLive': 'क्राउड ट्रैकर • लाइव GPS',
      'hint': 'दुनिया की कोई भी जगह खोजें...',
      'empty': 'कोई भी शहर, गली, सोसायटी, कॉलेज या कैफे खोजें।',
      'updateBtn': 'भीड़ अपडेट करें',
      'lockedAreaBtn': 'लॉक (इस क्षेत्र से बाहर)',
      'lockedBoxBtn': 'अपडेट के लिए GPS-OFF बॉक्स टिक करें',
      'initMsg': 'प्रीव्यू चालू है। लाइव GPS के लिए ऊपर स्विच बंद करें।',
    };
    const gu = {
      'titlePreview': 'ક્રાઉડ ટ્રેકર • પ્રિવ્યૂ',
      'titleLive': 'ક્રાઉડ ટ્રેકર • લાઇવ GPS',
      'hint': 'વિશ્વની કોઈપણ જગ્યા શોધો...',
      'empty': 'કોઈપણ શહેર, શેરી, સોસાયટી, કોલેજ કે કેફે શોધો.',
      'updateBtn': 'ભીડ અપડેટ કરો',
      'lockedAreaBtn': 'લૉક (આ વિસ્તારની બહાર)',
      'lockedBoxBtn': 'અપડેટ માટે GPS-OFF બૉક્સ ટિક કરો',
      'initMsg': 'પ્રિવ્યૂ ચાલુ છે. લાઇવ GPS માટે ઉપરની સ્વિચ બંધ કરો.',
    };
    if (isHi) return hi[key] ?? en[key]!;
    if (isGu) return gu[key] ?? en[key]!;
    return en[key]!;
  }

  @override
  void initState() {
    super.initState();
    _msg = _tr('initMsg');
  }

  int _previewCount(Place p) {
    final seed = p.id.hashCode.abs();
    if (seed % 3 == 0) return (seed % p.greenMax).clamp(1, p.greenMax);
    if (seed % 3 == 1) return p.greenMax + 1 + (seed % max(1, p.orangeMax - p.greenMax));
    return p.orangeMax + 1 + (seed % max(5, (p.capacity * 0.3).round()));
  }

  int _displayCountFor(Place p) {
    if (_savedCounts.containsKey(p.id)) return _savedCounts[p.id]!;
    return _previewMode ? _previewCount(p) : 0;
  }

  String _formatDist(double meters) {
    if (meters >= 1000) return '${(meters / 1000).toStringAsFixed(2)} km';
    return '${meters.toStringAsFixed(0)} m';
  }

  double _areaFromBbox(dynamic bb, double fallback) {
    if (bb is List && bb.length == 4) {
      final s = double.tryParse('${bb[0]}'), n = double.tryParse('${bb[1]}');
      final w = double.tryParse('${bb[2]}'), e = double.tryParse('${bb[3]}');
      if (s != null && n != null && w != null && e != null) {
        final area = Geolocator.distanceBetween(s, w, n, w) * Geolocator.distanceBetween(s, w, s, e);
        if (area > 50) return area;
      }
    }
    return fallback;
  }

  // Pulls full street, house no., building/society, area, city, district, state, postcode, country
  String _formatExactAddress(Map addr, String displayName) {
    final keys = [
      'house_number',
      'building',
      'amenity',
      'shop',
      'office',
      'road',
      'pedestrian',
      'street',
      'residential',
      'quarter',
      'neighbourhood',
      'suburb',
      'city_district',
      'city',
      'town',
      'village',
      'county',
      'state_district',
      'state',
      'region',
      'postcode',
      'country',
    ];

    final parts = <String>[];
    final seen = <String>{};
    for (final k in keys) {
      final val = '${addr[k] ?? ''}'.trim();
      if (val.isNotEmpty && seen.add(val.toLowerCase())) {
        parts.add(val);
      }
    }

    // Add any extra segments from display_name (e.g. society name) that weren't in addr
    for (final seg in displayName.split(',')) {
      final s = seg.trim();
      if (s.isNotEmpty && seen.add(s.toLowerCase())) {
        parts.add(s);
      }
    }

    return parts.isNotEmpty ? parts.join(', ') : displayName;
  }

  void _onSearch(String q) {
    _debounce?.cancel();
    final query = q.trim();
    if (query.length < 2) {
      setState(() {
        _results = [];
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    _debounce = Timer(const Duration(milliseconds: 280), () => _searchWorld(query));
  }

  Future<void> _searchWorld(String query) async {
    final clean = query
        .trim()
        .toLowerCase()
        .replaceAll('ahemdabad', 'ahmedabad')
        .replaceAll('amdavad', 'ahmedabad')
        .replaceAll('clg', 'college');

    Future<List<Place>> fromNominatim(String q) async {
      try {
        final uri = Uri.parse(
          'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(q)}&format=json&addressdetails=1&limit=12',
        );
        final res = await http
            .get(uri, headers: {'User-Agent': 'PragsGlobalCrowd/4.3'})
            .timeout(const Duration(seconds: 7));
        if (res.statusCode != 200) return [];
        final out = <Place>[];
        for (final item in json.decode(res.body) as List) {
          final disp = '${item['display_name'] ?? q}';
          final addr = (item['address'] is Map) ? item['address'] as Map : {};
          final exact = _formatExactAddress(addr, disp);
          final p = Place(
            disp.split(',').first.trim(),
            exact,
            double.tryParse('${item['lat']}') ?? 0,
            double.tryParse('${item['lon']}') ?? 0,
            _areaFromBbox(item['boundingbox'], 2500),
            0,
          );
          p.crowd = _displayCountFor(p);
          p.updatesCount = _savedUpdates[p.id] ?? 0;
          out.add(p);
        }
        return out;
      } catch (_) {
        return [];
      }
    }

    Future<List<Place>> fromPhoton(String q) async {
      try {
        final uri = Uri.parse(
          'https://photon.komoot.io/api/?q=${Uri.encodeComponent(q)}&limit=12',
        );
        final res = await http
            .get(uri, headers: {'User-Agent': 'PragsGlobalCrowd/4.3'})
            .timeout(const Duration(seconds: 7));
        if (res.statusCode != 200) return [];
        final features = (json.decode(res.body)['features'] as List?) ?? [];
        final out = <Place>[];
        for (final f in features) {
          final props = (f['properties'] ?? {}) as Map;
          final coords = (f['geometry']?['coordinates'] as List?) ?? [];
          if (coords.length < 2) continue;
          final sub = [
            props['housenumber'],
            props['street'],
            props['locality'],
            props['district'],
            props['city'],
            props['county'],
            props['state'],
            props['postcode'],
            props['country'],
          ].where((v) => v != null && '$v'.trim().isNotEmpty).join(', ');
          final p = Place(
            '${props['name'] ?? props['street'] ?? q}',
            sub,
            (coords[1] as num).toDouble(),
            (coords[0] as num).toDouble(),
            2500,
            0,
          );
          p.crowd = _displayCountFor(p);
          p.updatesCount = _savedUpdates[p.id] ?? 0;
          out.add(p);
        }
        return out;
      } catch (_) {
        return [];
      }
    }

    final both = await Future.wait([fromNominatim(clean), fromPhoton(clean)]);
    var combined = [...both[0], ...both[1]];

    final words = clean.split(' ').where((w) => w.length >= 3).toList();
    combined.sort((a, b) {
      final aText = '${a.name} ${a.subtitle}'.toLowerCase();
      final bText = '${b.name} ${b.subtitle}'.toLowerCase();
      final aScore = words.where((w) => aText.contains(w)).length;
      final bScore = words.where((w) => bText.contains(w)).length;
      return bScore.compareTo(aScore);
    });

    final seen = <String>{};
    final unique = combined
        .where((p) => seen.add('${p.name.toLowerCase()}|${p.subtitle.toLowerCase()}'))
        .toList();

    if (mounted) {
      setState(() {
        _results = unique;
        _loading = false;
        if (unique.isEmpty) _msg = 'No places found. Try a shorter name.';
      });
    }
  }

  Future<Position?> _getGps() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      await Geolocator.openLocationSettings();
      return null;
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return null;
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.best, timeLimit: Duration(seconds: 10)),
    );
  }

  Future<void> _verifyPresence(Place p) async {
    if (_previewMode) {
      setState(() {
        _gpsBusy = false;
        _distM = null;
        _isInsideArea = true;
        _msg = _gpsOffMode
            ? 'Preview Mode: Manual count unlocked for ${p.name}.'
            : 'Preview Mode: Tick the GPS-OFF checkbox to unlock manual count.';
      });
      return;
    }

    setState(() {
      _gpsBusy = true;
      _isInsideArea = false;
      _distM = null;
      _msg = 'Checking your live GPS against ${p.name}...';
    });

    final pos = await _getGps();
    if (!mounted || _selected?.id != p.id) return;

    if (pos == null) {
      setState(() {
        _gpsBusy = false;
        _isInsideArea = false;
        _msg = 'GPS unavailable. Turn ON Location to verify if you are inside ${p.name}.';
      });
      return;
    }

    final d = Geolocator.distanceBetween(pos.latitude, pos.longitude, p.lat, p.lng);
    final inside = d <= p.radiusM;
    setState(() {
      _gpsBusy = false;
      _distM = d;
      _isInsideArea = inside;
      _msg = inside
          ? 'Inside ${p.name} (${_formatDist(d)}). Tick the GPS-OFF checkbox to add/update count.'
          : 'Locked: You are ${_formatDist(d)} away from ${p.name}. Move within ${p.radiusM} m to update.';
    });
  }

  Future<void> _useMyGps() async {
    setState(() {
      _gpsBusy = true;
      _msg = 'Getting exact street, society, area, city & state...';
    });
    final pos = await _getGps();
    if (pos == null) {
      setState(() {
        _gpsBusy = false;
        _msg = 'Turn ON GPS and allow location permission.';
      });
      return;
    }

    String title = 'Current Location';
    String exactAddress = '${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}';
    double area = 2500;

    // 1. Nominatim reverse geocoding at building/street zoom (18)
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?lat=${pos.latitude}&lon=${pos.longitude}&format=jsonv2&addressdetails=1&zoom=18&namedetails=1',
      );
      final res = await http
          .get(uri, headers: {'User-Agent': 'PragsGlobalCrowd/4.3'})
          .timeout(const Duration(seconds: 7));
      if (res.statusCode == 200) {
        final data = json.decode(res.body) as Map;
        final disp = '${data['display_name'] ?? exactAddress}';
        final addr = (data['address'] is Map) ? data['address'] as Map : {};
        exactAddress = _formatExactAddress(addr, disp);
        final firstParts = [
          addr['house_number'],
          addr['building'],
          addr['road'] ?? addr['pedestrian'] ?? addr['street'],
        ].where((v) => v != null && '$v'.trim().isNotEmpty).join(' ');
        title = firstParts.isNotEmpty ? firstParts : disp.split(',').first.trim();
        area = _areaFromBbox(data['boundingbox'], 2500);
      }
    } catch (_) {}

    // 2. Photon reverse backup if Nominatim only returned a very broad area
    if (exactAddress.split(',').length <= 2) {
      try {
        final uri = Uri.parse(
          'https://photon.komoot.io/reverse?lat=${pos.latitude}&lon=${pos.longitude}&limit=1',
        );
        final res = await http
            .get(uri, headers: {'User-Agent': 'PragsGlobalCrowd/4.3'})
            .timeout(const Duration(seconds: 6));
        if (res.statusCode == 200) {
          final features = (json.decode(res.body)['features'] as List?) ?? [];
          if (features.isNotEmpty) {
            final props = (features.first['properties'] ?? {}) as Map;
            final phParts = [
              props['name'],
              props['housenumber'],
              props['street'],
              props['locality'],
              props['district'],
              props['city'],
              props['county'],
              props['state'],
              props['postcode'],
              props['country'],
            ].where((v) => v != null && '$v'.trim().isNotEmpty).toList();
            if (phParts.length > exactAddress.split(',').length) {
              exactAddress = phParts.join(', ');
              title = '${props['name'] ?? props['street'] ?? title}';
            }
          }
        }
      } catch (_) {}
    }

    final p = Place(title, exactAddress, pos.latitude, pos.longitude, area, 0);
    p.crowd = _displayCountFor(p);
    p.updatesCount = _savedUpdates[p.id] ?? 0;
    _countCtrl.text = '${p.crowd > 0 ? p.crowd : 1}';

    setState(() {
      _gpsBusy = false;
      _exactStreet = exactAddress;
      _selected = p;
      _ctrl.text = title;
      _results = [p];
      _distM = 0;
      _isInsideArea = true;
      _msg = 'Exact location found. Tick the GPS-OFF checkbox to update crowd.';
    });
    FocusManager.instance.primaryFocus?.unfocus();
  }

  Future<void> _updateCrowd() async {
    final p = _selected;
    if (p == null) return;

    if (!_gpsOffMode) {
      setState(() => _msg = 'Check the "People are here with GPS OFF" box first.');
      return;
    }

    final entered = int.tryParse(_countCtrl.text.trim());
    if (entered == null || entered < 0) {
      setState(() => _msg = 'Enter a valid crowd number (0 or more).');
      return;
    }

    if (_previewMode) {
      setState(() {
        p.crowd = entered;
        p.updatesCount += 1;
        p.lastUpdateNote = 'Preview update (manual count, GPS OFF)';
        _savedCounts[p.id] = p.crowd;
        _savedUpdates[p.id] = p.updatesCount;
        _msg = 'Preview updated to ${p.crowd} (Update #${p.updatesCount})';
      });
      return;
    }

    setState(() {
      _gpsBusy = true;
      _msg = 'Re-verifying your live GPS inside ${p.name}...';
    });

    final pos = await _getGps();
    if (pos == null) {
      setState(() {
        _gpsBusy = false;
        _isInsideArea = false;
        _msg = 'Blocked: Turn ON GPS to update.';
      });
      return;
    }

    final d = Geolocator.distanceBetween(pos.latitude, pos.longitude, p.lat, p.lng);
    if (d > p.radiusM) {
      setState(() {
        _gpsBusy = false;
        _distM = d;
        _isInsideArea = false;
        _msg = 'Blocked: You are ${_formatDist(d)} away. Must be within ${p.radiusM} m of ${p.name}.';
      });
      return;
    }

    setState(() {
      _gpsBusy = false;
      _distM = d;
      _isInsideArea = true;
      p.crowd = entered;
      p.updatesCount += 1;
      p.lastUpdateNote = 'Manual count (others GPS OFF, verified ${_formatDist(d)})';
      _savedCounts[p.id] = p.crowd;
      _savedUpdates[p.id] = p.updatesCount;
      _msg = 'Updated to ${p.crowd} (Update #${p.updatesCount}) • Verified inside area';
    });
  }

  void _stepCount(int delta) {
    final current = int.tryParse(_countCtrl.text.trim()) ?? (_selected?.crowd ?? 0);
    final next = max(0, current + delta);
    setState(() => _countCtrl.text = '$next');
  }

  void _toggleMode(bool enablePreview) {
    setState(() {
      _previewMode = enablePreview;
      for (final item in _results) {
        item.crowd = _displayCountFor(item);
      }
      if (_selected != null) {
        _selected!.crowd = _displayCountFor(_selected!);
        _countCtrl.text = '${_selected!.crowd > 0 ? _selected!.crowd : 1}';
      }
      _msg = enablePreview
          ? 'Preview Mode ON (estimated counts).'
          : 'Live GPS Mode ON (strict area verification).';
    });
    if (_selected != null) _verifyPresence(_selected!);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    _countCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = _selected;
    final inAllowedArea = p != null && (_previewMode || _isInsideArea) && !_gpsBusy;
    final canUpdate = inAllowedArea && _gpsOffMode;

    String btnLabel = _tr('updateBtn');
    if (p != null && !_previewMode && !_isInsideArea) {
      btnLabel = _tr('lockedAreaBtn');
    } else if (p != null && !_gpsOffMode) {
      btnLabel = _tr('lockedBoxBtn');
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF9CD8CE),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _previewMode ? _tr('titlePreview') : _tr('titleLive'),
              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600),
            ),
            Text(widget.language, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          ],
        ),
        actions: [
          Switch(
            value: _previewMode,
            onChanged: _toggleMode,
            activeThumbColor: const Color(0xFF1E8E7E),
          ),
          IconButton(
            tooltip: 'Change Language',
            icon: const Icon(Icons.language),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SplashPage()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    onChanged: _onSearch,
                    decoration: InputDecoration(
                      hintText: _tr('hint'),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _ctrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _ctrl.clear();
                                _onSearch('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'My exact GPS street, society & area',
                  onPressed: _gpsBusy ? null : _useMyGps,
                  icon: const Icon(Icons.my_location),
                ),
              ],
            ),
            if (_exactStreet.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on, size: 15, color: Color(0xFF1E8E7E)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _exactStreet,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF1E8E7E)),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: 8),
            Expanded(
              child: _results.isEmpty
                  ? Center(
                      child: Text(
                        _tr('empty'),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _results.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final item = _results[i];
                        return ListTile(
                          title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            '${item.areaText} • ${item.subtitle}',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: CircleAvatar(
                            radius: 16,
                            backgroundColor: item.color,
                            child: Text(
                              '${item.crowd}',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                          onTap: () {
                            setState(() {
                              _selected = item;
                              _gpsOffMode = false;
                              _countCtrl.text = '${item.crowd > 0 ? item.crowd : 1}';
                            });
                            FocusManager.instance.primaryFocus?.unfocus();
                            _verifyPresence(item);
                          },
                        );
                      },
                    ),
            ),
            if (p != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Text(p.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                      Text(
                        p.subtitle,
                        style: const TextStyle(fontSize: 11, color: Colors.black54),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Area: ${p.areaText} • Capacity: ${p.capacity} • Radius: ${p.radiusM} m',
                        style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      if (!_previewMode && _distM != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _isInsideArea ? Colors.green.withValues(alpha: 0.12) : Colors.red.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isInsideArea ? Icons.verified : Icons.lock,
                                size: 15,
                                color: _isInsideArea ? Colors.green.shade800 : Colors.red.shade800,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _isInsideArea
                                    ? 'Inside area (${_formatDist(_distM!)})'
                                    : 'Outside area (${_formatDist(_distM!)} away)',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: _isInsideArea ? Colors.green.shade800 : Colors.red.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: p.color,
                        child: Text(
                          '${p.crowd}',
                          style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${p.status} Crowd${_previewMode ? ' (Est.)' : ''}',
                        style: TextStyle(fontWeight: FontWeight.bold, color: p.color),
                      ),
                      Text(
                        'Good ≤ ${p.greenMax}  |  Moderate ≤ ${p.orangeMax}  |  High > ${p.orangeMax}  •  Updates: ${p.updatesCount}',
                        style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                      ),
                      if (p.lastUpdateNote != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            p.lastUpdateNote!,
                            style: const TextStyle(fontSize: 10.5, color: Color(0xFF1E8E7E)),
                          ),
                        ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Checkbox(
                            value: _gpsOffMode,
                            visualDensity: VisualDensity.compact,
                            onChanged: inAllowedArea ? (v) => setState(() => _gpsOffMode = v ?? false) : null,
                          ),
                          const Expanded(
                            child: Text(
                              'People are here with GPS OFF (manual count)',
                              style: TextStyle(fontSize: 11.5),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton.outlined(
                            onPressed: canUpdate ? () => _stepCount(-1) : null,
                            icon: const Icon(Icons.remove),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 82,
                            child: TextField(
                              controller: _countCtrl,
                              enabled: canUpdate,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              decoration: const InputDecoration(
                                labelText: 'Count',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.outlined(
                            onPressed: canUpdate ? () => _stepCount(1) : null,
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
            ElevatedButton.icon(
              onPressed: canUpdate ? _updateCrowd : null,
              icon: Icon(canUpdate ? Icons.update : Icons.lock),
              label: Text(btnLabel),
              style: ElevatedButton.styleFrom(
                backgroundColor: canUpdate ? const Color(0xFF1E8E7E) : Colors.grey.shade500,
                disabledBackgroundColor: Colors.grey.shade400,
                disabledForegroundColor: Colors.white,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 4),
            Text(_msg, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5)),
          ],
        ),
      ),
    );
  }
}