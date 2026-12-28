part of 'main.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});
  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final controller = TextEditingController();
  bool register = true, busy = false;
  String? error;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    final name = controller.text.trim().toLowerCase();
    FocusScope.of(context).unfocus();
    if (name.isEmpty) {
      setState(() => error = 'Атыңды жаз');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final value = await storage.load(name);
      if (!mounted) return;
      if (register && value != null) {
        setState(() => error = 'Бұл ат бар. Кіруді таңда.');
        return;
      }
      if (!register && value == null) {
        setState(() => error = 'Бұл ат табылмады. Алдымен тіркел.');
        return;
      }
      if (register) await storage.save(name, 0);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          pageBuilder: (_, __, ___) =>
              JourneyIntro(child: HomePage(initial: value ?? 0, name: name))));
    } catch (_) {
      if (mounted)
        setState(() => error = 'Профиль ашылмады. Қайта байқап көр.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final action = register ? 'Тіркелу' : 'Кіру';
    return Scaffold(
        body: SafeArea(
            child: Center(
                child: SingleChildScrollView(
                    padding: const EdgeInsets.all(26),
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 360),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          Image.asset('assets/logo.png', width: 82, height: 82),
                          const SizedBox(height: 14),
                          const Text('BookJourney',
                              style: TextStyle(
                                  fontFamily: 'NotoSerif',
                                  color: _ink,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 30)),
                          const SizedBox(height: 6),
                          Text(
                              register
                                  ? 'Кітап клубына қосыл!'
                                  : 'Қайта келгеніңе қуаныштымыз!',
                              style: const TextStyle(
                                  color: _purple, fontSize: 16)),
                          const SizedBox(height: 32),
                          TextField(
                              controller: controller,
                              onChanged: (_) {
                                if (error != null) setState(() => error = null);
                              },
                              enabled: !busy,
                              maxLength: 30,
                              onSubmitted: (_) => submit(),
                              decoration: InputDecoration(
                                  labelText: 'Атың',
                                  errorText: error,
                                  errorMaxLines: 2,
                                  counterText: '',
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(16)))),
                          const SizedBox(height: 16),
                          FilledButton(
                              style: FilledButton.styleFrom(
                                  backgroundColor: _purple,
                                  minimumSize: const Size(double.infinity, 54)),
                              onPressed: busy ? null : submit,
                              child: Text(action,
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold))),
                          TextButton(
                              onPressed: busy
                                  ? null
                                  : () => setState(() {
                                        register = !register;
                                        error = null;
                                      }),
                              child: Text(register
                                  ? 'Тіркелгенсің бе? Кіру'
                                  : 'Жаңа профиль ашу')),
                          const SizedBox(height: 16),
                          const Text(
                              'Профиль тек осы құрылғыда сақталады.\nКіру үшін атыңды жазсаң жеткілікті.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 12, color: Color(0xff625976)))
                        ]))))));
  }
}
