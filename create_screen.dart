// lib/presentation/screens/create/create_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/game_provider.dart';
import '../../widgets/card/ut_card.dart';
import '../../../models/player.dart';

class CreateScreen extends ConsumerStatefulWidget {
  const CreateScreen({super.key});
  @override
  ConsumerState<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends ConsumerState<CreateScreen> {
  final _pageCtrl = PageController();
  int _page = 0;

  // Form values
  final _namCtrl = TextEditingController();
  final _nkCtrl  = TextEditingController();
  final _ctCtrl  = TextEditingController();
  String _nationality = '🇧🇷 Brasileiro';
  String _pos = '';
  String _foot = '';
  String _origin = '';
  String? _photo;
  final _picker = ImagePicker();

  Player get _preview => Player(
    id: 'prev', name: _namCtrl.text.isNotEmpty ? _namCtrl.text : 'NOME', nick: _nkCtrl.text,
    city: _ctCtrl.text, nationality: _nationality, natFlag: _nationality.split(' ').first,
    position: _pos.isNotEmpty ? _pos : 'ATA', foot: _foot.isNotEmpty ? _foot : 'Direito',
    origin: _origin.isNotEmpty ? _origin : 'humilde', photoPath: _photo,
    habilidade: 55, fisico: 55, inteligencia: 50, felicidade: 70, saude: 100,
    fama: 0, dinheiro: 0, idade: 8, fase: 'infancia',
    career: const CareerStats(), history: const [],
    achievementsUnlocked: const [], eventsDone: const [],
    legacyStars: 0, lastSaved: DateTime.now(),
  );

  @override
  void dispose() { _pageCtrl.dispose(); _namCtrl.dispose(); _nkCtrl.dispose(); _ctCtrl.dispose(); super.dispose(); }

  void _next() {
    if (!_validate()) return;
    if (_page < 2) { _pageCtrl.nextPage(duration: 350.ms, curve: Curves.easeInOut); }
    else { _submit(); }
  }

  bool _validate() {
    if (_page == 0 && _namCtrl.text.trim().isEmpty) { _snack('Digite seu nome!'); return false; }
    if (_page == 1 && _pos.isEmpty) { _snack('Escolha sua posição!'); return false; }
    if (_page == 2 && _origin.isEmpty) { _snack('Escolha sua origem!'); return false; }
    return true;
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(m, style: const TextStyle(fontWeight: FontWeight.w700)),
    backgroundColor: AC.red, behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  ));

  void _submit() => ref.read(gameProvider.notifier).createPlayer(
    name: _namCtrl.text.trim(), nick: _nkCtrl.text.trim(),
    city: _ctCtrl.text.trim().isNotEmpty ? _ctCtrl.text.trim() : 'Brasil',
    nationality: _nationality, natFlag: _nationality.split(' ').first,
    position: _pos, foot: _foot.isNotEmpty ? _foot : 'Direito',
    origin: _origin, photoPath: _photo,
  );

  Future<void> _pickPhoto() async {
    final img = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80, maxWidth: 400);
    if (img != null) setState(() => _photo = img.path);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AC.bg,
      body: SafeArea(child: Column(children: [
        _header(),
        _progress(),
        Expanded(child: PageView(
          controller: _pageCtrl, physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (p) => setState(() => _page = p),
          children: [_page1(), _page2(), _page3()],
        )),
      ])),
    );
  }

  Widget _header() => Container(
    color: AC.bg2, padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
    child: Row(children: [
      if (_page > 0) GestureDetector(
        onTap: () => _pageCtrl.previousPage(duration: 300.ms, curve: Curves.easeInOut),
        child: const Icon(Icons.arrow_back_ios, color: AC.textMut, size: 20),
      ) else const SizedBox(width: 20),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('PASSO ${_page + 1} DE 3', style: AT.bebas(11, c: AC.textMut, ls: 3)),
        Text(['IDENTIDADE', 'POSIÇÃO', 'ORIGEM'][_page], style: AT.bebas(26)),
      ])),
      ShaderMask(
        shaderCallback: (b) => const LinearGradient(colors: [Colors.white, AC.gold]).createShader(b),
        child: Text('FOOTBALL LIFE', style: AT.bebas(14)),
      ),
    ]),
  );

  Widget _progress() => Container(
    color: AC.bg2, padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    child: Row(children: List.generate(3, (i) => Expanded(
      child: Container(margin: EdgeInsets.only(right: i < 2 ? 6 : 0), height: 4,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), color: i <= _page ? AC.green : AC.bg4)),
    ))),
  );

  // ── PAGE 1 ────────────────────────────────────────────────────
  Widget _page1() => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Photo
      Row(children: [
        GestureDetector(
          onTap: _pickPhoto,
          child: Container(
            width: 88, height: 88, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _photo != null ? AC.green : AC.bg4, width: 2), color: AC.bg3),
            clipBehavior: Clip.antiAlias,
            child: _photo != null ? Image.asset(_photo!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.person, color: AC.textMut, size: 36))
                : const Icon(Icons.camera_alt, color: AC.textMut, size: 32),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('SUA FOTO', style: AT.label),
          const SizedBox(height: 4),
          Text('Aparece na Carta UT. Opcional.', style: AT.outfit(12, c: AC.textMut)),
          const SizedBox(height: 8),
          GestureDetector(onTap: _pickPhoto, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(border: Border.all(color: AC.bg4), borderRadius: BorderRadius.circular(10)),
            child: Text('Escolher foto', style: AT.outfit(13, c: AC.textSec)),
          )),
        ])),
      ]).animate().fadeIn().slideY(begin: 0.1),
      const SizedBox(height: 24),
      _field('NOME COMPLETO *', _namCtrl, 'Ex: Gabriel Santos'),
      const SizedBox(height: 14),
      _field('APELIDO', _nkCtrl, 'Ex: Guh, Gabizinho...'),
      const SizedBox(height: 14),
      _field('CIDADE NATAL', _ctCtrl, 'Ex: São Paulo'),
      const SizedBox(height: 14),
      _dropNat(),
      const SizedBox(height: 28),
      PrimaryButton(label: 'PRÓXIMO →', onTap: _next),
    ]),
  );

  // ── PAGE 2 ────────────────────────────────────────────────────
  Widget _page2() => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('POSIÇÃO PREFERIDA', style: AT.label),
      const SizedBox(height: 12),
      GridView.count(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 2.4,
        children: [
          ('ATA', 'Atacante', '🎯', 'Gols, finalizações'),
          ('MEI', 'Meia', '🔄', 'Visão, criação'),
          ('PUN', 'Ponta', '⚡', 'Velocidade, drible'),
          ('VOL', 'Volante', '🔒', 'Recuperação'),
          ('DEF', 'Defensor', '🛡️', 'Marcação, força'),
          ('GOL', 'Goleiro', '🧤', 'Reflexo, saída'),
        ].map((p) {
          final sel = _pos == p.$1;
          return GestureDetector(
            onTap: () => setState(() => _pos = p.$1),
            child: AnimatedContainer(duration: 200.ms,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: sel ? AC.green : AC.bg4, width: sel ? 2 : 1), color: sel ? AC.green.withOpacity(0.1) : AC.bg3),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(children: [
                Text(p.$3, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(p.$2, style: AT.outfit(13, w: FontWeight.w700, c: sel ? AC.green : AC.text)),
                  Text(p.$4, style: AT.outfit(10, c: AC.textMut)),
                ])),
              ]),
            ),
          );
        }).toList(),
      ).animate().fadeIn().slideY(begin: 0.1),
      const SizedBox(height: 22),
      Text('PÉ DOMINANTE', style: AT.label),
      const SizedBox(height: 10),
      Row(children: ['Direito', 'Esquerdo', 'Ambidestro'].map((f) {
        final sel = _foot == f;
        return Expanded(child: GestureDetector(
          onTap: () => setState(() => _foot = f),
          child: AnimatedContainer(duration: 200.ms, margin: EdgeInsets.only(right: f != 'Ambidestro' ? 8 : 0),
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: sel ? AC.green : AC.bg4, width: sel ? 2 : 1), color: sel ? AC.green.withOpacity(0.1) : AC.bg3),
            child: Column(children: [Text('👟', style: const TextStyle(fontSize: 20)), const SizedBox(height: 4), Text(f, style: AT.outfit(11, w: FontWeight.w700, c: sel ? AC.green : AC.text), textAlign: TextAlign.center)]),
          ),
        ));
      }).toList()),
      const SizedBox(height: 28),
      PrimaryButton(label: 'PRÓXIMO →', onTap: _next),
    ]),
  );

  // ── PAGE 3 ────────────────────────────────────────────────────
  Widget _page3() {
    final origins = [
      ('humilde', '🏚️', 'Família Humilde', 'Cresceu no barro. A garra é sua maior arma.', ['+Físico', '+Felicidade'], ['-Conexões']),
      ('rico', '🏰', 'Berço de Ouro', 'Escolinha top. Tem algo a provar.', ['+Inteligência', '+Técnica'], ['-Resiliência']),
      ('lenda', '⭐', 'Filho de Lenda', 'Futebol no sangue. Legado pesado.', ['+Habilidade', '+Fama'], ['-Pressão']),
      ('suburbio', '🏙️', 'Subúrbio', 'Futebol de rua. Criatividade pura.', ['+Velocidade', '+Criatividade'], ['-Disciplina inicial']),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        // Card preview
        Center(child: UTCard(player: _preview)).animate().scale(begin: const Offset(0.9, 0.9), duration: 500.ms, curve: Curves.elasticOut),
        const SizedBox(height: 20),
        Text('Sua origem define atributos iniciais — não o destino final.', style: AT.outfit(13, c: AC.textMut), textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ...origins.asMap().entries.map((e) {
          final o = e.value; final sel = _origin == o.$1;
          return GestureDetector(
            onTap: () => setState(() => _origin = o.$1),
            child: AnimatedContainer(duration: 200.ms, margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: sel ? AC.green : AC.bg4, width: sel ? 2 : 1), color: sel ? AC.green.withOpacity(0.07) : AC.bg3),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(o.$2, style: const TextStyle(fontSize: 34)),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(o.$3, style: AT.outfit(15, w: FontWeight.w700, c: sel ? AC.green : AC.text)),
                  const SizedBox(height: 3),
                  Text(o.$4, style: AT.outfit(12, c: AC.textMut)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, runSpacing: 4, children: [
                    ...o.$5.map((t) => FLChip(t, bg: AC.green.withOpacity(0.15), textColor: AC.greenL)),
                    ...o.$6.map((t) => FLChip(t, bg: AC.red.withOpacity(0.15), textColor: const Color(0xFFFCA5A5))),
                  ]),
                ])),
                if (sel) const Icon(Icons.check_circle, color: AC.green, size: 20),
              ]),
            ),
          ).animate(delay: Duration(milliseconds: e.key * 80)).fadeIn().slideX(begin: 0.05);
        }),
        const SizedBox(height: 8),
        PrimaryButton(label: 'COMEÇAR MINHA HISTÓRIA ⚽', onTap: _next),
      ]),
    );
  }

  // ── HELPERS ───────────────────────────────────────────────────
  Widget _field(String label, TextEditingController ctrl, String hint) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AT.label), const SizedBox(height: 6),
      TextField(controller: ctrl, onChanged: (_) => setState(() {}), style: AT.outfit(15), decoration: InputDecoration(hintText: hint)),
    ],
  );

  Widget _dropNat() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('NACIONALIDADE', style: AT.label), const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        value: _nationality,
        decoration: const InputDecoration(),
        dropdownColor: AC.bg3, style: AT.outfit(14),
        items: ['🇧🇷 Brasileiro', '🇦🇷 Argentino', '🇺🇾 Uruguaio', '🇨🇴 Colombiano', '🇵🇹 Português', '🇳🇬 Nigeriano', '🇫🇷 Francês', '🇬🇧 Inglês', '🇩🇪 Alemão', '🇪🇸 Espanhol', '🇹🇷 Turco']
            .map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
        onChanged: (v) => setState(() => _nationality = v!),
      ),
    ],
  );
}
