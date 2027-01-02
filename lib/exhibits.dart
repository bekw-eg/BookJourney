import 'package:flutter/material.dart';

import 'style.dart';

class Exhibit {
  const Exhibit({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.art,
    required this.background,
    required this.highlight,
    required this.accent,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final Alignment art;
  final Color background, highlight, accent;
}

const exhibits = [
  Exhibit(
    id: 'issyk',
    title: 'Алтын адам',
    category: 'Археология',
    description:
        'Есік қорғанынан табылған сақ жауынгерінің киімі мен биік бас киімін мыңдаған алтын әшекей безендірген.',
    art: Alignment.centerLeft,
    background: Color(0xfffff1df),
    highlight: Color(0xffffd392),
    accent: Color(0xff853b0d),
  ),
  Exhibit(
    id: 'dombra',
    title: 'Домбыра',
    category: 'Музыка',
    description:
        'Домбыра — қазақтың екі ішекті аспабы. Күйші ішектерді қағып, бір күймен тұтас оқиғаны жеткізе алады.',
    art: Alignment.center,
    background: Color(0xffeeebff),
    highlight: Color(0xffd4c8ff),
    accent: Color(0xff513299),
  ),
  Exhibit(
    id: 'kiiz-ui',
    title: 'Киіз үй',
    category: 'Сәулет өнері',
    description:
        'Киіз үйдің қабырғасын кереге құрайды. Уық кереге мен шаңырақты жалғайды. Үйдің сыртын киізбен жабады.',
    art: Alignment.centerRight,
    background: Color(0xffe1f4f1),
    highlight: Color(0xfface5dc),
    accent: Color(0xff115a55),
  ),
];

class ExhibitCatalog extends StatefulWidget {
  const ExhibitCatalog({super.key});

  @override
  State<ExhibitCatalog> createState() => _ExhibitCatalogState();
}

class _ExhibitCatalogState extends State<ExhibitCatalog> {
  String? selectedId;

  void toggle(String id) => setState(() {
        selectedId = selectedId == id ? null : id;
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                          padding: EdgeInsets.zero, foregroundColor: violet),
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 17),
                      label: const Text('Кітапхана',
                          style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Мәдени мұра',
                      style: serif.copyWith(fontSize: 32, letterSpacing: -1)),
                  const SizedBox(height: 6),
                  Text('Экспонат туралы оқу үшін картаны бас.',
                      style: caption.copyWith(fontSize: 14)),
                  const SizedBox(height: 22),
                  for (final item in exhibits)
                    Padding(
                      key: ValueKey(item.id),
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ExpandableExhibitCard(
                        exhibit: item,
                        expanded: selectedId == item.id,
                        onTap: () => toggle(item.id),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
}

class ExpandableExhibitCard extends StatelessWidget {
  const ExpandableExhibitCard(
      {super.key,
      required this.exhibit,
      required this.expanded,
      required this.onTap});
  final Exhibit exhibit;
  final bool expanded;
  final VoidCallback onTap;

  static const duration = Duration(milliseconds: 400);

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(expanded ? 28 : 12);
    return Semantics(
      button: true,
      expanded: expanded,
      label: '${exhibit.title}, ${exhibit.category}',
      value: expanded ? exhibit.description : null,
      excludeSemantics: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeInOut,
        height: expanded ? 240 : 140,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: expanded ? exhibit.highlight : exhibit.background,
          borderRadius: radius,
        ),
        onEnd: () {
          if (expanded && context.mounted) {
            Scrollable.ensureVisible(context,
                alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut);
          }
        },
        child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: Stack(children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 140,
                  child: _heading(),
                ),
                // Use a fixed slot so the description is clipped during the transition.
                Positioned(
                  top: 135,
                  left: 18,
                  right: 18,
                  height: 91,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topLeft,
                        fit: StackFit.expand,
                        children: [...previous, if (current != null) current]),
                    child: expanded
                        ? SingleChildScrollView(
                            primary: false,
                            child: Text(exhibit.description,
                                style: TextStyle(
                                    color: ink,
                                    fontSize:
                                        MediaQuery.sizeOf(context).width >= 520
                                            ? 17
                                            : 14,
                                    height: 1.42)),
                          )
                        : null,
                  ),
                ),
              ]),
            )),
      ),
    );
  }

  Widget _heading() => Padding(
        padding: const EdgeInsets.only(left: 18, right: 12),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                Text(exhibit.category.toUpperCase(),
                    maxLines: 1,
                    style: label.copyWith(
                        color: exhibit.accent,
                        fontSize: 11,
                        letterSpacing: 1.2)),
                const SizedBox(height: 6),
                FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(exhibit.title,
                        style: serif.copyWith(fontSize: 25))),
                const SizedBox(height: 14),
                DecoratedBox(
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: Color(0xb3ffffff)),
                    child: Padding(
                        padding: const EdgeInsets.all(5),
                        child: AnimatedRotation(
                            turns: expanded ? 0.5 : 0,
                            duration: duration,
                            curve: Curves.easeInOut,
                            child: Icon(Icons.keyboard_arrow_down_rounded,
                                color: exhibit.accent, size: 20)))),
              ])),
          const SizedBox(width: 6),
          Flexible(
              child: SizedBox.square(
            dimension: 120,
            child: ClipRect(
                child: FractionallySizedBox(
              alignment: exhibit.art,
              widthFactor: 3,
              child: Image.asset('assets/exhibits.png', fit: BoxFit.contain),
            )),
          )),
        ]),
      );
}
