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
    final size = MediaQuery.sizeOf(context);
    final wide = size.width > 480;
    return Scaffold(
      backgroundColor: wide ? paper : Colors.white,
      body: Align(
        alignment: wide ? Alignment.center : Alignment.topCenter,
        child: SingleChildScrollView(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(wide ? 34 : 0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  height:
                      (size.height - 316 - MediaQuery.paddingOf(context).bottom)
                          .clamp(246.0, 540.0),
                  decoration: const BoxDecoration(
                    color: ink,
                    image: DecorationImage(
                        image: AssetImage(steppe),
                        fit: BoxFit.cover,
                        alignment: Alignment(0, .4)),
                  ),
                  child: Stack(children: [
                    Align(
                        alignment: Alignment.topCenter,
                        child: SafeArea(
                            bottom: false,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 32),
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('BookJourney',
                                        style: serif.copyWith(
                                            fontSize: 36,
                                            letterSpacing: -1.5,
                                            color: Colors.white)),
                                    const SizedBox(height: 8),
                                    const Text('КІТАП КЛУБЫ',
                                        style: TextStyle(
                                            color: Color(0xffffddbc),
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 3)),
                                  ]),
                            ))),
                    const Align(
                        alignment: Alignment.bottomCenter,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(30))),
                          child: SizedBox(width: double.infinity, height: 28),
                        )),
                  ]),
                ),
                ColoredBox(
                    color: Colors.white,
                    child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(26, 2, 26, 30),
                          child: Column(children: [
                            Text(
                                register
                                    ? 'Кітап клубына қосыл!'
                                    : 'Қайта келгеніңе қуаныштымыз!',
                                textAlign: TextAlign.center,
                                style: label.copyWith(
                                    fontSize: 23, letterSpacing: -.8)),
                            const SizedBox(height: 24),
                            TextField(
                                controller: controller,
                                onChanged: (_) {
                                  if (error != null)
                                    setState(() => error = null);
                                },
                                enabled: !busy,
                                maxLength: 30,
                                onSubmitted: (_) => submit(),
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(
                                      Icons.person_outline_rounded,
                                      color: muted),
                                  hintText: 'Атың',
                                  errorText: error,
                                  errorMaxLines: 2,
                                  counterText: '',
                                  filled: true,
                                  fillColor: paper,
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide.none),
                                )),
                            const SizedBox(height: 14),
                            FilledButton(
                                onPressed: busy ? null : submit,
                                child: Text(action)),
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
                            const SizedBox(height: 14),
                            const Text(
                                'Профиль тек осы құрылғыда сақталады.\nКіру үшін атыңды жазсаң жеткілікті.',
                                textAlign: TextAlign.center,
                                style: caption)
                          ]),
                        )))
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
